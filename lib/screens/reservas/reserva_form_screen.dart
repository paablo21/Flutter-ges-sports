import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ejemplo_widget_basic/models/reserva.dart';
import 'package:ejemplo_widget_basic/providers/session_provider.dart';
import 'package:ejemplo_widget_basic/providers/reserva_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ReservaFormScreen extends StatefulWidget {
  const ReservaFormScreen({super.key});

  @override
  State<ReservaFormScreen> createState() => _ReservaFormScreenState();
}

class _ReservaFormScreenState extends State<ReservaFormScreen> {
  String? _pistaId;
  String? _pistaNombre;
  DateTime? _fecha;
  String? _franjaSeleccionada;
  bool _loading = false;

  // Franjas ocupadas en la pista y fecha seleccionadas
  List<String> _franjasOcupadas = [];

  final List<String> _todasLasFranjas = [
    '09:00 - 10:30',
    '10:30 - 12:00',
    '12:00 - 13:30',
    '13:30 - 15:00',
    '15:00 - 16:30',
    '16:30 - 18:00',
    '18:00 - 19:30',
    '19:30 - 21:00',
    '21:00 - 22:30',
  ];

  // Franjas cuya hora de inicio ya pasó (solo si es hoy)
  bool _franjaPasada(String franja) {
    if (_fecha == null) return false;
    final hoy = DateTime.now();
    final esHoy =
        _fecha!.year == hoy.year &&
        _fecha!.month == hoy.month &&
        _fecha!.day == hoy.day;
    if (!esHoy) return false;

    final horaInicio = franja.split(' - ')[0];
    final partes = horaInicio.split(':');
    final franjaDateTime = DateTime(
      hoy.year,
      hoy.month,
      hoy.day,
      int.parse(partes[0]),
      int.parse(partes[1]),
    );
    return franjaDateTime.isBefore(hoy);
  }

  // Carga las franjas ocupadas cuando cambia pista o fecha
  Future<void> _cargarFranjasOcupadas() async {
    if (_pistaId == null || _fecha == null) return;

    final snap = await FirebaseFirestore.instance
        .collection('reservas')
        .where('pistaId', isEqualTo: _pistaId)
        .get();

    final ocupadas = snap.docs
        .where((doc) {
          final data = doc.data();
          final fechaReserva = (data['fecha'] as Timestamp).toDate();
          return fechaReserva.year == _fecha!.year &&
              fechaReserva.month == _fecha!.month &&
              fechaReserva.day == _fecha!.day;
        })
        .map((doc) => doc.data()['horaInicio'] as String)
        .toList();

    setState(() {
      _franjasOcupadas = ocupadas;
      // Si la franja seleccionada ahora está ocupada, la reseteamos
      if (_franjaSeleccionada != null) {
        final horaInicio = _franjaSeleccionada!.split(' - ')[0];
        if (_franjasOcupadas.contains(horaInicio)) {
          _franjaSeleccionada = null;
        }
      }
    });
  }

  Future<void> _seleccionarFecha() async {
    final hoy = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: hoy,
      firstDate: hoy,
      lastDate: DateTime(hoy.year + 1),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF0288D1),
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      _fecha = picked;
      _franjaSeleccionada = null;
      await _cargarFranjasOcupadas();
    }
  }

  Future<void> _guardar() async {
    if (_pistaId == null || _fecha == null || _franjaSeleccionada == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecciona pista, fecha y franja horaria'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _loading = true);

    try {
      final provider = context.read<ReservaProvider>();
      final session = context.read<SessionProvider>();
      final partes = _franjaSeleccionada!.split(' - ');

      final reserva = Reserva(
        id: '',
        pistaId: _pistaId!,
        pistaNombre: _pistaNombre!,
        fecha: _fecha!,
        horaInicio: partes[0],
        horaFin: partes[1],
        uid: session.uid,
        nombreUsuario: session.nombre,
        tipo: session.rol == 'entrenador' ? 'equipo' : 'individual',
      );

      provider.add(reserva);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Reserva creada correctamente'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Error al crear la reserva'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0288D1), Colors.black],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Header ──
                Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                    ),
                    const Text(
                      'Nueva Reserva',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // ── Selector de pista ──
                const Text(
                  'PISTA',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 8),
                StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('pistas')
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const CircularProgressIndicator(
                        color: Colors.white,
                      );
                    }
                    final pistas = snapshot.data?.docs ?? [];
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _pistaId,
                          isExpanded: true,
                          hint: const Text('Selecciona una pista'),
                          items: pistas.map((doc) {
                            final data = doc.data() as Map<String, dynamic>;
                            return DropdownMenuItem<String>(
                              value: doc.id,
                              child: Text(data['nombre'] ?? doc.id),
                            );
                          }).toList(),
                          onChanged: (value) async {
                            final doc = pistas.firstWhere((d) => d.id == value);
                            final data = doc.data() as Map<String, dynamic>;
                            _pistaId = value;
                            _pistaNombre = data['nombre'];
                            _franjaSeleccionada = null;
                            await _cargarFranjasOcupadas();
                          },
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 24),

                // ── Selector de fecha ──
                const Text(
                  'FECHA',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: _seleccionarFecha,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _fecha == null
                          ? 'Selecciona una fecha'
                          : '${_fecha!.day}/${_fecha!.month}/${_fecha!.year}',
                      style: TextStyle(
                        color: _fecha == null ? Colors.grey : Colors.black,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // ── Cuadrícula de franjas horarias ──
                const Text(
                  'FRANJA HORARIA',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 8),

                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _todasLasFranjas.map((franja) {
                    final horaInicio = franja.split(' - ')[0];
                    final ocupada = _franjasOcupadas.contains(horaInicio);
                    final pasada = _franjaPasada(franja);
                    final noDisponible = ocupada || pasada;
                    final seleccionada = _franjaSeleccionada == franja;

                    return GestureDetector(
                      onTap: noDisponible
                          ? null
                          : () => setState(() => _franjaSeleccionada = franja),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: noDisponible
                              ? Colors.white12
                              : seleccionada
                              ? const Color(0xFF0288D1)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: noDisponible
                                ? Colors.white24
                                : seleccionada
                                ? const Color(0xFF0288D1)
                                : Colors.transparent,
                          ),
                        ),
                        child: Text(
                          franja,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: seleccionada
                                ? FontWeight.bold
                                : FontWeight.normal,
                            color: noDisponible
                                ? Colors.white30
                                : seleccionada
                                ? Colors.white
                                : Colors.black,
                            decoration: noDisponible
                                ? TextDecoration.lineThrough
                                : TextDecoration.none,
                            decorationColor: Colors.white30,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),

                // ── Leyenda ──
                const SizedBox(height: 12),
                Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: Colors.white12,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      'Ocupada / Pasada',
                      style: TextStyle(color: Colors.white38, fontSize: 11),
                    ),
                    const SizedBox(width: 16),
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: Color(0xFF0288D1),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      'Seleccionada',
                      style: TextStyle(color: Colors.white38, fontSize: 11),
                    ),
                    const SizedBox(width: 16),
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      'Disponible',
                      style: TextStyle(color: Colors.white38, fontSize: 11),
                    ),
                  ],
                ),

                const SizedBox(height: 40),

                // ── Botón guardar ──
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _loading ? null : _guardar,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF64B5F6),
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _loading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                            'Confirmar Reserva',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
