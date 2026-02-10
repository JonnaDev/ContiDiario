<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\Rule;

class UserController extends Controller
{
    /**
     * Listar todos los usuarios (solo admin)
     */
    public function index(Request $request)
    {
        // Verificar que el usuario sea admin
        if (!$request->user()->isAdmin()) {
            return response()->json([
                'success' => false,
                'message' => 'No tienes permisos para realizar esta acción',
            ], 403);
        }

        $users = User::orderBy('created_at', 'desc')->get();

        return response()->json([
            'success' => true,
            'users' => $users,
        ]);
    }

    /**
     * Obtener usuario por ID (solo admin)
     */
    public function show(Request $request, $id)
    {
        // Verificar que el usuario sea admin
        if (!$request->user()->isAdmin()) {
            return response()->json([
                'success' => false,
                'message' => 'No tienes permisos para realizar esta acción',
            ], 403);
        }

        $user = User::find($id);

        if (!$user) {
            return response()->json([
                'success' => false,
                'message' => 'Usuario no encontrado',
            ], 404);
        }

        return response()->json([
            'success' => true,
            'user' => $user,
        ]);
    }

    /**
     * Crear nuevo usuario (solo admin)
     */
    public function store(Request $request)
    {
        // Verificar que el usuario sea admin
        if (!$request->user()->isAdmin()) {
            return response()->json([
                'success' => false,
                'message' => 'No tienes permisos para realizar esta acción',
            ], 403);
        }

        $request->validate([
            'username' => 'required|string|unique:users',
            'email' => 'required|email|unique:users',
            'password' => 'required|string|min:6',
            'full_name' => 'nullable|string',
            'role' => 'required|in:admin,user',
        ]);

        $user = User::create([
            'username' => $request->username,
            'email' => $request->email,
            'password' => Hash::make($request->password),
            'role' => $request->role,
            'full_name' => $request->full_name,
            'is_active' => true,
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Usuario creado exitosamente',
            'user' => $user,
        ], 201);
    }

    /**
     * Actualizar usuario (solo admin)
     */
    public function update(Request $request, $id)
    {
        // Verificar que el usuario sea admin
        if (!$request->user()->isAdmin()) {
            return response()->json([
                'success' => false,
                'message' => 'No tienes permisos para realizar esta acción',
            ], 403);
        }

        $user = User::find($id);

        if (!$user) {
            return response()->json([
                'success' => false,
                'message' => 'Usuario no encontrado',
            ], 404);
        }

        // No permitir modificar al admin principal
        if ($user->username === 'admin' && $user->id !== $request->user()->id) {
            return response()->json([
                'success' => false,
                'message' => 'No se puede modificar al administrador principal',
            ], 403);
        }

        $request->validate([
            'username' => ['required', 'string', Rule::unique('users')->ignore($user->id)],
            'email' => ['required', 'email', Rule::unique('users')->ignore($user->id)],
            'full_name' => 'nullable|string',
            'role' => 'required|in:admin,user',
        ]);

        $user->update([
            'username' => $request->username,
            'email' => $request->email,
            'full_name' => $request->full_name,
            'role' => $request->role,
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Usuario actualizado exitosamente',
            'user' => $user,
        ]);
    }

    /**
     * Eliminar usuario (solo admin)
     */
    public function destroy(Request $request, $id)
    {
        // Verificar que el usuario sea admin
        if (!$request->user()->isAdmin()) {
            return response()->json([
                'success' => false,
                'message' => 'No tienes permisos para realizar esta acción',
            ], 403);
        }

        $user = User::find($id);

        if (!$user) {
            return response()->json([
                'success' => false,
                'message' => 'Usuario no encontrado',
            ], 404);
        }

        // No permitir eliminar al admin principal
        if ($user->username === 'admin') {
            return response()->json([
                'success' => false,
                'message' => 'No se puede eliminar al administrador principal',
            ], 403);
        }

        // Verificar si tiene gastos asociados
        $expensesCount = $user->expenses()->count();
        if ($expensesCount > 0) {
            return response()->json([
                'success' => false,
                'message' => 'No se puede eliminar el usuario porque tiene gastos registrados',
            ], 400);
        }

        $user->delete();

        return response()->json([
            'success' => true,
            'message' => 'Usuario eliminado exitosamente',
        ]);
    }

    /**
     * Activar/Desactivar usuario (solo admin)
     */
    public function toggleStatus(Request $request, $id)
    {
        // Verificar que el usuario sea admin
        if (!$request->user()->isAdmin()) {
            return response()->json([
                'success' => false,
                'message' => 'No tienes permisos para realizar esta acción',
            ], 403);
        }

        $user = User::find($id);

        if (!$user) {
            return response()->json([
                'success' => false,
                'message' => 'Usuario no encontrado',
            ], 404);
        }

        // No permitir desactivar al admin principal
        if ($user->username === 'admin') {
            return response()->json([
                'success' => false,
                'message' => 'No se puede desactivar al administrador principal',
            ], 403);
        }

        $user->is_active = !$user->is_active;
        $user->save();

        return response()->json([
            'success' => true,
            'message' => $user->is_active ? 'Usuario activado' : 'Usuario desactivado',
            'user' => $user,
        ]);
    }

    /**
     * Cambiar rol de usuario (solo admin)
     */
    public function changeRole(Request $request, $id)
    {
        // Verificar que el usuario sea admin
        if (!$request->user()->isAdmin()) {
            return response()->json([
                'success' => false,
                'message' => 'No tienes permisos para realizar esta acción',
            ], 403);
        }

        $user = User::find($id);

        if (!$user) {
            return response()->json([
                'success' => false,
                'message' => 'Usuario no encontrado',
            ], 404);
        }

        // No permitir cambiar rol del admin principal
        if ($user->username === 'admin') {
            return response()->json([
                'success' => false,
                'message' => 'No se puede cambiar el rol del administrador principal',
            ], 403);
        }

        $request->validate([
            'role' => 'required|in:admin,user',
        ]);

        $user->role = $request->role;
        $user->save();

        return response()->json([
            'success' => true,
            'message' => 'Rol actualizado exitosamente',
            'user' => $user,
        ]);
    }

    /**
     * Obtener estadísticas de usuarios (solo admin)
     */
    public function stats(Request $request)
    {
        // Verificar que el usuario sea admin
        if (!$request->user()->isAdmin()) {
            return response()->json([
                'success' => false,
                'message' => 'No tienes permisos para realizar esta acción',
            ], 403);
        }

        $totalUsers = User::count();
        $activeUsers = User::where('is_active', true)->count();
        $adminUsers = User::where('role', 'admin')->count();

        return response()->json([
            'success' => true,
            'stats' => [
                'total_users' => $totalUsers,
                'active_users' => $activeUsers,
                'admin_users' => $adminUsers,
                'inactive_users' => $totalUsers - $activeUsers,
            ],
        ]);
    }
}
