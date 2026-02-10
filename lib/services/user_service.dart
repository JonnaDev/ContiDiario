import '../models/user.dart';
import 'api_service.dart';

class UserService {
  final ApiService _api = ApiService();

  // Obtener todos los usuarios (solo admin)
  Future<List<User>> getAllUsers() async {
    try {
      final response = await _api.get('/admin/users');

      if (response['success'] == true) {
        final usersData = response['users'] as List;
        return usersData
            .map((data) => User.fromMap({
                  'id': data['id'],
                  'username': data['username'],
                  'email': data['email'],
                  'password': '', // No se devuelve en la API
                  'role': data['role'],
                  'full_name': data['full_name'],
                  'is_active': data['is_active'] ? 1 : 0,
                  'created_at': data['created_at'],
                }))
            .toList();
      }

      return [];
    } catch (e) {
      return [];
    }
  }

  // Obtener usuario por ID (solo admin)
  Future<User?> getUserById(int id) async {
    try {
      final response = await _api.get('/admin/users/$id');

      if (response['success'] == true) {
        final userData = response['user'];
        return User.fromMap({
          'id': userData['id'],
          'username': userData['username'],
          'email': userData['email'],
          'password': '',
          'role': userData['role'],
          'full_name': userData['full_name'],
          'is_active': userData['is_active'] ? 1 : 0,
          'created_at': userData['created_at'],
        });
      }

      return null;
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
      final response = await _api.post('/admin/users', {
        'username': username,
        'email': email,
        'password': password,
        'full_name': fullName,
        'role': role,
      });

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
          'message': response['message'] ?? 'Usuario creado exitosamente',
          'user': user,
        };
      }

      return response;
    } catch (e) {
      return {
        'success': false,
        'message': 'Error al crear usuario: ${e.toString()}',
      };
    }
  }

  // Actualizar usuario (solo admin)
  Future<Map<String, dynamic>> updateUser(User user) async {
    try {
      final response = await _api.put('/admin/users/${user.id}', {
        'username': user.username,
        'email': user.email,
        'full_name': user.fullName,
        'role': user.role,
      });

      if (response['success'] == true) {
        return {
          'success': true,
          'message': response['message'] ?? 'Usuario actualizado exitosamente',
        };
      }

      return response;
    } catch (e) {
      return {
        'success': false,
        'message': 'Error al actualizar usuario: ${e.toString()}',
      };
    }
  }

  // Activar/Desactivar usuario (solo admin)
  Future<Map<String, dynamic>> toggleUserStatus(int userId) async {
    try {
      final response = await _api.post('/admin/users/$userId/toggle', {});

      if (response['success'] == true) {
        return {
          'success': true,
          'message': response['message'] ?? 'Estado actualizado exitosamente',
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

  // Eliminar usuario (solo admin)
  Future<Map<String, dynamic>> deleteUser(int userId) async {
    try {
      final response = await _api.delete('/admin/users/$userId');

      if (response['success'] == true) {
        return {
          'success': true,
          'message': response['message'] ?? 'Usuario eliminado exitosamente',
        };
      }

      return response;
    } catch (e) {
      return {
        'success': false,
        'message': 'Error al eliminar usuario: ${e.toString()}',
      };
    }
  }

  // Obtener estadísticas de usuarios (solo admin)
  Future<Map<String, dynamic>> getUserStats() async {
    try {
      final response = await _api.get('/admin/users/stats');

      if (response['success'] == true && response['stats'] != null) {
        final stats = response['stats'];
        return {
          'success': true,
          'totalUsers': stats['total_users'] ?? 0,
          'activeUsers': stats['active_users'] ?? 0,
          'adminUsers': stats['admin_users'] ?? 0,
          'inactiveUsers': stats['inactive_users'] ?? 0,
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

  // Cambiar rol del usuario (solo admin)
  Future<Map<String, dynamic>> changeUserRole(int userId, String newRole) async {
    try {
      final response = await _api.post('/admin/users/$userId/role', {
        'role': newRole,
      });

      if (response['success'] == true) {
        return {
          'success': true,
          'message': response['message'] ?? 'Rol actualizado exitosamente',
        };
      }

      return response;
    } catch (e) {
      return {
        'success': false,
        'message': 'Error al cambiar rol: ${e.toString()}',
      };
    }
  }
}
