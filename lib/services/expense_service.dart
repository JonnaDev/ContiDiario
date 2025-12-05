import '../core/database/database_helper.dart';
import '../models/expense.dart';

class ExpenseService {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  // Crear nuevo gasto
  Future<Map<String, dynamic>> createExpense({
    required int userId,
    required int categoryId,
    required double amount,
    String? description,
    required String date,
  }) async {
    try {
      final db = await _dbHelper.database;

      if (amount <= 0) {
        return {
          'success': false,
          'message': 'El monto debe ser mayor a 0',
        };
      }

      final expenseId = await db.insert('expenses', {
        'user_id': userId,
        'category_id': categoryId,
        'amount': amount,
        'description': description,
        'date': date,
        'created_at': DateTime.now().toIso8601String(),
      });

      final expense = await getExpenseById(expenseId);

      return {
        'success': true,
        'message': 'Gasto registrado exitosamente',
        'expense': expense,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error al registrar gasto: ${e.toString()}',
      };
    }
  }

  // Obtener gasto por ID
  Future<Expense?> getExpenseById(int id) async {
    try {
      final db = await _dbHelper.database;
      final results = await db.rawQuery('''
        SELECT
          e.*,
          c.name as category_name,
          c.icon as category_icon,
          c.color as category_color
        FROM expenses e
        LEFT JOIN categories c ON e.category_id = c.id
        WHERE e.id = ?
      ''', [id]);

      if (results.isEmpty) return null;
      return Expense.fromMap(results.first);
    } catch (e) {
      return null;
    }
  }

  // Obtener todos los gastos de un usuario
  Future<List<Expense>> getUserExpenses({
    required int userId,
    String? startDate,
    String? endDate,
    int? categoryId,
  }) async {
    try {
      final db = await _dbHelper.database;

      String query = '''
        SELECT
          e.*,
          c.name as category_name,
          c.icon as category_icon,
          c.color as category_color
        FROM expenses e
        LEFT JOIN categories c ON e.category_id = c.id
        WHERE e.user_id = ?
      ''';

      List<dynamic> args = [userId];

      if (startDate != null) {
        query += ' AND e.date >= ?';
        args.add(startDate);
      }

      if (endDate != null) {
        query += ' AND e.date <= ?';
        args.add(endDate);
      }

      if (categoryId != null) {
        query += ' AND e.category_id = ?';
        args.add(categoryId);
      }

      query += ' ORDER BY e.date DESC, e.created_at DESC';

      final results = await db.rawQuery(query, args);
      return results.map((map) => Expense.fromMap(map)).toList();
    } catch (e) {
      return [];
    }
  }

  // Obtener gastos por rango de fechas
  Future<List<Expense>> getExpensesByDateRange({
    required int userId,
    required String startDate,
    required String endDate,
  }) async {
    return getUserExpenses(
      userId: userId,
      startDate: startDate,
      endDate: endDate,
    );
  }

  // Obtener gastos del día
  Future<List<Expense>> getTodayExpenses(int userId) async {
    final today = DateTime.now().toIso8601String().split('T')[0];
    return getUserExpenses(userId: userId, startDate: today, endDate: today);
  }

  // Obtener gastos del mes
  Future<List<Expense>> getMonthExpenses(int userId, DateTime month) async {
    final startDate = DateTime(month.year, month.month, 1)
        .toIso8601String()
        .split('T')[0];
    final endDate = DateTime(month.year, month.month + 1, 0)
        .toIso8601String()
        .split('T')[0];

    return getExpensesByDateRange(
      userId: userId,
      startDate: startDate,
      endDate: endDate,
    );
  }

  // Actualizar gasto
  Future<Map<String, dynamic>> updateExpense(Expense expense) async {
    try {
      final db = await _dbHelper.database;

      if (expense.amount <= 0) {
        return {
          'success': false,
          'message': 'El monto debe ser mayor a 0',
        };
      }

      final updatedExpense = expense.copyWith(
        updatedAt: DateTime.now().toIso8601String(),
      );

      await db.update(
        'expenses',
        updatedExpense.toMap(),
        where: 'id = ?',
        whereArgs: [expense.id],
      );

      return {
        'success': true,
        'message': 'Gasto actualizado exitosamente',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error al actualizar gasto: ${e.toString()}',
      };
    }
  }

  // Eliminar gasto
  Future<Map<String, dynamic>> deleteExpense(int expenseId) async {
    try {
      final db = await _dbHelper.database;

      await db.delete(
        'expenses',
        where: 'id = ?',
        whereArgs: [expenseId],
      );

      return {
        'success': true,
        'message': 'Gasto eliminado exitosamente',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error al eliminar gasto: ${e.toString()}',
      };
    }
  }

  // Obtener total de gastos por período
  Future<double> getTotalExpenses({
    required int userId,
    String? startDate,
    String? endDate,
    int? categoryId,
  }) async {
    try {
      final expenses = await getUserExpenses(
        userId: userId,
        startDate: startDate,
        endDate: endDate,
        categoryId: categoryId,
      );

      return expenses.fold<double>(0.0, (sum, expense) => sum + expense.amount);
    } catch (e) {
      return 0.0;
    }
  }

  // Obtener gastos por categoría
  Future<Map<String, dynamic>> getExpensesByCategory(int userId) async {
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
        LEFT JOIN expenses e ON c.id = e.category_id AND e.user_id = ?
        GROUP BY c.id
        ORDER BY total DESC
      ''', [userId]);

      return {
        'success': true,
        'data': results,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error al obtener gastos por categoría',
        'data': [],
      };
    }
  }

  // Obtener estadísticas del mes
  Future<Map<String, dynamic>> getMonthlyStats(int userId) async {
    try {
      final now = DateTime.now();
      final monthExpenses = await getMonthExpenses(userId, now);
      final todayExpenses = await getTodayExpenses(userId);

      final monthTotal = monthExpenses.fold<double>(
        0.0,
        (sum, expense) => sum + expense.amount,
      );
      final todayTotal = todayExpenses.fold<double>(
        0.0,
        (sum, expense) => sum + expense.amount,
      );

      return {
        'success': true,
        'monthTotal': monthTotal,
        'todayTotal': todayTotal,
        'monthCount': monthExpenses.length,
        'todayCount': todayExpenses.length,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error al obtener estadísticas',
      };
    }
  }
}
