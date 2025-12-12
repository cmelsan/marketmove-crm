/// Modelo de Empresa
/// 
/// Representa las empresas que utilizan MarketMove
/// La aplicación soporta múltiples empresas con datos completamente separados

class Company {
  final String id;
  final String nombre;
  final String? descripcion;
  final String? logo;
  final String? ruc; // Registro Único de Contribuyente
  final String? direccion;
  final String? ciudad;
  final String? provincia;
  final String? codigoPostal;
  final String? telefono;
  final String? email;
  final String? sitioWeb;
  final String? monedaPredeterminada; // USD, PEN, MXN, etc
  final bool activa;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const Company({
    required this.id,
    required this.nombre,
    this.descripcion,
    this.logo,
    this.ruc,
    this.direccion,
    this.ciudad,
    this.provincia,
    this.codigoPostal,
    this.telefono,
    this.email,
    this.sitioWeb,
    this.monedaPredeterminada = 'USD',
    this.activa = true,
    required this.createdAt,
    this.updatedAt,
  });

  factory Company.fromJson(Map<String, dynamic> json) {
    return Company(
      id: json['id'] as String,
      nombre: json['nombre'] as String,
      descripcion: json['descripcion'] as String?,
      logo: json['logo'] as String?,
      ruc: json['ruc'] as String?,
      direccion: json['direccion'] as String?,
      ciudad: json['ciudad'] as String?,
      provincia: json['provincia'] as String?,
      codigoPostal: json['codigo_postal'] as String?,
      telefono: json['telefono'] as String?,
      email: json['email'] as String?,
      sitioWeb: json['sitio_web'] as String?,
      monedaPredeterminada: json['moneda_predeterminada'] as String? ?? 'USD',
      activa: json['activa'] as bool? ?? true,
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
      'descripcion': descripcion,
      'logo': logo,
      'ruc': ruc,
      'direccion': direccion,
      'ciudad': ciudad,
      'provincia': provincia,
      'codigo_postal': codigoPostal,
      'telefono': telefono,
      'email': email,
      'sitio_web': sitioWeb,
      'moneda_predeterminada': monedaPredeterminada,
      'activa': activa,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  Company copyWith({
    String? id,
    String? nombre,
    String? descripcion,
    String? logo,
    String? ruc,
    String? direccion,
    String? ciudad,
    String? provincia,
    String? codigoPostal,
    String? telefono,
    String? email,
    String? sitioWeb,
    String? monedaPredeterminada,
    bool? activa,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Company(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      descripcion: descripcion ?? this.descripcion,
      logo: logo ?? this.logo,
      ruc: ruc ?? this.ruc,
      direccion: direccion ?? this.direccion,
      ciudad: ciudad ?? this.ciudad,
      provincia: provincia ?? this.provincia,
      codigoPostal: codigoPostal ?? this.codigoPostal,
      telefono: telefono ?? this.telefono,
      email: email ?? this.email,
      sitioWeb: sitioWeb ?? this.sitioWeb,
      monedaPredeterminada: monedaPredeterminada ?? this.monedaPredeterminada,
      activa: activa ?? this.activa,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Información de contacto completa
  String get contactoCompleto {
    final partes = <String>[];
    if (email != null) partes.add(email!);
    if (telefono != null) partes.add(telefono!);
    if (sitioWeb != null) partes.add(sitioWeb!);
    return partes.join(' | ');
  }

  /// Ubicación completa de la empresa
  String get ubicacionCompleta {
    final partes = <String>[];
    if (direccion != null) partes.add(direccion!);
    if (ciudad != null) partes.add(ciudad!);
    if (provincia != null) partes.add(provincia!);
    if (codigoPostal != null) partes.add(codigoPostal!);
    return partes.join(', ');
  }

  /// Información de identificación
  String get identificacion {
    return ruc ?? 'N/A';
  }

  /// Monedas soportadas
  static const String usd = 'USD';
  static const String pen = 'PEN'; // Peruvian Sol
  static const String mxn = 'MXN'; // Mexican Peso
  static const String clp = 'CLP'; // Chilean Peso
  static const String eur = 'EUR';

  static const List<String> monedasDisponibles = [usd, pen, mxn, clp, eur];

  /// Símbolo de la moneda
  String get simboloMoneda {
    switch (monedaPredeterminada) {
      case usd:
        return '\$';
      case pen:
        return 'S/';
      case mxn:
        return '\$';
      case clp:
        return '\$';
      case eur:
        return '€';
      default:
        return monedaPredeterminada ?? '\$';
    }
  }
}
