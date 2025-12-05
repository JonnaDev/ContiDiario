import '../core/database/database_helper.dart';
import '../models/user.dart';

class UserService {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  // Obtener todos los usuarios
  Future<List<User>> getAllUsers() async {
    try {
      final db = await _dbHelper.database;
      final users = await db.query('users', orderBy: 'created_at DESC');
      return users.map((map) => User.fromMap(map)).toList();
    } catch (e) {
      return [];
    }
  }

  // Obtener usuario por ID
  Future<User?> getUserById(int id) async {
    try {
      final db = await _dbHelper.database;
      final users = await db.query(
        'users',
        where: 'id = ?',
        whereArgs: [id],
      );

      if (users.isEmpty) return null;
      return User.fromMap(users.first);
    } catch (e) {
      return null;
    }
  }

  // Crear usuario (solo admin)
  Future<Map<String, dynamic>> createUser({
    required String username,
    required String email,
    required String password,
    String? fullName,
    String role = 'user',
  }) async {
    try {
      final db = await _dbHelper.database;

      // Verificar si ya existe
      final existing = await db.query(
        'users',
        where: 'username = ? OR email = ?',
        whereArgs: [username, email],
      );

      if (existing.isNotEmpty) {
        return {
          'success': false,
          'message': 'El usuario o email ya existe',
        };
      }

      // Validar email
      final emailRegex = RegExp(
        r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
      );
      if (!emailRegex.hasMatch(email)) {
        return {
          'success': false,
          'message': 'Formato de email inválido',
        };
      }

      // Validar contraseña
      if (password.length < 6) {
        return {
          'success': false,
          'message': 'La contraseña debe tener al menos 6 caracteres',
        };
      }

      // Hashear contraseña
      final hashedPassword = _dbHelper.hashPassword(password);

      // Insertar usuario
      final userId = await db.insert('users', {
        'username': username,
        'email': email,
        'password': hashedPassword,
        'role': role,
        'full_name': fullName,
        'created_at': DateTime.now().toIso8601String(),
        'is_active': 1,
      });

      final user = await getUserById(userId);

      return {
        'success': true,
        'message': 'Usuario creado exitosamente',
        'user': user,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error al crear usuario: ${e.toString()}',
      };
    }
  }

  // Actualizar usuario
  Future<Map<String, dynamic>> updateUser(User user) async {
    try {
      final db = await _dbHelper.database;

      // Verificar si existe otro usuario con el mismo username o email
      final existing = await db.query(
        'users',
        where: '(username = ? OR email = ?) AND id != ?',
        whereArgs: [user.username, user.email, user.id],
      );

      if (existing.isNotEmpty) {
        return {
          'success': false,
          'message': 'El usuario o email ya existe',
        };
      }

      await db.update(
        'users',
        user.toMap(),
        where: 'id = ?',
        whereArgs: [user.id],
      );

      return {
        'success': true,
        'message': 'Usuario actualizado exitosamente',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error al actualizar usuario: ${e.toString()}',
      };
    }
  }

  // Activar/Desactivar usuario
  Future<Map<String, dynamic>> toggleUserStatus(int userId) async {
    try {
      final db = await _dbHelper.database;
      final user = await getUserById(userId);

      if (user == null) {
        return {
          'success': false,
          'message': 'Usuario no encontrado',
        };
      }

      // No permitir desactivar al admin principal
      if (user.username == 'admin') {
        return {
          'success': false,
          'message': 'No se puede desactivar al administrador principal',
        };
      }

      final newStatus = user.isActive == 1 ? 0 : 1;
      await db.update(
        'users',
        {'is_active': newStatus},
        where: 'id = ?',
        whereArgs: [userId],
      );

      return {
        'success': true,
        'message': newStatus == 1 ? 'Usuario activado' : 'Usuario desactivado',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error al cambiar estado: ${e.toString()}',
      };
    }
  }

  // Eliminar usuario
  Future<Map<String, dynamic>> deleteUser(int userId) async {
    try {
      final db = await _dbHelper.database;
      final user = await getUserById(userId);

      if (user == null) {
        return {
          'success': false,
          'message': 'Usuario no encontrado',
        };
      }

      // No permitir eliminar al admin principal
      if (user.username == 'admin') {
        return {
          'success': false,
          'message': 'No se puede eliminar al administrador principal',
        };
      }

      // Verificar si tiene gastos asociados
      final expenses = await db.query(
        'expenses',
        where: 'user_id = ?',
        whereArgs: [userId],
        limit: 1,
      );

      if (expenses.isNotEmpty) {
        return {
          'success': false,
          'message':
              'No se puede eliminar el usuario porque tiene gastos registrados',
        };
      }

      await db.delete(
        'users',
        where: 'id = ?',
        whereArgs: [userId],
      );

      return {
        'success': true,
        'message': 'Usuario eliminado exitosamente',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error al eliminar usuario: ${e.toString()}',
      };
    }
  }

  // Obtener estadísticas de usuarios
  Future<Map<String, dynamic>> getUserStats() async {
    try {
      final db = await _dbHelper.database;

      final totalUsers = await db.rawQuery('SELECT COUNT(*) as count FROM users');
      final activeUsers = await db.rawQuery(
        'SELECT COUNT(*) as count FROM users WHERE is_active = 1',
      );
      final adminUsers = await db.rawQuery(
        "SELECT COUNT(*) as count FROM users WHERE role = 'admin'",
      );

      return {
        'success': true,
        'totalUsers': totalUsers.first['count'] ?? 0,
        'activeUsers': activeUsers.first['count'] ?? 0,
        'adminUsers': adminUsers.first['count'] ?? 0,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error al obtener estadísticas',
      };
    }
  }

  // Cambiar rol del usuario
  Future<Map<String, dynamic>> changeUserRole(int userId, String newRole) async {
    try {
      final db = await _dbHelper.database;
      final user = await getUserById(userId);

      if (user == null) {
        return {
          'success': false,
          'message': 'Usuario no encontrado',
        };
      }

      // No permitir cambiar rol del admin principal
      if (user.username == 'admin') {
        return {
          'success': false,
          'message': 'No se puede cambiar el rol del administrador principal',
        };
      }

      if (newRole != 'admin' && newRole != 'user') {
        return {
          'success': false,
          'message': 'Rol inválido',
        };
      }

      await db.update(
        'users',
        {'role': newRole},
        where: 'id = ?',
        whereArgs: [userId],
      );

      return {
        'success': true,
        'message': 'Rol actualizado exitosamente',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error al cambiar rol: ${e.toString()}',
      };
    }
  }
}
