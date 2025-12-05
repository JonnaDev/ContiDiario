class Expense {
  final int? id;
  final int userId;
  final int categoryId;
  final double amount;
  final String? description;
  final String date; // ISO8601 date (YYYY-MM-DD)
  final String createdAt;
  final String? updatedAt;

  // Campos opcionales para joins
  String? categoryName;
  String? categoryIcon;
  String? categoryColor;

  Expense({
    this.id,
    required this.userId,
    required this.categoryId,
    required this.amount,
    this.description,
    required this.date,
    required this.createdAt,
    this.updatedAt,
    this.categoryName,
    this.categoryIcon,
    this.categoryColor,
  });

  // Convertir de Map (SQLite) a Expense
  factory Expense.fromMap(Map<String, dynamic> map) {
    return Expense(
      id: map['id'] as int?,
      userId: map['user_id'] as int,
      categoryId: map['category_id'] as int,
      amount: (map['amount'] as num).toDouble(),
      description: map['description'] as String?,
      date: map['date'] as String,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String?,
      // Campos de join
      categoryName: map['category_name'] as String?,
      categoryIcon: map['category_icon'] as String?,
      categoryColor: map['category_color'] as String?,
    );
  }

  // Convertir de Expense a Map (SQLite)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'category_id': categoryId,
      'amount': amount,
      'description': description,
      'date': date,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  // Copiar con cambios
  Expense copyWith({
    int? id,
    int? userId,
    int? categoryId,
    double? amount,
    String? description,
    String? date,
    String? createdAt,
    String? updatedAt,
    String? categoryName,
    String? categoryIcon,
    String? categoryColor,
  }) {
    return Expense(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      categoryId: categoryId ?? this.categoryId,
      amount: amount ?? this.amount,
      description: description ?? this.description,
      date: date ?? this.date,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      categoryName: categoryName ?? this.categoryName,
      categoryIcon: categoryIcon ?? this.categoryIcon,
      categoryColor: categoryColor ?? this.categoryColor,
    );
  }

  // Para debugging
  @override
  String toString() {
    return 'Expense{id: $id, userId: $userId, categoryId: $categoryId, amount: $amount, description: $description, date: $date}';
  }
}
