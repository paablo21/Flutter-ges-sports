class Pista {
  final String id;
  final String nombre;
  final String tipo; // Fútbol, Tenis, Pádel...
  final String descripcion;
  final bool disponible;

  Pista({
    required this.id,
    required this.nombre,
    required this.tipo,
    required this.descripcion,
    this.disponible = true,
  });

  factory Pista.fromDoc(String id, Map<String, dynamic> map) {
    return Pista(
      id: id,
      nombre: map['nombre'] ?? '',
      tipo: map['tipo'] ?? '',
      descripcion: map['descripcion'] ?? '',
      disponible: map['disponible'] ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nombre': nombre,
      'tipo': tipo,
      'descripcion': descripcion,
      'disponible': disponible,
    };
  }

  Pista copyWith({
    String? nombre,
    String? tipo,
    String? descripcion,
    bool? disponible,
  }) {
    return Pista(
      id: id,
      nombre: nombre ?? this.nombre,
      tipo: tipo ?? this.tipo,
      descripcion: descripcion ?? this.descripcion,
      disponible: disponible ?? this.disponible,
    );
  }
}
