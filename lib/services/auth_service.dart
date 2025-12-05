import '../core/database/database_helper.dart';
import '../models/user.dart';

class AuthService {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  // Registrar nuevo usuario
  Future<Map<String, dynamic>> register({
    required String username,
    required String email,
    required String password,
    String? fullName,
    String role = 'user',
  }) async {
    try {
      final db = await _dbHelper.database;

      // Verificar si el usuario ya existe
      final existingUser = await db.query(
        'users',
        where: 'username = ? OR email = ?',
        whereArgs: [username, email],
      );

      if (existingUser.isNotEmpty) {
        return {
          'success': false,
          'message': 'El usuario o email ya existe',
        };
      }

      // Validar formato de email
      if (!_isValidEmail(email)) {
        return {
          'success': false,
          'message': 'El formato del email no es válido',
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

      // Crear usuario
      final userId = await db.insert('users', {
        'username': username,
        'email': email,
        'password': hashedPassword,
        'role': role,
        'full_name': fullName,
        'created_at': DateTime.now().toIso8601String(),
        'is_active': 1,
      });

      // Obtener usuario creado
      final user = await getUserById(userId);

      return {
        'success': true,
        'message': 'Usuario registrado exitosamente',
        'user': user,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error al registrar usuario: ${e.toString()}',
      };
    }
  }

  // Login
  Future<Map<String, dynamic>> login({
    required String usernameOrEmail,
    required String password,
  }) async {
    try {
      final db = await _dbHelper.database;

      // Buscar usuario por username o email
      final users = await db.query(
        'users',
        where: 'username = ? OR email = ?',
        whereArgs: [usernameOrEmail, usernameOrEmail],
      );

      if (users.isEmpty) {
        return {
          'success': false,
          'message': 'Usuario no encontrado',
        };
      }

      final user = User.fromMap(users.first);

      // Verificar si el usuario está activo
      if (!user.isUserActive) {
        return {
          'success': false,
          'message': 'Usuario inactivo. Contacte al administrador',
        };
      }

      // Verificar contraseña
      if (!_dbHelper.verifyPassword(password, user.password)) {
        return {
          'success': false,
          'message': 'Contraseña incorrecta',
        };
      }

      return {
        'success': true,
        'message': 'Inicio de sesión exitoso',
        'user': user,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error al iniciar sesión: ${e.toString()}',
      };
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

  // Obtener usuario por username
  Future<User?> getUserByUsername(String username) async {
    try {
      final db = await _dbHelper.database;
      final users = await db.query(
        'users',
        where: 'username = ?',
        whereArgs: [username],
      );

      if (users.isEmpty) return null;
      return User.fromMap(users.first);
    } catch (e) {
      return null;
    }
  }

  // Obtener usuario por email
  Future<User?> getUserByEmail(String email) async {
    try {
      final db = await _dbHelper.database;
      final users = await db.query(
        'users',
        where: 'email = ?',
        whereArgs: [email],
      );

      if (users.isEmpty) return null;
      return User.fromMap(users.first);
    } catch (e) {
      return null;
    }
  }

  // Actualizar usuario
  Future<bool> updateUser(User user) async {
    try {
      final db = await _dbHelper.database;
      await db.update(
        'users',
        user.toMap(),
        where: 'id = ?',
        whereArgs: [user.id],
      );
      return true;
    } catch (e) {
      return false;
    }
  }

  // Cambiar contraseña
  Future<Map<String, dynamic>> changePassword({
    required int userId,
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final user = await getUserById(userId);
      if (user == null) {
        return {
          'success': false,
          'message': 'Usuario no encontrado',
        };
      }

      // Verificar contraseña actual
      if (!_dbHelper.verifyPassword(currentPassword, user.password)) {
        return {
          'success': false,
          'message': 'La contraseña actual es incorrecta',
        };
      }

      // Validar nueva contraseña
      if (newPassword.length < 6) {
        return {
          'success': false,
          'message': 'La nueva contraseña debe tener al menos 6 caracteres',
        };
      }

      // Actualizar contraseña
      final hashedPassword = _dbHelper.hashPassword(newPassword);
      final updatedUser = user.copyWith(password: hashedPassword);
      await updateUser(updatedUser);

      return {
        'success': true,
        'message': 'Contraseña actualizada exitosamente',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error al cambiar contraseña: ${e.toString()}',
      };
    }
  }

  // Validar email
  bool _isValidEmail(String email) {
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    return emailRegex.hasMatch(email);
  }
}
