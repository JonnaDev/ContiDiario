import '../core/database/database_helper.dart';

class AdminStatsService {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  // Obtener estadísticas globales del sistema
  Future<Map<String, dynamic>> getSystemStats() async {
    try {
      final db = await _dbHelper.database;

      // Total de usuarios
      final totalUsers = await db.rawQuery('SELECT COUNT(*) as count FROM users');

      // Usuarios activos
      final activeUsers = await db.rawQuery(
        'SELECT COUNT(*) as count FROM users WHERE is_active = 1',
      );

      // Total de gastos
      final totalExpenses = await db.rawQuery('SELECT COUNT(*) as count FROM expenses');

      // Suma total de gastos
      final totalAmount = await db.rawQuery('SELECT COALESCE(SUM(amount), 0) as total FROM expenses');

      // Total de categorías
      final totalCategories = await db.rawQuery('SELECT COUNT(*) as count FROM categories WHERE is_active = 1');

      // Promedio de gastos por usuario
      final avgPerUser = await db.rawQuery('''
        SELECT AVG(user_total) as average
        FROM (
          SELECT user_id, SUM(amount) as user_total
          FROM expenses
          GROUP BY user_id
        )
      ''');

      return {
        'success': true,
        'totalUsers': totalUsers.first['count'] ?? 0,
        'activeUsers': activeUsers.first['count'] ?? 0,
        'totalExpenses': totalExpenses.first['count'] ?? 0,
        'totalAmount': (totalAmount.first['total'] as num?)?.toDouble() ?? 0.0,
        'totalCategories': totalCategories.first['count'] ?? 0,
        'avgPerUser': (avgPerUser.first['average'] as num?)?.toDouble() ?? 0.0,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error al obtener estadísticas: ${e.toString()}',
      };
    }
  }

  // Obtener categorías más usadas en el sistema
  Future<List<Map<String, dynamic>>> getMostUsedCategories({int limit = 10}) async {
    try {
      final db = await _dbHelper.database;

      final results = await db.rawQuery('''
        SELECT
          c.id,
          c.name,
          c.icon,
          c.color,
          COUNT(e.id) as usage_count,
          COALESCE(SUM(e.amount), 0) as total_amount
        FROM categories c
        LEFT JOIN expenses e ON c.id = e.category_id
        WHERE c.is_active = 1
        GROUP BY c.id
        ORDER BY usage_count DESC, total_amount DESC
        LIMIT ?
      ''', [limit]);

      return results;
    } catch (e) {
      return [];
    }
  }

  // Obtener usuarios con más gastos
  Future<List<Map<String, dynamic>>> getTopSpenders({int limit = 10}) async {
    try {
      final db = await _dbHelper.database;

      final results = await db.rawQuery('''
        SELECT
          u.id,
          u.username,
          u.full_name,
          u.email,
          COUNT(e.id) as expense_count,
          COALESCE(SUM(e.amount), 0) as total_amount
        FROM users u
        LEFT JOIN expenses e ON u.id = e.user_id
        WHERE u.is_active = 1
        GROUP BY u.id
        HAVING expense_count > 0
        ORDER BY total_amount DESC
        LIMIT ?
      ''', [limit]);

      return results;
    } catch (e) {
      return [];
    }
  }

  // Obtener tendencia de gastos por mes (últimos 6 meses)
  Future<List<Map<String, dynamic>>> getExpenseTrend({int months = 6}) async {
    try {
      final db = await _dbHelper.database;
      final now = DateTime.now();
      final results = <Map<String, dynamic>>[];

      for (int i = months - 1; i >= 0; i--) {
        final targetDate = DateTime(now.year, now.month - i, 1);
        final startDate = targetDate.toIso8601String().split('T')[0];
        final endDate = DateTime(targetDate.year, targetDate.month + 1, 0)
            .toIso8601String()
            .split('T')[0];

        final monthData = await db.rawQuery('''
          SELECT
            COUNT(*) as expense_count,
            COALESCE(SUM(amount), 0) as total_amount
          FROM expenses
          WHERE date >= ? AND date <= ?
        ''', [startDate, endDate]);

        results.add({
          'month': targetDate.month,
          'year': targetDate.year,
          'monthName': _getMonthName(targetDate.month),
          'expenseCount': monthData.first['expense_count'] ?? 0,
          'totalAmount': (monthData.first['total_amount'] as num?)?.toDouble() ?? 0.0,
        });
      }

      return results;
    } catch (e) {
      return [];
    }
  }

  // Obtener distribución de gastos por categoría (global)
  Future<List<Map<String, dynamic>>> getCategoryDistribution() async {
    try {
      final db = await _dbHelper.database;

      final results = await db.rawQuery('''
        SELECT
          c.id,
          c.name,
          c.icon,
          c.color,
          COUNT(e.id) as count,
          COALESCE(SUM(e.amount), 0) as total
        FROM categories c
        LEFT JOIN expenses e ON c.id = e.category_id
        WHERE c.is_active = 1
        GROUP BY c.id
        HAVING count > 0
        ORDER BY total DESC
      ''');

      return results;
    } catch (e) {
      return [];
    }
  }

  // Obtener promedio de gastos diarios
  Future<Map<String, dynamic>> getDailyAverage() async {
    try {
      final db = await _dbHelper.database;

      final result = await db.rawQuery('''
        SELECT
          COUNT(DISTINCT date) as days_with_expenses,
          COUNT(*) as total_expenses,
          COALESCE(SUM(amount), 0) as total_amount
        FROM expenses
      ''');

      final data = result.first;
      final daysWithExpenses = data['days_with_expenses'] as int? ?? 0;
      final totalExpenses = data['total_expenses'] as int? ?? 0;
      final totalAmount = (data['total_amount'] as num?)?.toDouble() ?? 0.0;

      return {
        'success': true,
        'daysWithExpenses': daysWithExpenses,
        'totalExpenses': totalExpenses,
        'totalAmount': totalAmount,
        'avgExpensesPerDay': daysWithExpenses > 0 ? totalExpenses / daysWithExpenses : 0.0,
        'avgAmountPerDay': daysWithExpenses > 0 ? totalAmount / daysWithExpenses : 0.0,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error al calcular promedios: ${e.toString()}',
      };
    }
  }

  String _getMonthName(int month) {
    const months = [
      'Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun',
      'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic'
    ];
    return months[month - 1];
  }
}
