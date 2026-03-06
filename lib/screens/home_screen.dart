import 'package:ejemplo_widget_basic/models/reserva.dart';
import 'package:ejemplo_widget_basic/providers/session_provider.dart';
import 'package:ejemplo_widget_basic/providers/reserva_provider.dart';
import 'package:ejemplo_widget_basic/screens/reservas/reserva_form_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  IconData _iconoPorPista(String pistaNombre) {
    final nombre = pistaNombre.toLowerCase();
    if (nombre.contains('fútbol') || nombre.contains('futbol')) {
      return Icons.sports_soccer;
    } else if (nombre.contains('tenis')) {
      return Icons.sports_tennis;
    } else if (nombre.contains('pádel') || nombre.contains('padel')) {
      return Icons.sports_tennis;
    } else if (nombre.contains('baloncesto')) {
      return Icons.sports_basketball;
    } else if (nombre.contains('natación') || nombre.contains('piscina')) {
      return Icons.pool;
    } else {
      return Icons.sports;
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionProvider>();
    final reservaProvider = context.read<ReservaProvider>();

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
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Bienvenido,',
                          style: TextStyle(color: Colors.white70, fontSize: 16),
                        ),
                        Text(
                          session.nombre,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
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

                const SizedBox(height: 8),

                // ── Badge rol ──
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        session.rol == 'entrenador'
                            ? Icons.sports
                            : Icons.sports_soccer,
                        size: 14,
                        color: Colors.white70,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        session.rol.toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                // ── Botón reservar ──
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ReservaFormScreen(),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF64B5F6),
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.add_circle_outline),
                    label: Text(
                      session.rol == 'entrenador'
                          ? 'Reservar pista para el equipo'
                          : 'Reservar una pista',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 32),

                // ── Mis reservas (todos) ──
                const Row(
                  children: [
                    Icon(Icons.calendar_today, color: Colors.white70, size: 16),
                    SizedBox(width: 8),
                    Text(
                      'MIS RESERVAS',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        letterSpacing: 1.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                StreamBuilder<List<Reserva>>(
                  stream: reservaProvider.reservasByUser(session.uid),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: CircularProgressIndicator(color: Colors.white),
                      );
                    }
                    final reservas = snapshot.data ?? [];
                    if (reservas.isEmpty) {
                      return _cardVacia('Aún no tienes reservas');
                    }
                    return Column(
                      children: reservas
                          .map(
                            (r) => _reservaCard(
                              context,
                              r,
                              reservaProvider,
                              session.uid,
                              false,
                            ),
                          )
                          .toList(),
                    );
                  },
                ),

                // ── Reservas del equipo (solo jugador con entrenadorUid) ──
                if (session.rol == 'jugador' &&
                    session.entrenadorUid.isNotEmpty) ...[
                  const SizedBox(height: 32),
                  const Row(
                    children: [
                      Icon(Icons.groups, color: Colors.white70, size: 16),
                      SizedBox(width: 8),
                      Text(
                        'RESERVAS DE MI EQUIPO',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                          letterSpacing: 1.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  StreamBuilder<List<Reserva>>(
                    stream: reservaProvider.reservasDeEntrenador(
                      session.entrenadorUid,
                    ),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(
                          child: CircularProgressIndicator(color: Colors.white),
                        );
                      }
                      final reservas = snapshot.data ?? [];
                      if (reservas.isEmpty) {
                        return _cardVacia('No hay reservas de equipo');
                      }
                      return Column(
                        children: reservas
                            .map(
                              (r) => _reservaCard(
                                context,
                                r,
                                reservaProvider,
                                session.uid,
                                true,
                              ),
                            )
                            .toList(),
                      );
                    },
                  ),
                ],

                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _cardVacia(String texto) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white12,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white24),
      ),
      child: Row(
        children: [
          const Icon(Icons.hourglass_empty, color: Colors.white38, size: 20),
          const SizedBox(width: 12),
          Text(
            texto,
            style: const TextStyle(color: Colors.white54, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _reservaCard(
    BuildContext context,
    Reserva r,
    ReservaProvider provider,
    String uid,
    bool esDeEquipo,
  ) {
    final asiste = r.asistencia[uid]; // null = no ha respondido aún

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white12,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                _iconoPorPista(r.pistaNombre),
                color: Colors.white70,
                size: 22,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      r.pistaNombre,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${r.fecha.day}/${r.fecha.month}/${r.fecha.year}  ·  ${r.horaInicio} - ${r.horaFin}',
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              // Botón cancelar solo en reservas propias
              if (!esDeEquipo)
                IconButton(
                  onPressed: () async {
                    provider.delete(r.id);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Reserva cancelada'),
                          backgroundColor: Colors.orange,
                        ),
                      );
                    }
                  },
                  icon: const Icon(
                    Icons.cancel_outlined,
                    color: Colors.redAccent,
                    size: 22,
                  ),
                  tooltip: 'Cancelar reserva',
                ),
            ],
          ),

          // ── Botones de asistencia (solo en reservas del equipo) ──
          if (esDeEquipo) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                const Text(
                  '¿Puedes asistir?',
                  style: TextStyle(color: Colors.white54, fontSize: 12),
                ),
                const SizedBox(width: 12),
                // Botón SÍ
                GestureDetector(
                  onTap: () => provider.actualizarAsistencia(r.id, uid, true),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: asiste == true ? Colors.green : Colors.white12,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: asiste == true ? Colors.green : Colors.white24,
                      ),
                    ),
                    child: Text(
                      '✓ Sí',
                      style: TextStyle(
                        color: asiste == true ? Colors.white : Colors.white54,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Botón NO
                GestureDetector(
                  onTap: () => provider.actualizarAsistencia(r.id, uid, false),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: asiste == false
                          ? Colors.redAccent
                          : Colors.white12,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: asiste == false
                            ? Colors.redAccent
                            : Colors.white24,
                      ),
                    ),
                    child: Text(
                      '✗ No',
                      style: TextStyle(
                        color: asiste == false ? Colors.white : Colors.white54,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
