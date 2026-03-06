import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ejemplo_widget_basic/providers/reserva_provider.dart';
import 'package:ejemplo_widget_basic/models/reserva.dart';

class ReservasAdminScreen extends StatelessWidget {
  const ReservasAdminScreen({super.key});

  IconData _iconoPorPista(String pistaNombre) {
    final nombre = pistaNombre.toLowerCase();
    if (nombre.contains('fútbol') || nombre.contains('futbol'))
      return Icons.sports_soccer;
    if (nombre.contains('tenis')) return Icons.sports_tennis;
    if (nombre.contains('pádel') || nombre.contains('padel'))
      return Icons.sports_tennis;
    if (nombre.contains('baloncesto')) return Icons.sports_basketball;
    return Icons.sports;
  }

  @override
  Widget build(BuildContext context) {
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
          child: Column(
            children: [
              // ── Header ──
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                    ),
                    const Text(
                      'Gestión de Reservas',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              // ── Lista ──
              Expanded(
                child: StreamBuilder<List<Reserva>>(
                  stream: reservaProvider.todasReservas,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return const Center(
                        child: Text(
                          'Error al cargar reservas',
                          style: TextStyle(color: Colors.white),
                        ),
                      );
                    }
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: CircularProgressIndicator(color: Colors.white),
                      );
                    }
                    final reservas = snapshot.data ?? [];
                    if (reservas.isEmpty) {
                      return const Center(
                        child: Text(
                          'No hay reservas',
                          style: TextStyle(color: Colors.white54),
                        ),
                      );
                    }
                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: reservas.length,
                      itemBuilder: (context, index) => _reservaCard(
                        context,
                        reservas[index],
                        reservaProvider,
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

  Widget _reservaCard(
    BuildContext context,
    Reserva r,
    ReservaProvider provider,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white12,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white24),
      ),
      child: Row(
        children: [
          // ── Icono deporte ──
          CircleAvatar(
            radius: 22,
            backgroundColor: Colors.white24,
            child: Icon(
              _iconoPorPista(r.pistaNombre),
              color: Colors.white70,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),

          // ── Info reserva ──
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
                  style: const TextStyle(color: Colors.white54, fontSize: 12),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.person, color: Colors.white38, size: 13),
                    const SizedBox(width: 4),
                    Text(
                      r.nombreUsuario,
                      style: const TextStyle(
                        color: Colors.white38,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: r.tipo == 'equipo'
                            ? Colors.blue.withOpacity(0.3)
                            : Colors.green.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        r.tipo.toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          IconButton(
            onPressed: () => _confirmarEliminar(context, r, provider),
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
          ),
        ],
      ),
    );
  }

  void _confirmarEliminar(
    BuildContext context,
    Reserva r,
    ReservaProvider provider,
  ) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Eliminar reserva'),
        content: Text(
          '¿Seguro que quieres eliminar la reserva de ${r.nombreUsuario} en ${r.pistaNombre}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              provider.delete(r.id);
              Navigator.pop(context);
            },
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
