import 'package:flutter/material.dart';

class SessionProvider extends ChangeNotifier {
  String uid = '';
  String nombre = '';
  String rol = '';
  String equipoId = ''; // ID del equipo al que pertenece el jugador
  String entrenadorUid =
      ''; // UID del entrenador del equipo (calculado en AuthGate)

  void setSession(
    String uid,
    String nombre,
    String rol,
    String equipoId,
    String entrenadorUid,
  ) {
    this.uid = uid;
    this.nombre = nombre;
    this.rol = rol;
    this.equipoId = equipoId;
    this.entrenadorUid = entrenadorUid;
    notifyListeners();
  }

  void clearSession() {
    uid = '';
    nombre = '';
    rol = '';
    equipoId = '';
    entrenadorUid = '';
    notifyListeners();
  }
}
