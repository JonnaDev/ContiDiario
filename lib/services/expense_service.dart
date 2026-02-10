import '../models/expense.dart';
import 'api_service.dart';

class ExpenseService {
  final ApiService _api = ApiService();

  // Crear nuevo gasto
  Future<Map<String, dynamic>> createExpense({
    required int userId,
    required int categoryId,
    required double amount,
    String? description,
    required String date,
  }) async {
    try {
      final response = await _api.post('/expenses', {
        'category_id': categoryId,
        'amount': amount,
        'date': date,
        'description': description,
      });

      if (response['success'] == true) {
        final expenseData = response['expense'];
        final expense = _mapExpenseFromApi(expenseData);

        return {
          'success': true,
          'message': response['message'] ?? 'Gasto registrado exitosamente',
          'expense': expense,
        };
      }

      return response;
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
      final expenses = await getUserExpenses(userId: 0);
      return expenses.firstWhere(
        (exp) => exp.id == id,
        orElse: () => throw Exception('Expense not found'),
      );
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
      final response = await _api.get('/expenses');

      if (response['success'] == true) {
        final expensesData = response['expenses'] as List;
        var expenses = expensesData.map((data) => _mapExpenseFromApi(data)).toList();

        // Filtrar por fechas si se especifican (filtrado local)
        if (startDate != null) {
          expenses = expenses.where((e) => e.date.compareTo(startDate) >= 0).toList();
        }
        if (endDate != null) {
          expenses = expenses.where((e) => e.date.compareTo(endDate) <= 0).toList();
        }
        if (categoryId != null) {
          expenses = expenses.where((e) => e.categoryId == categoryId).toList();
        }

        return expenses;
      }

      return [];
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
      final response = await _api.put('/expenses/${expense.id}', {
        'category_id': expense.categoryId,
        'amount': expense.amount,
        'date': expense.date,
        'description': expense.description,
      });

      if (response['success'] == true) {
        return {
          'success': true,
          'message': response['message'] ?? 'Gasto actualizado exitosamente',
        };
      }

      return response;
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
      final response = await _api.delete('/expenses/$expenseId');

      if (response['success'] == true) {
        return {
          'success': true,
          'message': response['message'] ?? 'Gasto eliminado exitosamente',
        };
      }

      return response;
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
      final response = await _api.get('/expenses/stats');

      if (response['success'] == true && response['stats'] != null) {
        final stats = response['stats'];
        final byCategory = stats['by_category'] as List;

        return {
          'success': true,
          'data': byCategory.map((item) {
            final category = item['category'];
            return {
              'id': category['id'],
              'name': category['name'],
              'icon': category['icon'],
              'color': category['color'],
              'total': double.parse(item['total'].toString()),
              'count': item['count'] ?? 0,
            };
          }).toList(),
        };
      }

      return {
        'success': false,
        'message': 'Error al obtener gastos por categoría',
        'data': [],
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
      final response = await _api.get('/expenses/stats');

      if (response['success'] == true && response['stats'] != null) {
        final stats = response['stats'];

        return {
          'success': true,
          'monthTotal': double.parse(stats['month_total'].toString()),
          'todayTotal': double.parse(stats['today_total'].toString()),
          'monthCount': 0, // No disponible en la API actual
          'todayCount': 0, // No disponible en la API actual
        };
      }

      return {
        'success': false,
        'message': 'Error al obtener estadísticas',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error al obtener estadísticas',
      };
    }
  }

  // Mapear expense desde API
  Expense _mapExpenseFromApi(Map<String, dynamic> data) {
    final category = data['category'];
    return Expense.fromMap({
      'id': data['id'],
      'user_id': data['user_id'],
      'category_id': data['category_id'],
      'amount': double.parse(data['amount'].toString()),
      'date': data['date'],
      'description': data['description'],
      'created_at': data['created_at'],
      'updated_at': data['updated_at'] ?? data['created_at'],
      'category_name': category?['name'],
      'category_icon': category?['icon'],
      'category_color': category?['color'],
    });
  }
}
