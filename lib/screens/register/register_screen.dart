import 'package:flutter/material.dart';
import 'package:ejemplo_widget_basic/services/auth_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _repeatPassCtrl = TextEditingController();

  final _authService = AuthService();

  // 👇 rol por defecto: Jugador
  String _rolSeleccionado = 'jugador';

  bool _loading = false;
  String? _error;

  Future<void> _register() async {
    if (_passCtrl.text != _repeatPassCtrl.text) {
      setState(() => _error = "Las contraseñas no coinciden");
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      await _authService.signUp(
        _emailCtrl.text,
        _passCtrl.text,
        _nameCtrl.text,
        _rolSeleccionado, // 👈 pasamos el rol elegido
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Usuario creado correctamente"),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context); // Volver al login
    } catch (e) {
      setState(() => _error = "Error al registrarse");
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0288D1), Colors.black],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              children: [
                Image.asset('assets/images/logo.png', height: 120),

                const SizedBox(height: 30),

                _buildField(_nameCtrl, "Nombre de usuario"),
                const SizedBox(height: 12),

                _buildField(_emailCtrl, "Email"),
                const SizedBox(height: 12),

                _buildField(_passCtrl, "Contraseña", obscure: true),
                const SizedBox(height: 12),

                _buildField(
                  _repeatPassCtrl,
                  "Repite tu contraseña",
                  obscure: true,
                ),
                const SizedBox(height: 12),

                // 👇 Selector de rol - mismo estilo que los otros campos
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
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
                      ],
                      onChanged: (value) {
                        setState(() => _rolSeleccionado = value!);
                      },
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Text(
                      _error!,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),

                _loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _register,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF64B5F6),
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: const Text("Registrarme"),
                        ),
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildField(
    TextEditingController controller,
    String label, {
    bool obscure = false,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }
}
