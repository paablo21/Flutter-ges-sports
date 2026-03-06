import 'package:ejemplo_widget_basic/screens/register/register_screen.dart';
import 'package:ejemplo_widget_basic/screens/users/users_screen.dart';
import 'package:flutter/material.dart';
import 'package:ejemplo_widget_basic/services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _authService = AuthService();

  bool _loading = false;
  String? _error;

  Future<void> _login({required bool register}) async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      if (register) {
        await _authService.signIn(_emailCtrl.text, _passCtrl.text);
        // MENSAJE DE REGISTRO CORRECTO
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Login correcto'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        await _authService.signIn(_emailCtrl.text, _passCtrl.text);
        // MENSAJE DE LOGIN CORRECTO
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Login correcto'),
            backgroundColor: Colors.green,
          ),
        );
      }
      /*
        NAVEGACIÓN BÁSICA EN FLUTTER
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const UsersScreen()),
        );*/
      /*
        NAVEGACIÓN CON RUTAS
        Navigator.pushNamed(context, '/');*/

      //CON AUTHGATE:  authStateChanges hará el resto
    } catch (e) {
      //MENSAJE DE ERROR
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Email o contraseña incorrectos'),
          backgroundColor: Colors.red,
        ),
      );
      setState(() => _error = e.toString());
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
            colors: [
              Color(0xFF0288D1), // Azul arriba
              Colors.black, // Negro abajo
            ],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // LOGO
                Image.asset(
                  'assets/images/logo.png', // asegúrate de tenerlo en assets
                  height: 120,
                ),

                const SizedBox(height: 16),

                const Text(
                  "CENTRO",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    letterSpacing: 2,
                  ),
                ),
                const Text(
                  "MULTIDEPORTE",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    letterSpacing: 2,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 32),

                // EMAIL
                TextField(
                  controller: _emailCtrl,
                  decoration: InputDecoration(
                    labelText: "Usuario",
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // PASSWORD
                TextField(
                  controller: _passCtrl,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: "Contraseña",
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // RECORDAR
                Row(
                  children: [
                    Checkbox(
                      value: false,
                      onChanged: (_) {},
                      shape: const CircleBorder(),
                      side: const BorderSide(color: Colors.white),
                      checkColor: Colors.white,
                      activeColor: Color(0xFF64B5F6),
                    ),
                    const Text(
                      "Recordar contraseña",
                      style: TextStyle(color: Colors.white),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // BOTÓN LOGIN
                _loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () => _login(register: false),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF64B5F6),
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: const Text("Iniciar Sesión"),
                        ),
                      ),

                const SizedBox(height: 16),

                // REGISTRO
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      "¿No tienes cuenta?",
                      style: TextStyle(color: Colors.white),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const RegisterScreen(),
                          ),
                        );
                      },
                      child: const Text(
                        "Regístrate",
                        style: TextStyle(color: Color(0xFF64B5F6)),
                      ),
                    ),
                  ],
                ),

                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(
                      _error!,
                      style: const TextStyle(color: Colors.red),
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
