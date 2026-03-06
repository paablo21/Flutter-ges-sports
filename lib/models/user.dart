class User {
  final String id;
  final String nombre;
  final String rol;
  final String imagen;
  final int colorfondo;
  bool activo;
  final String equipoId; // 👈 equipo al que pertenece (jugador/entrenador)

  User({
    required this.id,
    required this.nombre,
    required this.rol,
    required this.imagen,
    required this.colorfondo,
    this.activo = true,
    this.equipoId = '',
  });

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'] ?? '',
      nombre: map['nombre'] ?? '',
      rol: map['rol'] ?? '',
      imagen: map['imagen'] ?? 'assets/images/jugador.png',
      colorfondo: map['colorfondo'] ?? 1,
      activo: map['activo'] ?? true,
      equipoId: map['equipoId'] ?? '',
    );
  }

  factory User.fromDoc(String id, Map<String, dynamic> map) {
    return User(
      id: id,
      nombre: map['nombre'] ?? '',
      rol: map['rol'] ?? '',
      imagen: map['imagen'] ?? 'assets/images/jugador.png',
      colorfondo: map['colorfondo'] ?? 1,
      activo: map['activo'] ?? true,
      equipoId: map['equipoId'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nombre': nombre,
      'rol': rol,
      'imagen': imagen,
      'colorfondo': colorfondo,
      'activo': activo,
      if (equipoId.isNotEmpty) 'equipoId': equipoId,
    };
  }

  User copyWith({String? nombre, String? rol, bool? activo, String? equipoId}) {
    return User(
      id: id,
      nombre: nombre ?? this.nombre,
      rol: rol ?? this.rol,
      imagen: imagen,
      colorfondo: colorfondo,
      activo: activo ?? this.activo,
      equipoId: equipoId ?? this.equipoId,
    );
  }
}
