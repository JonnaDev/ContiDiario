import '../models/user.dart';
import 'api_service.dart';

class AuthService {
  final ApiService _api = ApiService();

  // Registrar nuevo usuario
  Future<Map<String, dynamic>> register({
    required String username,
    required String email,
    required String password,
    String? fullName,
    String role = 'user',
  }) async {
    try {
      final response = await _api.post('/register', {
        'username': username,
        'email': email,
        'password': password,
        'full_name': fullName,
        'role': role,
      });

      if (response['success'] == true) {
        // Guardar token
        final token = response['token'];
        if (token != null) {
          await _api.saveToken(token);
        }

        // Convertir user data a modelo User
        final userData = response['user'];
        final user = User.fromMap({
          'id': userData['id'],
          'username': userData['username'],
          'email': userData['email'],
          'password': '', // No se devuelve en la API
          'role': userData['role'],
          'full_name': userData['full_name'],
          'is_active': userData['is_active'] ? 1 : 0,
          'created_at': userData['created_at'],
        });

        return {
          'success': true,
          'message': response['message'] ?? 'Usuario registrado exitosamente',
          'user': user,
        };
      }

      return response;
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
      final response = await _api.post('/login', {
        'username': usernameOrEmail,
        'password': password,
      });

      if (response['success'] == true) {
        // Guardar token
        final token = response['token'];
        if (token != null) {
          await _api.saveToken(token);
        }

        // Convertir user data a modelo User
        final userData = response['user'];
        final user = User.fromMap({
          'id': userData['id'],
          'username': userData['username'],
          'email': userData['email'],
          'password': '', // No se devuelve en la API
          'role': userData['role'],
          'full_name': userData['full_name'],
          'is_active': userData['is_active'] ? 1 : 0,
          'created_at': userData['created_at'],
        });

        return {
          'success': true,
          'message': response['message'] ?? 'Inicio de sesión exitoso',
          'user': user,
        };
      }

      return response;
    } catch (e) {
      return {
        'success': false,
        'message': 'Error al iniciar sesión: ${e.toString()}',
      };
    }
  }

  // Logout
  Future<Map<String, dynamic>> logout() async {
    try {
      await _api.post('/logout', {});

      // Eliminar token local independientemente de la respuesta
      await _api.deleteToken();

      return {
        'success': true,
        'message': 'Sesión cerrada exitosamente',
      };
    } catch (e) {
      // Aún así eliminar el token local
      await _api.deleteToken();

      return {
        'success': true,
        'message': 'Sesión cerrada exitosamente',
      };
    }
  }

  // Obtener usuario actual autenticado
  Future<Map<String, dynamic>> me() async {
    try {
      final response = await _api.get('/me');

      if (response['success'] == true) {
        final userData = response['user'];
        final user = User.fromMap({
          'id': userData['id'],
          'username': userData['username'],
          'email': userData['email'],
          'password': '',
          'role': userData['role'],
          'full_name': userData['full_name'],
          'is_active': userData['is_active'] ? 1 : 0,
          'created_at': userData['created_at'],
        });

        return {
          'success': true,
          'user': user,
        };
      }

      return response;
    } catch (e) {
      return {
        'success': false,
        'message': 'Error al obtener usuario: ${e.toString()}',
      };
    }
  }

  // Cambiar contraseña
  Future<Map<String, dynamic>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final response = await _api.post('/change-password', {
        'current_password': currentPassword,
        'new_password': newPassword,
      });

      return response;
    } catch (e) {
      return {
        'success': false,
        'message': 'Error al cambiar contraseña: ${e.toString()}',
      };
    }
  }

  // Verificar si hay sesión activa
  Future<bool> isAuthenticated() async {
    return await _api.hasToken();
  }

  // Obtener usuario por ID (método de compatibilidad)
  Future<User?> getUserById(int id) async {
    // Este método ya no es necesario con la API, pero se mantiene por compatibilidad
    final result = await me();
    if (result['success'] == true) {
      final user = result['user'] as User;
      if (user.id == id) {
        return user;
      }
    }
    return null;
  }

  // Obtener usuario por username (método de compatibilidad)
  Future<User?> getUserByUsername(String username) async {
    // Este método ya no es necesario con la API, pero se mantiene por compatibilidad
    final result = await me();
    if (result['success'] == true) {
      final user = result['user'] as User;
      if (user.username == username) {
        return user;
      }
    }
    return null;
  }

  // Obtener usuario por email (método de compatibilidad)
  Future<User?> getUserByEmail(String email) async {
    // Este método ya no es necesario con la API, pero se mantiene por compatibilidad
    final result = await me();
    if (result['success'] == true) {
      final user = result['user'] as User;
      if (user.email == email) {
        return user;
      }
    }
    return null;
  }

  // Actualizar usuario (método de compatibilidad - no implementado en API actual)
  Future<bool> updateUser(User user) async {
    // Este método requeriría un endpoint adicional en el backend
    // Por ahora retornamos false
    return false;
  }
}
