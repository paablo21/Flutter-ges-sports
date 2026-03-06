import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ejemplo_widget_basic/providers/pista_provider.dart';
import 'package:ejemplo_widget_basic/models/pista.dart';
import 'package:ejemplo_widget_basic/screens/pistas/pistas_form_screen.dart';

class PistasScreen extends StatelessWidget {
  const PistasScreen({super.key});

  IconData _iconoPorTipo(String tipo) {
    final t = tipo.toLowerCase();
    if (t.contains('fútbol') || t.contains('futbol'))
      return Icons.sports_soccer;
    if (t.contains('tenis')) return Icons.sports_tennis;
    if (t.contains('pádel') || t.contains('padel')) return Icons.sports_tennis;
    if (t.contains('baloncesto')) return Icons.sports_basketball;
    return Icons.sports;
  }

  @override
  Widget build(BuildContext context) {
    final pistaProvider = context.read<PistaProvider>();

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
                      'Gestión de Pistas',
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
                child: StreamBuilder<List<Pista>>(
                  stream: pistaProvider.pistas,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return const Center(
                        child: Text(
                          'Error al cargar pistas',
                          style: TextStyle(color: Colors.white),
                        ),
                      );
                    }
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: CircularProgressIndicator(color: Colors.white),
                      );
                    }
                    final pistas = snapshot.data ?? [];
                    if (pistas.isEmpty) {
                      return const Center(
                        child: Text(
                          'No hay pistas',
                          style: TextStyle(color: Colors.white54),
                        ),
                      );
                    }
                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: pistas.length,
                      itemBuilder: (context, index) =>
                          _pistaCard(context, pistas[index], pistaProvider),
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
          MaterialPageRoute(builder: (_) => const PistaFormScreen()),
        ),
        child: const Icon(Icons.add, color: Colors.black),
      ),
    );
  }

  Widget _pistaCard(BuildContext context, Pista pista, PistaProvider provider) {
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
              _iconoPorTipo(pista.tipo),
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
                  pista.nombre,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  pista.tipo.toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white54,
                    fontSize: 11,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: pista.disponible,
            activeColor: const Color(0xFF64B5F6),
            onChanged: (value) =>
                provider.update(pista.id, pista.copyWith(disponible: value)),
          ),
          IconButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => PistaFormScreen(pista: pista)),
            ),
            icon: const Icon(Icons.edit_outlined, color: Colors.white70),
          ),
          IconButton(
            onPressed: () => _confirmarEliminar(context, pista, provider),
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
          ),
        ],
      ),
    );
  }

  void _confirmarEliminar(
    BuildContext context,
    Pista pista,
    PistaProvider provider,
  ) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Eliminar pista'),
        content: Text('¿Seguro que quieres eliminar "${pista.nombre}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              provider.delete(pista.id);
              Navigator.pop(context);
            },
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
