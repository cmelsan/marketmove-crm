/// Modelo de Cliente
/// 
/// Representa los clientes que realizan compras en la aplicación
/// Los clientes pueden ser individuos o empresas

class Customer {
  final String id;
  final String nombre;
  final String? email;
  final String? telefono;
  final String? direccion;
  final String? ciudad;
  final String? provincia;
  final String? codigoPostal;
  final String? empresa;
  final String? documentoIdentidad; // RUC, DNI, etc
  final String? tipoCliente; // 'persona', 'empresa'
  final String companyId;
  final bool activo;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const Customer({
    required this.id,
    required this.nombre,
    this.email,
    this.telefono,
    this.direccion,
    this.ciudad,
    this.provincia,
    this.codigoPostal,
    this.empresa,
    this.documentoIdentidad,
    this.tipoCliente,
    required this.companyId,
    this.activo = true,
    required this.createdAt,
    this.updatedAt,
  });

  factory Customer.fromJson(Map<String, dynamic> json) {
    return Customer(
      id: json['id'] as String,
      nombre: json['nombre'] as String,
      email: json['email'] as String?,
      telefono: json['telefono'] as String?,
      direccion: json['direccion'] as String?,
      ciudad: json['ciudad'] as String?,
      provincia: json['provincia'] as String?,
      codigoPostal: json['codigo_postal'] as String?,
      empresa: json['empresa'] as String?,
      documentoIdentidad: json['documento_identidad'] as String?,
      tipoCliente: json['tipo_cliente'] as String?,
      companyId: json['company_id'] as String,
      activo: json['activo'] as bool? ?? true,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombre': nombre,
      'email': email,
      'telefono': telefono,
      'direccion': direccion,
      'ciudad': ciudad,
      'provincia': provincia,
      'codigo_postal': codigoPostal,
      'empresa': empresa,
      'documento_identidad': documentoIdentidad,
      'tipo_cliente': tipoCliente,
      'company_id': companyId,
      'activo': activo,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  Customer copyWith({
    String? id,
    String? nombre,
    String? email,
    String? telefono,
    String? direccion,
    String? ciudad,
    String? provincia,
    String? codigoPostal,
    String? empresa,
    String? documentoIdentidad,
    String? tipoCliente,
    String? companyId,
    bool? activo,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Customer(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      email: email ?? this.email,
      telefono: telefono ?? this.telefono,
      direccion: direccion ?? this.direccion,
      ciudad: ciudad ?? this.ciudad,
      provincia: provincia ?? this.provincia,
      codigoPostal: codigoPostal ?? this.codigoPostal,
      empresa: empresa ?? this.empresa,
      documentoIdentidad: documentoIdentidad ?? this.documentoIdentidad,
      tipoCliente: tipoCliente ?? this.tipoCliente,
      companyId: companyId ?? this.companyId,
      activo: activo ?? this.activo,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Tipos de cliente disponibles
  static const String tipoPersona = 'persona';
  static const String tipoEmpresa = 'empresa';
  static const List<String> tiposDisponibles = [tipoPersona, tipoEmpresa];

  /// Información completa del cliente
  String get contactoCompleto {
    final partes = <String>[];
    if (email != null) partes.add(email!);
    if (telefono != null) partes.add(telefono!);
    return partes.join(' | ');
  }

  /// Ubicación completa del cliente
  String get ubicacionCompleta {
    final partes = <String>[];
    if (direccion != null) partes.add(direccion!);
    if (ciudad != null) partes.add(ciudad!);
    if (provincia != null) partes.add(provincia!);
    if (codigoPostal != null) partes.add(codigoPostal!);
    return partes.join(', ');
  }
}
