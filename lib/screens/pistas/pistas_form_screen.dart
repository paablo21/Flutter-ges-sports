import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ejemplo_widget_basic/providers/pista_provider.dart';
import 'package:ejemplo_widget_basic/models/pista.dart';

class PistaFormScreen extends StatefulWidget {
  final Pista? pista;

  const PistaFormScreen({super.key, this.pista});

  @override
  State<PistaFormScreen> createState() => _PistaFormScreenState();
}

class _PistaFormScreenState extends State<PistaFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nombreCtrl;
  late TextEditingController _descripcionCtrl;
  late String _tipoSeleccionado;
  late bool _disponible;
  bool _loading = false;

  bool get _esEdicion => widget.pista != null;

  final List<String> _tipos = ['Fútbol', 'Tenis', 'Pádel', 'Baloncesto'];

  @override
  void initState() {
    super.initState();
    _nombreCtrl = TextEditingController(text: widget.pista?.nombre ?? '');
    _descripcionCtrl = TextEditingController(
      text: widget.pista?.descripcion ?? '',
    );
    _tipoSeleccionado = widget.pista?.tipo ?? 'Fútbol';
    _disponible = widget.pista?.disponible ?? true;
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _descripcionCtrl.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    try {
      final provider = context.read<PistaProvider>();

      if (_esEdicion) {
        provider.update(
          widget.pista!.id,
          widget.pista!.copyWith(
            nombre: _nombreCtrl.text.trim(),
            tipo: _tipoSeleccionado,
            descripcion: _descripcionCtrl.text.trim(),
            disponible: _disponible,
          ),
        );
      } else {
        provider.add(
          Pista(
            id: '',
            nombre: _nombreCtrl.text.trim(),
            tipo: _tipoSeleccionado,
            descripcion: _descripcionCtrl.text.trim(),
            disponible: _disponible,
          ),
        );
      }

      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Error al guardar la pista'),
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
                        _esEdicion ? 'Editar Pista' : 'Nueva Pista',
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
                    'TIPO DE DEPORTE',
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
                        value: _tipoSeleccionado,
                        isExpanded: true,
                        items: _tipos
                            .map(
                              (t) => DropdownMenuItem(value: t, child: Text(t)),
                            )
                            .toList(),
                        onChanged: (v) =>
                            setState(() => _tipoSeleccionado = v!),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'DESCRIPCIÓN',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _descripcionCtrl,
                    maxLines: 3,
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
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white12,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white24),
                    ),
                    child: SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Pista disponible',
                        style: TextStyle(color: Colors.white, fontSize: 14),
                      ),
                      value: _disponible,
                      activeColor: const Color(0xFF64B5F6),
                      onChanged: (v) => setState(() => _disponible = v),
                    ),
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
                              _esEdicion ? 'Guardar Cambios' : 'Crear Pista',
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
