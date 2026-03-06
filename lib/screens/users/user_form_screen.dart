import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ejemplo_widget_basic/models/user.dart';
import 'package:ejemplo_widget_basic/services/auth_service.dart';
import 'package:ejemplo_widget_basic/services/user_firestore_service.dart';
import 'package:flutter/material.dart';

class UserFormScreen extends StatefulWidget {
  final User? user; // null = crear, usuario = editar

  const UserFormScreen({super.key, this.user});

  @override
  State<UserFormScreen> createState() => _UserFormScreenState();
}

class _UserFormScreenState extends State<UserFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final UserFirestoreService _service = UserFirestoreService();
  final AuthService _authService = AuthService();

  late TextEditingController _nombreCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _passwordCtrl;
  late String _rolSeleccionado;
  late bool _activo;
  String? _equipoId;
  bool _loading = false;

  bool get _esEdicion => widget.user != null;
  bool get _necesitaEquipo =>
      _rolSeleccionado == 'jugador' || _rolSeleccionado == 'entrenador';

  @override
  void initState() {
    super.initState();
    _nombreCtrl = TextEditingController(text: widget.user?.nombre ?? '');
    _emailCtrl = TextEditingController();
    _passwordCtrl = TextEditingController();
    _rolSeleccionado = widget.user?.rol ?? 'jugador';
    _activo = widget.user?.activo ?? true;
    _equipoId = widget.user?.equipoId.isNotEmpty == true
        ? widget.user!.equipoId
        : null;
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;

    if (_necesitaEquipo && _equipoId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecciona un equipo'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _loading = true);

    try {
      if (_esEdicion) {
        // ── Editar: solo actualiza Firestore ──
        final actualizado = widget.user!.copyWith(
          nombre: _nombreCtrl.text.trim(),
          rol: _rolSeleccionado,
          activo: _activo,
          equipoId: _equipoId ?? '',
        );
        await _service.updateUser(widget.user!.id, actualizado);
      } else {
        // ── Crear: primero crea en Auth (sin cerrar sesión del admin) ──
        final nuevoUid = await _authService.crearUsuario(
          _emailCtrl.text.trim(),
          _passwordCtrl.text.trim(),
        );

        // Luego guarda en Firestore con el uid como id del documento
        final nuevoUser = User(
          id: nuevoUid,
          nombre: _nombreCtrl.text.trim(),
          rol: _rolSeleccionado,
          imagen: 'assets/images/jugador.png',
          colorfondo: 1,
          activo: _activo,
          equipoId: _equipoId ?? '',
        );
        await _service.addUserWithId(nuevoUid, nuevoUser);
      }

      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      String mensaje = 'Error al guardar el usuario';
      final error = e.toString();
      if (error.contains('email-already-in-use')) {
        mensaje = 'Ese email ya está registrado';
      } else if (error.contains('weak-password')) {
        mensaje = 'La contraseña debe tener al menos 6 caracteres';
      } else if (error.contains('invalid-email')) {
        mensaje = 'El email no es válido';
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(mensaje), backgroundColor: Colors.red),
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
                  // ── Header ──
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                      ),
                      Text(
                        _esEdicion ? 'Editar Usuario' : 'Nuevo Usuario',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // ── Nombre ──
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

                  // ── Email y contraseña solo al crear ──
                  if (!_esEdicion) ...[
                    const SizedBox(height: 24),
                    const Text(
                      'EMAIL',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      validator: (v) =>
                          v == null || v.isEmpty ? 'Introduce un email' : null,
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
                      'CONTRASEÑA',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _passwordCtrl,
                      obscureText: true,
                      validator: (v) {
                        if (v == null || v.isEmpty)
                          return 'Introduce una contraseña';
                        if (v.length < 6) return 'Mínimo 6 caracteres';
                        return null;
                      },
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: 24),

                  // ── Rol ──
                  const Text(
                    'ROL',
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
                        value: _rolSeleccionado,
                        isExpanded: true,
                        items: const [
                          DropdownMenuItem(
                            value: 'jugador',
                            child: Text('Jugador'),
                          ),
                          DropdownMenuItem(
                            value: 'entrenador',
                            child: Text('Entrenador'),
                          ),
                          DropdownMenuItem(
                            value: 'admin',
                            child: Text('Admin'),
                          ),
                        ],
                        onChanged: (v) => setState(() {
                          _rolSeleccionado = v!;
                          _equipoId = null;
                        }),
                      ),
                    ),
                  ),

                  // ── Equipo (solo jugador o entrenador) ──
                  if (_necesitaEquipo) ...[
                    const SizedBox(height: 24),
                    const Text(
                      'EQUIPO',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection('equipos')
                          .snapshots(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const CircularProgressIndicator(
                            color: Colors.white,
                          );
                        }
                        final equipos = snapshot.data?.docs ?? [];
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _equipoId,
                              isExpanded: true,
                              hint: const Text('Selecciona un equipo'),
                              items: equipos.map((doc) {
                                final data = doc.data() as Map<String, dynamic>;
                                return DropdownMenuItem<String>(
                                  value: doc.id,
                                  child: Text(data['nombre'] ?? doc.id),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() => _equipoId = value);
                              },
                            ),
                          ),
                        );
                      },
                    ),
                  ],

                  const SizedBox(height: 24),

                  // ── Activo ──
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
                        'Usuario activo',
                        style: TextStyle(color: Colors.white, fontSize: 14),
                      ),
                      value: _activo,
                      activeColor: const Color(0xFF64B5F6),
                      onChanged: (v) => setState(() => _activo = v),
                    ),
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
                          : Text(
                              _esEdicion ? 'Guardar Cambios' : 'Crear Usuario',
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
