import 'package:flutter/material.dart';
import 'package:ejemplo_widget_basic/models/reserva.dart';
import 'package:ejemplo_widget_basic/services/reserva_service.dart';

class ReservaProvider extends ChangeNotifier {
  final ReservaService _service;

  ReservaProvider(this._service);

  Stream<List<Reserva>> get todasReservas => _service.getAllReservas();

  Stream<List<Reserva>> reservasByUser(String uid) =>
      _service.getReservasByUser(uid);

  Stream<List<Reserva>> reservasDeEntrenador(String entrenadorUid) =>
      _service.getReservasDeEntrenador(entrenadorUid);

  void add(Reserva reserva) {
    _service.addReserva(reserva);
  }

  void delete(String id) {
    _service.deleteReserva(id);
  }

  void actualizarAsistencia(String reservaId, String uid, bool asiste) {
    _service.actualizarAsistencia(reservaId, uid, asiste);
  }
}
