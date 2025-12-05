class User {
  final int? id;
  final String username;
  final String email;
  final String password;
  final String role; // 'admin' o 'user'
  final String? fullName;
  final String createdAt;
  final int isActive; // 1 activo, 0 inactivo

  User({
    this.id,
    required this.username,
    required this.email,
    required this.password,
    required this.role,
    this.fullName,
    required this.createdAt,
    this.isActive = 1,
  });

  // Convertir de Map (SQLite) a User
  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'] as int?,
      username: map['username'] as String,
      email: map['email'] as String,
      password: map['password'] as String,
      role: map['role'] as String,
      fullName: map['full_name'] as String?,
      createdAt: map['created_at'] as String,
      isActive: map['is_active'] as int? ?? 1,
    );
  }

  // Convertir de User a Map (SQLite)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'password': password,
      'role': role,
      'full_name': fullName,
      'created_at': createdAt,
      'is_active': isActive,
    };
  }

  // Copiar con cambios
  User copyWith({
    int? id,
    String? username,
    String? email,
    String? password,
    String? role,
    String? fullName,
    String? createdAt,
    int? isActive,
  }) {
    return User(
      id: id ?? this.id,
      username: username ?? this.username,
      email: email ?? this.email,
      password: password ?? this.password,
      role: role ?? this.role,
      fullName: fullName ?? this.fullName,
      createdAt: createdAt ?? this.createdAt,
      isActive: isActive ?? this.isActive,
    );
  }

  // Para debugging
  @override
  String toString() {
    return 'User{id: $id, username: $username, email: $email, role: $role, fullName: $fullName, isActive: $isActive}';
  }

  // Verificar si es admin
  bool get isAdmin => role == 'admin';

  // Verificar si está activo
  bool get isUserActive => isActive == 1;
}
