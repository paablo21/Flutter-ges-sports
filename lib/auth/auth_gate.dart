import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ejemplo_widget_basic/providers/session_provider.dart';
import 'package:ejemplo_widget_basic/screens/login/login_screen.dart';
import 'package:ejemplo_widget_basic/screens/home_screen.dart';
import 'package:ejemplo_widget_basic/screens/dashboard_screen.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, authSnapshot) {
        if (authSnapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (!authSnapshot.hasData) {
          return const LoginScreen();
        }

        final user = authSnapshot.data!;

        return FutureBuilder<DocumentSnapshot>(
          future: FirebaseFirestore.instance
              .collection('usuarios')
              .doc(user.uid)
              .get(),
          builder: (context, userSnapshot) {
            if (userSnapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            if (!userSnapshot.hasData || !userSnapshot.data!.exists) {
              return const Scaffold(
                body: Center(child: Text('Usuario sin documento en Firestore')),
              );
            }

            if (userSnapshot.hasError) {
              return const Scaffold(
                body: Center(child: Text('Error leyendo Firestore')),
              );
            }

            final data = userSnapshot.data!.data() as Map<String, dynamic>;

            if (!data.containsKey('rol')) {
              return const Scaffold(
                body: Center(child: Text('Usuario sin rol asignado')),
              );
            }

            final rol = data['rol'].toString().toLowerCase();
            final nombre = data['nombre']?.toString() ?? '';
            final equipoId = data['equipoId']?.toString() ?? '';

            // Si es jugador y tiene equipoId, buscamos el entrenadorUid del equipo
            if (rol == 'jugador' && equipoId.isNotEmpty) {
              return FutureBuilder<DocumentSnapshot>(
                future: FirebaseFirestore.instance
                    .collection('equipos')
                    .doc(equipoId)
                    .get(),
                builder: (context, equipoSnapshot) {
                  if (equipoSnapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Scaffold(
                      body: Center(child: CircularProgressIndicator()),
                    );
                  }

                  String entrenadorUid = '';

                  if (equipoSnapshot.hasData && equipoSnapshot.data!.exists) {
                    final equipoData =
                        equipoSnapshot.data!.data() as Map<String, dynamic>;
                    entrenadorUid =
                        equipoData['entrenadorUid']?.toString() ?? '';
                  }

                  Future.microtask(() {
                    context.read<SessionProvider>().setSession(
                      user.uid,
                      nombre,
                      rol,
                      equipoId,
                      entrenadorUid,
                    );
                  });

                  return const HomeScreen();
                },
              );
            }

            // Para entrenador o jugador sin equipo
            Future.microtask(() {
              context.read<SessionProvider>().setSession(
                user.uid,
                nombre,
                rol,
                equipoId,
                '', // sin entrenadorUid
              );
            });

            if (rol == 'admin') {
              return const DashboardScreen();
            } else {
              return const HomeScreen();
            }
          },
        );
      },
    );
  }
}
