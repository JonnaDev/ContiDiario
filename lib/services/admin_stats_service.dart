import 'api_service.dart';

class AdminStatsService {
  final ApiService _api = ApiService();

  // Obtener estadísticas globales del sistema
  Future<Map<String, dynamic>> getSystemStats() async {
    try {
      final response = await _api.get('/admin/stats');

      if (response['success'] == true && response['stats'] != null) {
        final stats = response['stats'];

        return {
          'success': true,
          'totalUsers': stats['total_users'] ?? 0,
          'activeUsers': stats['total_users'] ?? 0, // La API no diferencia activos/inactivos
          'totalExpenses': stats['total_expenses'] ?? 0,
          'totalAmount': double.parse(stats['total_amount'].toString()),
          'totalCategories': 0, // No disponible en la API actual
          'avgPerUser': double.parse(stats['avg_per_user'].toString()),
        };
      }

      return {
        'success': false,
        'message': 'Error al obtener estadísticas',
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
      final response = await _api.get('/admin/top-categories');

      if (response['success'] == true && response['categories'] != null) {
        final categories = response['categories'] as List;

        return categories.map((cat) {
          return {
            'id': cat['id'],
            'name': cat['name'],
            'icon': cat['icon'],
            'color': cat['color'],
            'usage_count': cat['expenses_count'] ?? 0,
            'total_amount': 0.0, // No disponible en la API actual
          };
        }).take(limit).toList();
      }

      return [];
    } catch (e) {
      return [];
    }
  }

  // Obtener usuarios con más gastos
  Future<List<Map<String, dynamic>>> getTopSpenders({int limit = 10}) async {
    try {
      final response = await _api.get('/admin/top-spenders');

      if (response['success'] == true && response['users'] != null) {
        final users = response['users'] as List;

        return users.map((user) {
          return {
            'id': user['id'],
            'username': user['username'],
            'full_name': user['full_name'],
            'email': user['email'],
            'expense_count': 0, // No disponible en la API actual
            'total_amount': double.parse((user['expenses_sum_amount'] ?? 0).toString()),
          };
        }).take(limit).toList();
      }

      return [];
    } catch (e) {
      return [];
    }
  }

  // Obtener tendencia de gastos por mes (últimos 6 meses)
  Future<List<Map<String, dynamic>>> getExpenseTrend({int months = 6}) async {
    try {
      final response = await _api.get('/admin/expense-trend?months=$months');

      if (response['success'] == true && response['trend'] != null) {
        final trend = response['trend'] as List;

        return trend.map((item) {
          final month = item['month'] as int;
          final year = item['year'] as int;
          final total = double.parse(item['total'].toString());

          return {
            'month': month,
            'year': year,
            'monthName': _getMonthName(month),
            'expenseCount': 0, // No disponible en la API actual
            'totalAmount': total,
          };
        }).toList();
      }

      return [];
    } catch (e) {
      return [];
    }
  }

  // Obtener distribución de gastos por categoría (global)
  Future<List<Map<String, dynamic>>> getCategoryDistribution() async {
    try {
      final response = await _api.get('/admin/category-distribution');

      if (response['success'] == true && response['distribution'] != null) {
        final distribution = response['distribution'] as List;

        return distribution.map((item) {
          final category = item['category'];
          return {
            'id': category['id'],
            'name': category['name'],
            'icon': category['icon'],
            'color': category['color'],
            'count': 0, // No disponible en la API actual
            'total': double.parse(item['total'].toString()),
          };
        }).toList();
      }

      return [];
    } catch (e) {
      return [];
    }
  }

  // Obtener promedio de gastos diarios (método de compatibilidad)
  Future<Map<String, dynamic>> getDailyAverage() async {
    // Este método requeriría un endpoint específico en el backend
    // Por ahora retornamos valores por defecto
    return {
      'success': true,
      'daysWithExpenses': 0,
      'totalExpenses': 0,
      'totalAmount': 0.0,
      'avgExpensesPerDay': 0.0,
      'avgAmountPerDay': 0.0,
    };
  }

  String _getMonthName(int month) {
    const months = [
      'Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun',
      'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic'
    ];
    return months[month - 1];
  }
}
