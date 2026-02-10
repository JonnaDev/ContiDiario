import '../models/category.dart';
import 'api_service.dart';

class CategoryService {
  final ApiService _api = ApiService();

  // Obtener todas las categorías activas
  Future<List<Category>> getAllCategories({bool onlyActive = true}) async {
    try {
      final response = await _api.get('/categories');

      if (response['success'] == true) {
        final categoriesData = response['categories'] as List;
        return categoriesData
            .map((data) => Category.fromMap({
                  'id': data['id'],
                  'name': data['name'],
                  'icon': data['icon'],
                  'color': data['color'],
                  'created_by': data['created_by'],
                  'created_at': data['created_at'],
                  'is_active': data['is_active'] ? 1 : 0,
                }))
            .where((cat) => !onlyActive || cat.isActive == 1)
            .toList();
      }

      return [];
    } catch (e) {
      return [];
    }
  }

  // Obtener categoría por ID
  Future<Category?> getCategoryById(int id) async {
    try {
      final categories = await getAllCategories(onlyActive: false);
      return categories.firstWhere(
        (cat) => cat.id == id,
        orElse: () => throw Exception('Category not found'),
      );
    } catch (e) {
      return null;
    }
  }

  // Crear nueva categoría (solo admin)
  Future<Map<String, dynamic>> createCategory({
    required String name,
    required String icon,
    required String color,
    required int createdBy,
  }) async {
    try {
      final response = await _api.post('/categories', {
        'name': name,
        'icon': icon,
        'color': color,
      });

      if (response['success'] == true) {
        final categoryData = response['category'];
        final category = Category.fromMap({
          'id': categoryData['id'],
          'name': categoryData['name'],
          'icon': categoryData['icon'],
          'color': categoryData['color'],
          'created_by': categoryData['created_by'],
          'created_at': categoryData['created_at'],
          'is_active': categoryData['is_active'] ? 1 : 0,
        });

        return {
          'success': true,
          'message': response['message'] ?? 'Categoría creada exitosamente',
          'category': category,
        };
      }

      return response;
    } catch (e) {
      return {
        'success': false,
        'message': 'Error al crear categoría: ${e.toString()}',
      };
    }
  }

  // Actualizar categoría
  Future<Map<String, dynamic>> updateCategory(Category category) async {
    try {
      final response = await _api.put('/categories/${category.id}', {
        'name': category.name,
        'icon': category.icon,
        'color': category.color,
        'is_active': category.isActive == 1,
      });

      if (response['success'] == true) {
        return {
          'success': true,
          'message': response['message'] ?? 'Categoría actualizada exitosamente',
        };
      }

      return response;
    } catch (e) {
      return {
        'success': false,
        'message': 'Error al actualizar categoría: ${e.toString()}',
      };
    }
  }

  // Activar/Desactivar categoría
  Future<Map<String, dynamic>> toggleCategoryStatus(int categoryId) async {
    try {
      final response = await _api.post('/categories/$categoryId/toggle', {});

      if (response['success'] == true) {
        final categoryData = response['category'];
        final isActive = categoryData['is_active'] as bool;

        return {
          'success': true,
          'message': isActive ? 'Categoría activada' : 'Categoría desactivada',
        };
      }

      return response;
    } catch (e) {
      return {
        'success': false,
        'message': 'Error al cambiar estado: ${e.toString()}',
      };
    }
  }

  // Eliminar categoría (solo si no tiene gastos asociados)
  Future<Map<String, dynamic>> deleteCategory(int categoryId) async {
    try {
      final response = await _api.delete('/categories/$categoryId');

      if (response['success'] == true) {
        return {
          'success': true,
          'message': response['message'] ?? 'Categoría eliminada exitosamente',
        };
      }

      return response;
    } catch (e) {
      return {
        'success': false,
        'message': 'Error al eliminar categoría: ${e.toString()}',
      };
    }
  }

  // Obtener categorías más usadas (método de compatibilidad)
  Future<List<Map<String, dynamic>>> getMostUsedCategories({
    int? userId,
    int limit = 5,
  }) async {
    // Este método requiere un endpoint específico en el backend
    // Por ahora retornamos lista vacía
    // Se puede implementar usando el endpoint /admin/top-categories
    return [];
  }
}
