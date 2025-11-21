class Usuario {
  final int? id;
  final String correo;
  final String contrasena;
  final int rolId;
  final bool estado;

  Usuario({
    this.id,
    required this.correo,
    required this.contrasena,
    required this.rolId,
    required this.estado,
  });

  factory Usuario.fromJson(Map<String, dynamic> json) {
    return Usuario(
      id: json['id'],
      correo: json['correo'] ?? '',
      contrasena: json['contrasena'] ?? '',
      rolId: json['rolId'] ?? 1,
      estado: json['estado'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'correo': correo,
      'contrasena': contrasena,
      'rolId': rolId,
      'estado': estado,
    };
  }

  Usuario copyWith({
    int? id,
    String? correo,
    String? contrasena,
    int? rolId,
    bool? estado,
  }) {
    return Usuario(
      id: id ?? this.id,
      correo: correo ?? this.correo,
      contrasena: contrasena ?? this.contrasena,
      rolId: rolId ?? this.rolId,
      estado: estado ?? this.estado,
    );
  }
}

