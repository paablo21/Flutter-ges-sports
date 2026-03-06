import 'package:cloud_firestore/cloud_firestore.dart';

class Reserva {
  final String id;
  final String pistaId;
  final String pistaNombre;
  final DateTime fecha;
  final String horaInicio;
  final String horaFin;
  final String uid;
  final String nombreUsuario;
  final String tipo; // "individual" o "equipo"
  final Map<String, bool> asistencia; // 👈 uid → true/false

  Reserva({
    required this.id,
    required this.pistaId,
    required this.pistaNombre,
    required this.fecha,
    required this.horaInicio,
    required this.horaFin,
    required this.uid,
    required this.nombreUsuario,
    required this.tipo,
    this.asistencia = const {}, // 👈 por defecto vacío
  });

  factory Reserva.fromDoc(String id, Map<String, dynamic> map) {
    // Convertimos el mapa de asistencia de Firestore a Map<String, bool>
    final asistenciaRaw = map['asistencia'] as Map<String, dynamic>? ?? {};
    final asistencia = asistenciaRaw.map(
      (key, value) => MapEntry(key, value as bool),
    );

    return Reserva(
      id: id,
      pistaId: map['pistaId'] ?? '',
      pistaNombre: map['pistaNombre'] ?? '',
      fecha: (map['fecha'] as Timestamp).toDate(),
      horaInicio: map['horaInicio'] ?? '',
      horaFin: map['horaFin'] ?? '',
      uid: map['uid'] ?? '',
      nombreUsuario: map['nombreUsuario'] ?? '',
      tipo: map['tipo'] ?? 'individual',
      asistencia: asistencia,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'pistaId': pistaId,
      'pistaNombre': pistaNombre,
      'fecha': Timestamp.fromDate(fecha),
      'horaInicio': horaInicio,
      'horaFin': horaFin,
      'uid': uid,
      'nombreUsuario': nombreUsuario,
      'tipo': tipo,
      'asistencia': asistencia,
    };
  }
}
