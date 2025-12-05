import 'package:flutter/material.dart';
import '../models/expense.dart';
import '../services/expense_service.dart';

class ExpenseProvider with ChangeNotifier {
  final ExpenseService _expenseService = ExpenseService();

  List<Expense> _expenses = [];
  bool _isLoading = false;
  String? _errorMessage;
  double _monthTotal = 0.0;
  double _todayTotal = 0.0;

  List<Expense> get expenses => _expenses;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  double get monthTotal => _monthTotal;
  double get todayTotal => _todayTotal;

  // Cargar gastos del usuario
  Future<void> loadUserExpenses(int userId, {
    String? startDate,
    String? endDate,
    int? categoryId,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _expenses = await _expenseService.getUserExpenses(
        userId: userId,
        startDate: startDate,
        endDate: endDate,
        categoryId: categoryId,
      );
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Error al cargar gastos';
      _isLoading = false;
      notifyListeners();
    }
  }

  // Cargar estadísticas del mes
  Future<void> loadMonthlyStats(int userId) async {
    try {
      final stats = await _expenseService.getMonthlyStats(userId);
      if (stats['success']) {
        _monthTotal = stats['monthTotal'] ?? 0.0;
        _todayTotal = stats['todayTotal'] ?? 0.0;
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = 'Error al cargar estadísticas';
    }
  }

  // Agregar nuevo gasto
  Future<bool> addExpense({
    required int userId,
    required int categoryId,
    required double amount,
    String? description,
    required String date,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _expenseService.createExpense(
        userId: userId,
        categoryId: categoryId,
        amount: amount,
        description: description,
        date: date,
      );

      if (result['success']) {
        // Recargar gastos
        await loadUserExpenses(userId);
        await loadMonthlyStats(userId);
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = result['message'];
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Error al agregar gasto';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Actualizar gasto
  Future<bool> updateExpense(Expense expense, int userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _expenseService.updateExpense(expense);

      if (result['success']) {
        // Recargar gastos
        await loadUserExpenses(userId);
        await loadMonthlyStats(userId);
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = result['message'];
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Error al actualizar gasto';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Eliminar gasto
  Future<bool> deleteExpense(int expenseId, int userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _expenseService.deleteExpense(expenseId);

      if (result['success']) {
        // Recargar gastos
        await loadUserExpenses(userId);
        await loadMonthlyStats(userId);
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = result['message'];
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Error al eliminar gasto';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Obtener gastos por categoría
  Future<List<Map<String, dynamic>>> getExpensesByCategory(int userId) async {
    try {
      final result = await _expenseService.getExpensesByCategory(userId);
      if (result['success']) {
        return List<Map<String, dynamic>>.from(result['data']);
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  // Limpiar mensaje de error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
