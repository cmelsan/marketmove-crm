/// Modelo de Usuario Autenticado
/// 
/// Estructura de datos que representa un usuario autenticado en la aplicación
/// Incluye:
/// - id: Identificador único del usuario (desde Supabase)
/// - email: Correo electrónico
/// - displayName: Nombre mostrado
/// - photoUrl: URL de la foto de perfil
/// - phoneNumber: Número de teléfono
/// - role: Rol del usuario (superadmin, owner, empleado)
/// - companyId: ID de la empresa a la que pertenece
/// - permissions: Lista de permisos del usuario
/// - isActive: Si el usuario está activo
/// - isEmailVerified: Si el email ha sido verificado
/// - createdAt: Fecha de creación de la cuenta

class AppAuthUser {
  final String id;
  final String email;
  final String? displayName;
  final String? photoUrl;
  final String? phoneNumber;
  final String? role;
  final String? companyId;
  final List<String>? permissions;
  final bool isActive;
  final bool isEmailVerified;
  final DateTime createdAt;

  AppAuthUser({
    required this.id,
    required this.email,
    this.displayName,
    this.photoUrl,
    this.phoneNumber,
    this.role = 'empleado',
    this.companyId,
    this.permissions,
    this.isActive = true,
    required this.isEmailVerified,
    required this.createdAt,
  });

  /// Convertir desde JSON (Supabase)
  factory AppAuthUser.fromJson(Map<String, dynamic> json) {
    return AppAuthUser(
      id: json['id'] as String,
      email: json['email'] as String,
      displayName: json['full_name'] as String? ?? json['displayName'] as String?,
      photoUrl: json['avatar_url'] as String? ?? json['photoUrl'] as String?,
      phoneNumber: json['phone_number'] as String?,
      role: json['role'] as String? ?? 'empleado',
      companyId: json['company_id'] as String?,
      permissions: json['permissions'] != null
          ? List<String>.from(json['permissions'] as List<dynamic>)
          : null,
      isActive: json['is_active'] as bool? ?? true,
      isEmailVerified: json['isEmailVerified'] as bool? ?? false,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
    );
  }

  /// Convertir a JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'full_name': displayName,
      'avatar_url': photoUrl,
      'phone_number': phoneNumber,
      'role': role,
      'company_id': companyId,
      'permissions': permissions,
      'is_active': isActive,
      'isEmailVerified': isEmailVerified,
      'created_at': createdAt.toIso8601String(),
    };
  }

  /// Copiar con cambios
  AppAuthUser copyWith({
    String? id,
    String? email,
    String? displayName,
    String? photoUrl,
    String? phoneNumber,
    String? role,
    String? companyId,
    List<String>? permissions,
    bool? isActive,
    bool? isEmailVerified,
    DateTime? createdAt,
  }) {
    return AppAuthUser(
      id: id ?? this.id,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      role: role ?? this.role,
      companyId: companyId ?? this.companyId,
      permissions: permissions ?? this.permissions,
      isActive: isActive ?? this.isActive,
      isEmailVerified: isEmailVerified ?? this.isEmailVerified,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Verificar si tiene un permiso específico
  bool tienePermiso(String permiso) {
    return permissions?.contains(permiso) ?? false;
  }

  /// Verificar si es superadmin
  bool esSuperAdmin() => role == 'superadmin';

  /// Verificar si es owner
  bool esOwner() => role == 'owner';

  /// Verificar si es empleado
  bool esEmpleado() => role == 'empleado';
}
