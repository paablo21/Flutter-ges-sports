class Equipo {
  final String id;
  final String nombre;
  final String deporte;
  final String entrenadorUid;
  final String entrenadorNombre;

  Equipo({
    required this.id,
    required this.nombre,
    required this.deporte,
    required this.entrenadorUid,
    required this.entrenadorNombre,
  });

  factory Equipo.fromDoc(String id, Map<String, dynamic> map) {
    return Equipo(
      id: id,
      nombre: map['nombre'] ?? '',
      deporte: map['deporte'] ?? '',
      entrenadorUid: map['entrenadorUid'] ?? '',
      entrenadorNombre: map['entrenadorNombre'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nombre': nombre,
      'deporte': deporte,
      'entrenadorUid': entrenadorUid,
      'entrenadorNombre': entrenadorNombre,
    };
  }

  Equipo copyWith({
    String? nombre,
    String? deporte,
    String? entrenadorUid,
    String? entrenadorNombre,
  }) {
    return Equipo(
      id: id,
      nombre: nombre ?? this.nombre,
      deporte: deporte ?? this.deporte,
      entrenadorUid: entrenadorUid ?? this.entrenadorUid,
      entrenadorNombre: entrenadorNombre ?? this.entrenadorNombre,
    );
  }
}
