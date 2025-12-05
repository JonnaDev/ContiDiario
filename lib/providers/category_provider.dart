import 'package:flutter/material.dart';
import '../models/category.dart';
import '../services/category_service.dart';

class CategoryProvider with ChangeNotifier {
  final CategoryService _categoryService = CategoryService();

  List<Category> _categories = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Category> get categories => _categories;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Cargar todas las categorías
  Future<void> loadCategories({bool onlyActive = true}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _categories = await _categoryService.getAllCategories(onlyActive: onlyActive);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Error al cargar categorías';
      _isLoading = false;
      notifyListeners();
    }
  }

  // Crear categoría
  Future<bool> createCategory({
    required String name,
    required String icon,
    required String color,
    required int createdBy,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _categoryService.createCategory(
        name: name,
        icon: icon,
        color: color,
        createdBy: createdBy,
      );

      if (result['success']) {
        await loadCategories();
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
      _errorMessage = 'Error al crear categoría';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Actualizar categoría
  Future<bool> updateCategory(Category category) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _categoryService.updateCategory(category);

      if (result['success']) {
        await loadCategories();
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
      _errorMessage = 'Error al actualizar categoría';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Activar/Desactivar categoría
  Future<bool> toggleCategoryStatus(int categoryId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _categoryService.toggleCategoryStatus(categoryId);

      if (result['success']) {
        await loadCategories(onlyActive: false);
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
      _errorMessage = 'Error al cambiar estado';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Eliminar categoría
  Future<bool> deleteCategory(int categoryId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _categoryService.deleteCategory(categoryId);

      if (result['success']) {
        await loadCategories();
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
      _errorMessage = 'Error al eliminar categoría';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Limpiar mensaje de error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
