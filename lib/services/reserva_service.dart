import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ejemplo_widget_basic/models/reserva.dart';

class ReservaService {
  final _ref = FirebaseFirestore.instance.collection('reservas');

  // Reservas propias de un usuario
  Stream<List<Reserva>> getReservasByUser(String uid) {
    return _ref
        .where('uid', isEqualTo: uid)
        .snapshots()
        .map(
          (snap) =>
              snap.docs.map((d) => Reserva.fromDoc(d.id, d.data())).toList(),
        );
  }

  // Reservas de equipo hechas por un entrenador (para que las vea el jugador)
  Stream<List<Reserva>> getReservasDeEntrenador(String entrenadorUid) {
    return _ref
        .where('uid', isEqualTo: entrenadorUid)
        .where('tipo', isEqualTo: 'equipo')
        .snapshots()
        .map(
          (snap) =>
              snap.docs.map((d) => Reserva.fromDoc(d.id, d.data())).toList(),
        );
  }

  // Todas las reservas (para el admin)
  Stream<List<Reserva>> getAllReservas() {
    return _ref
        .orderBy('fecha')
        .snapshots()
        .map(
          (snap) =>
              snap.docs.map((d) => Reserva.fromDoc(d.id, d.data())).toList(),
        );
  }

  // Crear reserva
  Future<void> addReserva(Reserva reserva) async {
    await _ref.add(reserva.toMap());
  }

  // Eliminar reserva
  Future<void> deleteReserva(String id) async {
    await _ref.doc(id).delete();
  }

  // Actualizar asistencia de un jugador
  Future<void> actualizarAsistencia(
    String reservaId,
    String uid,
    bool asiste,
  ) async {
    await _ref.doc(reservaId).update({'asistencia.$uid': asiste});
  }
}
