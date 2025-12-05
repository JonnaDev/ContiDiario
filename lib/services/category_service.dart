import '../core/database/database_helper.dart';
import '../models/category.dart';

class CategoryService {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  // Obtener todas las categorías activas
  Future<List<Category>> getAllCategories({bool onlyActive = true}) async {
    try {
      final db = await _dbHelper.database;
      final List<Map<String, dynamic>> maps = await db.query(
        'categories',
        where: onlyActive ? 'is_active = ?' : null,
        whereArgs: onlyActive ? [1] : null,
        orderBy: 'name ASC',
      );

      return List.generate(maps.length, (i) => Category.fromMap(maps[i]));
    } catch (e) {
      return [];
    }
  }

  // Obtener categoría por ID
  Future<Category?> getCategoryById(int id) async {
    try {
      final db = await _dbHelper.database;
      final maps = await db.query(
        'categories',
        where: 'id = ?',
        whereArgs: [id],
      );

      if (maps.isEmpty) return null;
      return Category.fromMap(maps.first);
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
      final db = await _dbHelper.database;

      // Verificar si ya existe una categoría con ese nombre
      final existing = await db.query(
        'categories',
        where: 'name = ?',
        whereArgs: [name],
      );

      if (existing.isNotEmpty) {
        return {
          'success': false,
          'message': 'Ya existe una categoría con ese nombre',
        };
      }

      // Insertar categoría
      final categoryId = await db.insert('categories', {
        'name': name,
        'icon': icon,
        'color': color,
        'created_by': createdBy,
        'created_at': DateTime.now().toIso8601String(),
        'is_active': 1,
      });

      final category = await getCategoryById(categoryId);

      return {
        'success': true,
        'message': 'Categoría creada exitosamente',
        'category': category,
      };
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
      final db = await _dbHelper.database;

      // Verificar si existe otra categoría con el mismo nombre
      final existing = await db.query(
        'categories',
        where: 'name = ? AND id != ?',
        whereArgs: [category.name, category.id],
      );

      if (existing.isNotEmpty) {
        return {
          'success': false,
          'message': 'Ya existe otra categoría con ese nombre',
        };
      }

      await db.update(
        'categories',
        category.toMap(),
        where: 'id = ?',
        whereArgs: [category.id],
      );

      return {
        'success': true,
        'message': 'Categoría actualizada exitosamente',
      };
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
      final db = await _dbHelper.database;
      final category = await getCategoryById(categoryId);

      if (category == null) {
        return {
          'success': false,
          'message': 'Categoría no encontrada',
        };
      }

      final newStatus = category.isActive == 1 ? 0 : 1;
      await db.update(
        'categories',
        {'is_active': newStatus},
        where: 'id = ?',
        whereArgs: [categoryId],
      );

      return {
        'success': true,
        'message': newStatus == 1
            ? 'Categoría activada'
            : 'Categoría desactivada',
      };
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
      final db = await _dbHelper.database;

      // Verificar si tiene gastos asociados
      final expenses = await db.query(
        'expenses',
        where: 'category_id = ?',
        whereArgs: [categoryId],
        limit: 1,
      );

      if (expenses.isNotEmpty) {
        return {
          'success': false,
          'message':
              'No se puede eliminar la categoría porque tiene gastos asociados',
        };
      }

      await db.delete(
        'categories',
        where: 'id = ?',
        whereArgs: [categoryId],
      );

      return {
        'success': true,
        'message': 'Categoría eliminada exitosamente',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error al eliminar categoría: ${e.toString()}',
      };
    }
  }

  // Obtener categorías más usadas
  Future<List<Map<String, dynamic>>> getMostUsedCategories({
    int? userId,
    int limit = 5,
  }) async {
    try {
      final db = await _dbHelper.database;

      final String query = '''
        SELECT
          c.id,
          c.name,
          c.icon,
          c.color,
          COUNT(e.id) as usage_count,
          SUM(e.amount) as total_amount
        FROM categories c
        LEFT JOIN expenses e ON c.id = e.category_id
        ${userId != null ? 'WHERE e.user_id = ?' : ''}
        GROUP BY c.id
        ORDER BY usage_count DESC
        LIMIT ?
      ''';

      final results = await db.rawQuery(
        query,
        userId != null ? [userId, limit] : [limit],
      );

      return results;
    } catch (e) {
      return [];
    }
  }
}
