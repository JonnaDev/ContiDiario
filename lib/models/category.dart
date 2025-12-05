class Category {
  final int? id;
  final String name;
  final String icon; // Nombre del icono de Flutter
  final String color; // Código hexadecimal
  final int? createdBy; // ID del usuario que lo creó (admin)
  final String createdAt;
  final int isActive; // 1 activo, 0 inactivo

  Category({
    this.id,
    required this.name,
    required this.icon,
    required this.color,
    this.createdBy,
    required this.createdAt,
    this.isActive = 1,
  });

  // Convertir de Map (SQLite) a Category
  factory Category.fromMap(Map<String, dynamic> map) {
    return Category(
      id: map['id'] as int?,
      name: map['name'] as String,
      icon: map['icon'] as String,
      color: map['color'] as String,
      createdBy: map['created_by'] as int?,
      createdAt: map['created_at'] as String,
      isActive: map['is_active'] as int? ?? 1,
    );
  }

  // Convertir de Category a Map (SQLite)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'icon': icon,
      'color': color,
      'created_by': createdBy,
      'created_at': createdAt,
      'is_active': isActive,
    };
  }

  // Copiar con cambios
  Category copyWith({
    int? id,
    String? name,
    String? icon,
    String? color,
    int? createdBy,
    String? createdAt,
    int? isActive,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      isActive: isActive ?? this.isActive,
    );
  }

  // Para debugging
  @override
  String toString() {
    return 'Category{id: $id, name: $name, icon: $icon, color: $color, isActive: $isActive}';
  }

  // Verificar si está activo
  bool get isCategoryActive => isActive == 1;
}
