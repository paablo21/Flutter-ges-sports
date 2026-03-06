import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ejemplo_widget_basic/providers/equipo_provider.dart';
import 'package:ejemplo_widget_basic/models/equipo.dart';
import 'package:ejemplo_widget_basic/screens/equipos/equipos_form_screen.dart';

class EquiposScreen extends StatelessWidget {
  const EquiposScreen({super.key});

  IconData _iconoPorDeporte(String deporte) {
    final d = deporte.toLowerCase();
    if (d.contains('fútbol') || d.contains('futbol'))
      return Icons.sports_soccer;
    if (d.contains('tenis')) return Icons.sports_tennis;
    if (d.contains('pádel') || d.contains('padel')) return Icons.sports_tennis;
    if (d.contains('baloncesto')) return Icons.sports_basketball;
    return Icons.sports;
  }

  @override
  Widget build(BuildContext context) {
    final equipoProvider = context.read<EquipoProvider>();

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
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                    ),
                    const Text(
                      'Gestión de Equipos',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: StreamBuilder<List<Equipo>>(
                  stream: equipoProvider.equipos,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return const Center(
                        child: Text(
                          'Error al cargar equipos',
                          style: TextStyle(color: Colors.white),
                        ),
                      );
                    }
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: CircularProgressIndicator(color: Colors.white),
                      );
                    }
                    final equipos = snapshot.data ?? [];
                    if (equipos.isEmpty) {
                      return const Center(
                        child: Text(
                          'No hay equipos',
                          style: TextStyle(color: Colors.white54),
                        ),
                      );
                    }
                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: equipos.length,
                      itemBuilder: (context, index) =>
                          _equipoCard(context, equipos[index], equipoProvider),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF64B5F6),
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const EquipoFormScreen()),
        ),
        child: const Icon(Icons.add, color: Colors.black),
      ),
    );
  }

  Widget _equipoCard(
    BuildContext context,
    Equipo equipo,
    EquipoProvider provider,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white12,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white24),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: Colors.white24,
            child: Icon(
              _iconoPorDeporte(equipo.deporte),
              color: Colors.white70,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  equipo.nombre,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${equipo.deporte.toUpperCase()} · ${equipo.entrenadorNombre}',
                  style: const TextStyle(
                    color: Colors.white54,
                    fontSize: 11,
                    letterSpacing: 1.0,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => EquipoFormScreen(equipo: equipo),
              ),
            ),
            icon: const Icon(Icons.edit_outlined, color: Colors.white70),
          ),
          IconButton(
            onPressed: () => _confirmarEliminar(context, equipo, provider),
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
          ),
        ],
      ),
    );
  }

  void _confirmarEliminar(
    BuildContext context,
    Equipo equipo,
    EquipoProvider provider,
  ) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Eliminar equipo'),
        content: Text('¿Seguro que quieres eliminar "${equipo.nombre}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              provider.delete(equipo.id);
              Navigator.pop(context);
            },
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
