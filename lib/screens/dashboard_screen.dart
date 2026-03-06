import 'package:ejemplo_widget_basic/screens/users/users_stful_screen.dart';
import 'package:ejemplo_widget_basic/screens/pistas/pistas_screen.dart';
import 'package:ejemplo_widget_basic/widgets/dashboard_card.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ejemplo_widget_basic/providers/session_provider.dart';
import 'package:ejemplo_widget_basic/screens/equipos/equipos_screen.dart';
import 'package:ejemplo_widget_basic/screens/reservas/reservas_admin_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionProvider>();

    final items = [
      {
        'title': 'USUARIOS',
        'subtitle': 'Altas, bajas, roles',
        'icon': Icons.person,
        'onTap': () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const UsersStfulScreen()),
        ),
      },
      {
        'title': 'EQUIPOS',
        'subtitle': 'Gestión de equipos',
        'icon': Icons.groups,
        'onTap': () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const EquiposScreen()),
        ),
      },
      {
        'title': 'PISTAS',
        'subtitle': 'Instalaciones deportivas',
        'icon': Icons.stadium,
        'onTap': () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const PistasScreen()),
        ),
      },
      {
        'title': 'RESERVAS',
        'subtitle': 'Control de reservas',
        'icon': Icons.date_range,
        'onTap': () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ReservasAdminScreen()),
        ),
      },
    ];

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0288D1), Colors.black],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // ── Header ──
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Panel de Administración',
                          style: TextStyle(color: Colors.white70, fontSize: 14),
                        ),
                        Text(
                          session.nombre,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      onPressed: () => FirebaseAuth.instance.signOut(),
                      icon: const Icon(Icons.logout, color: Colors.white70),
                      tooltip: 'Cerrar sesión',
                    ),
                  ],
                ),
              ),

              // ── Grid de cards ──
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 1.2,
                  ),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return GestureDetector(
                      onTap: item['onTap'] as VoidCallback,
                      child: DashboardCard(
                        title: item['title'] as String,
                        subtitle: item['subtitle'] as String,
                        icon: item['icon'] as IconData,
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
