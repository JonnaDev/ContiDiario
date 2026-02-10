<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\CategoryController;
use App\Http\Controllers\Api\ExpenseController;
use App\Http\Controllers\Api\AdminStatsController;
use App\Http\Controllers\Api\UserController;

// Public routes
Route::post('/register', [AuthController::class, 'register']);
Route::post('/login', [AuthController::class, 'login']);

// Protected routes
Route::middleware('auth:sanctum')->group(function () {
    // Auth
    Route::post('/logout', [AuthController::class, 'logout']);
    Route::get('/me', [AuthController::class, 'me']);
    Route::post('/change-password', [AuthController::class, 'changePassword']);

    // Categories
    Route::get('/categories', [CategoryController::class, 'index']);
    Route::post('/categories', [CategoryController::class, 'store']);
    Route::put('/categories/{id}', [CategoryController::class, 'update']);
    Route::delete('/categories/{id}', [CategoryController::class, 'destroy']);
    Route::post('/categories/{id}/toggle', [CategoryController::class, 'toggleStatus']);

    // Expenses
    Route::get('/expenses', [ExpenseController::class, 'index']);
    Route::post('/expenses', [ExpenseController::class, 'store']);
    Route::put('/expenses/{id}', [ExpenseController::class, 'update']);
    Route::delete('/expenses/{id}', [ExpenseController::class, 'destroy']);
    Route::get('/expenses/stats', [ExpenseController::class, 'stats']);

    // Admin Stats
    Route::get('/admin/stats', [AdminStatsController::class, 'systemStats']);
    Route::get('/admin/top-categories', [AdminStatsController::class, 'topCategories']);
    Route::get('/admin/top-spenders', [AdminStatsController::class, 'topSpenders']);
    Route::get('/admin/expense-trend', [AdminStatsController::class, 'expenseTrend']);
    Route::get('/admin/category-distribution', [AdminStatsController::class, 'categoryDistribution']);

    // Admin - User Management
    Route::get('/admin/users', [UserController::class, 'index']);
    Route::get('/admin/users/stats', [UserController::class, 'stats']);
    Route::get('/admin/users/{id}', [UserController::class, 'show']);
    Route::post('/admin/users', [UserController::class, 'store']);
    Route::put('/admin/users/{id}', [UserController::class, 'update']);
    Route::delete('/admin/users/{id}', [UserController::class, 'destroy']);
    Route::post('/admin/users/{id}/toggle', [UserController::class, 'toggleStatus']);
    Route::post('/admin/users/{id}/role', [UserController::class, 'changeRole']);
});
