import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ejemplo_widget_basic/providers/equipo_provider.dart';
import 'package:ejemplo_widget_basic/models/equipo.dart';

class EquipoFormScreen extends StatefulWidget {
  final Equipo? equipo;

  const EquipoFormScreen({super.key, this.equipo});

  @override
  State<EquipoFormScreen> createState() => _EquipoFormScreenState();
}

class _EquipoFormScreenState extends State<EquipoFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nombreCtrl;
  late String _deporteSeleccionado;
  String? _entrenadorUid;
  String? _entrenadorNombre;
  bool _loading = false;

  bool get _esEdicion => widget.equipo != null;

  final List<String> _deportes = ['Fútbol', 'Tenis', 'Pádel', 'Baloncesto'];

  @override
  void initState() {
    super.initState();
    _nombreCtrl = TextEditingController(text: widget.equipo?.nombre ?? '');
    _deporteSeleccionado = widget.equipo?.deporte ?? 'Fútbol';
    _entrenadorUid = widget.equipo?.entrenadorUid;
    _entrenadorNombre = widget.equipo?.entrenadorNombre;
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;

    if (_entrenadorUid == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecciona un entrenador'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _loading = true);

    try {
      final provider = context.read<EquipoProvider>();

      if (_esEdicion) {
        provider.update(
          widget.equipo!.id,
          widget.equipo!.copyWith(
            nombre: _nombreCtrl.text.trim(),
            deporte: _deporteSeleccionado,
            entrenadorUid: _entrenadorUid,
            entrenadorNombre: _entrenadorNombre,
          ),
        );
      } else {
        provider.add(
          Equipo(
            id: '',
            nombre: _nombreCtrl.text.trim(),
            deporte: _deporteSeleccionado,
            entrenadorUid: _entrenadorUid!,
            entrenadorNombre: _entrenadorNombre!,
          ),
        );
      }

      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Error al guardar el equipo'),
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
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                      ),
                      Text(
                        _esEdicion ? 'Editar Equipo' : 'Nuevo Equipo',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'NOMBRE',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _nombreCtrl,
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Introduce un nombre' : null,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'DEPORTE',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _deporteSeleccionado,
                        isExpanded: true,
                        items: _deportes
                            .map(
                              (d) => DropdownMenuItem(value: d, child: Text(d)),
                            )
                            .toList(),
                        onChanged: (v) =>
                            setState(() => _deporteSeleccionado = v!),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'ENTRENADOR',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('usuarios')
                        .where('rol', isEqualTo: 'entrenador')
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const CircularProgressIndicator(
                          color: Colors.white,
                        );
                      }
                      final entrenadores = snapshot.data?.docs ?? [];
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _entrenadorUid,
                            isExpanded: true,
                            hint: const Text('Selecciona un entrenador'),
                            items: entrenadores.map((doc) {
                              final data = doc.data() as Map<String, dynamic>;
                              return DropdownMenuItem<String>(
                                value: doc.id,
                                child: Text(data['nombre'] ?? doc.id),
                              );
                            }).toList(),
                            onChanged: (value) {
                              final doc = entrenadores.firstWhere(
                                (d) => d.id == value,
                              );
                              final data = doc.data() as Map<String, dynamic>;
                              setState(() {
                                _entrenadorUid = value;
                                _entrenadorNombre = data['nombre'];
                              });
                            },
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 40),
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
                          : Text(
                              _esEdicion ? 'Guardar Cambios' : 'Crear Equipo',
                              style: const TextStyle(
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
      ),
    );
  }
}
