import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../providers/category_provider.dart';
import '../../models/category.dart';
import '../../widgets/common/icon_picker_dialog.dart';
import '../../widgets/common/color_picker_dialog.dart';

class ManageCategoriesScreen extends StatefulWidget {
  const ManageCategoriesScreen({super.key});

  @override
  State<ManageCategoriesScreen> createState() => _ManageCategoriesScreenState();
}

class _ManageCategoriesScreenState extends State<ManageCategoriesScreen> {
  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  void _loadCategories() {
    Provider.of<CategoryProvider>(context, listen: false)
        .loadCategories(onlyActive: false);
  }

  void _showAddCategoryDialog() {
    showDialog(
      context: context,
      builder: (context) => const _AddCategoryDialog(),
    );
  }

  Future<void> _toggleCategory(Category category) async {
    final categoryProvider =
        Provider.of<CategoryProvider>(context, listen: false);
    final success = await categoryProvider.toggleCategoryStatus(category.id!);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success
              ? '${category.name} ${category.isActive == 1 ? "desactivada" : "activada"}'
              : 'Error al cambiar estado'),
          backgroundColor: success ? AppColors.success : AppColors.error,
        ),
      );
    }
  }

  Future<void> _deleteCategory(Category category) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Categoría'),
        content: Text(
          '¿Estás seguro de eliminar "${category.name}"?\nEsta acción no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      final categoryProvider =
          Provider.of<CategoryProvider>(context, listen: false);
      final success = await categoryProvider.deleteCategory(category.id!);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(success
                ? 'Categoría eliminada'
                : categoryProvider.errorMessage ?? 'Error al eliminar'),
            backgroundColor: success ? AppColors.success : AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoryProvider = Provider.of<CategoryProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestionar Categorías'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadCategories,
          ),
        ],
      ),
      body: categoryProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : categoryProvider.categories.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.category_outlined,
                          size: 80, color: AppColors.grey),
                      const SizedBox(height: 16),
                      Text(
                        'No hay categorías',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(color: AppColors.grey),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: categoryProvider.categories.length,
                  itemBuilder: (context, index) {
                    final category = categoryProvider.categories[index];
                    return _buildCategoryCard(category);
                  },
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddCategoryDialog,
        icon: const Icon(Icons.add),
        label: const Text('Nueva Categoría'),
      ),
    );
  }

  Widget _buildCategoryCard(Category category) {
    final color =
        Color(int.parse(category.color.replaceFirst('#', '0xFF')));
    final isActive = category.isActive == 1;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isActive ? AppColors.greyLight : AppColors.error.withValues(alpha: 0.3),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                _getCategoryIcon(category.icon),
                color: color,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        category.name,
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                      ),
                      const SizedBox(width: 8),
                      if (!isActive)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.error.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'Inactiva',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                  color: AppColors.error,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    category.color,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.grey,
                        ),
                  ),
                ],
              ),
            ),
            PopupMenuButton(
              icon: const Icon(Icons.more_vert),
              itemBuilder: (context) => [
                PopupMenuItem(
                  child: Row(
                    children: [
                      Icon(
                        isActive ? Icons.visibility_off : Icons.visibility,
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Text(isActive ? 'Desactivar' : 'Activar'),
                    ],
                  ),
                  onTap: () => Future.delayed(
                    Duration.zero,
                    () => _toggleCategory(category),
                  ),
                ),
                PopupMenuItem(
                  child: const Row(
                    children: [
                      Icon(Icons.delete_outline, size: 20, color: AppColors.error),
                      SizedBox(width: 12),
                      Text('Eliminar', style: TextStyle(color: AppColors.error)),
                    ],
                  ),
                  onTap: () => Future.delayed(
                    Duration.zero,
                    () => _deleteCategory(category),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  IconData _getCategoryIcon(String iconName) {
    switch (iconName) {
      case 'home':
        return Icons.home;
      case 'diamond':
        return Icons.diamond;
      case 'restaurant':
        return Icons.restaurant;
      case 'local_hospital':
        return Icons.local_hospital;
      case 'receipt':
        return Icons.receipt;
      case 'credit_card':
        return Icons.credit_card;
      default:
        return Icons.category;
    }
  }
}

class _AddCategoryDialog extends StatefulWidget {
  const _AddCategoryDialog();

  @override
  State<_AddCategoryDialog> createState() => _AddCategoryDialogState();
}

class _AddCategoryDialogState extends State<_AddCategoryDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  String _selectedIcon = 'category';
  String _selectedColor = '#2196F3';

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final categoryProvider = Provider.of<CategoryProvider>(context, listen: false);

    final success = await categoryProvider.createCategory(
      name: _nameController.text.trim(),
      icon: _selectedIcon,
      color: _selectedColor,
      createdBy: authProvider.currentUser!.id!,
    );

    if (!mounted) return;

    if (success) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Categoría creada exitosamente'),
          backgroundColor: AppColors.success,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(categoryProvider.errorMessage ?? 'Error al crear categoría'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  IconData _getIconData(String iconName) {
    switch (iconName) {
      case 'category':
        return Icons.category;
      case 'shopping_cart':
        return Icons.shopping_cart;
      case 'shopping_bag':
        return Icons.shopping_bag;
      case 'restaurant':
        return Icons.restaurant;
      case 'local_cafe':
        return Icons.local_cafe;
      case 'fastfood':
        return Icons.fastfood;
      case 'local_pizza':
        return Icons.local_pizza;
      case 'local_bar':
        return Icons.local_bar;
      case 'home':
        return Icons.home;
      case 'apartment':
        return Icons.apartment;
      case 'house':
        return Icons.house;
      case 'directions_car':
        return Icons.directions_car;
      case 'directions_bus':
        return Icons.directions_bus;
      case 'directions_subway':
        return Icons.directions_subway;
      case 'local_taxi':
        return Icons.local_taxi;
      case 'local_hospital':
        return Icons.local_hospital;
      case 'medical_services':
        return Icons.medical_services;
      case 'local_pharmacy':
        return Icons.local_pharmacy;
      case 'credit_card':
        return Icons.credit_card;
      case 'account_balance':
        return Icons.account_balance;
      case 'savings':
        return Icons.savings;
      case 'receipt':
        return Icons.receipt;
      case 'receipt_long':
        return Icons.receipt_long;
      case 'diamond':
        return Icons.diamond;
      case 'smartphone':
        return Icons.smartphone;
      case 'devices':
        return Icons.devices;
      case 'laptop':
        return Icons.laptop;
      case 'checkroom':
        return Icons.checkroom;
      case 'phone_android':
        return Icons.phone_android;
      case 'wifi':
        return Icons.wifi;
      case 'school':
        return Icons.school;
      case 'menu_book':
        return Icons.menu_book;
      case 'fitness_center':
        return Icons.fitness_center;
      case 'sports_soccer':
        return Icons.sports_soccer;
      case 'theaters':
        return Icons.theaters;
      case 'movie':
        return Icons.movie;
      case 'music_note':
        return Icons.music_note;
      case 'beach_access':
        return Icons.beach_access;
      case 'flight':
        return Icons.flight;
      case 'hotel':
        return Icons.hotel;
      case 'card_giftcard':
        return Icons.card_giftcard;
      case 'cake':
        return Icons.cake;
      case 'pets':
        return Icons.pets;
      case 'child_care':
        return Icons.child_care;
      case 'toys':
        return Icons.toys;
      case 'computer':
        return Icons.computer;
      case 'headphones':
        return Icons.headphones;
      case 'camera_alt':
        return Icons.camera_alt;
      case 'build':
        return Icons.build;
      case 'handyman':
        return Icons.handyman;
      case 'cleaning_services':
        return Icons.cleaning_services;
      case 'local_laundry_service':
        return Icons.local_laundry_service;
      case 'local_gas_station':
        return Icons.local_gas_station;
      case 'local_parking':
        return Icons.local_parking;
      case 'sports_esports':
        return Icons.sports_esports;
      case 'videogame_asset':
        return Icons.videogame_asset;
      case 'palette':
        return Icons.palette;
      case 'brush':
        return Icons.brush;
      case 'spa':
        return Icons.spa;
      case 'content_cut':
        return Icons.content_cut;
      case 'local_florist':
        return Icons.local_florist;
      case 'yard':
        return Icons.yard;
      case 'volunteer_activism':
        return Icons.volunteer_activism;
      case 'church':
        return Icons.church;
      case 'gavel':
        return Icons.gavel;
      case 'work':
        return Icons.work;
      case 'business':
        return Icons.business;
      case 'store':
        return Icons.store;
      case 'shopping_basket':
        return Icons.shopping_basket;
      case 'local_grocery_store':
        return Icons.local_grocery_store;
      case 'lunch_dining':
        return Icons.lunch_dining;
      case 'dinner_dining':
        return Icons.dinner_dining;
      case 'ramen_dining':
        return Icons.ramen_dining;
      case 'icecream':
        return Icons.icecream;
      case 'eco':
        return Icons.eco;
      case 'water_drop':
        return Icons.water_drop;
      case 'light_mode':
        return Icons.light_mode;
      case 'electrical_services':
        return Icons.electrical_services;
      case 'payments':
        return Icons.payments;
      case 'attach_money':
        return Icons.attach_money;
      case 'monetization_on':
        return Icons.monetization_on;
      case 'pie_chart':
        return Icons.pie_chart;
      case 'trending_up':
        return Icons.trending_up;
      case 'description':
        return Icons.description;
      case 'note':
        return Icons.note;
      case 'event':
        return Icons.event;
      case 'calendar_today':
        return Icons.calendar_today;
      default:
        return Icons.category;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Nueva Categoría'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Nombre',
                  hintText: 'Ej: Transporte',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Ingresa un nombre';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Selector de Icono
              Text('Icono', style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 8),
              InkWell(
                onTap: () async {
                  final selectedIcon = await showDialog<String>(
                    context: context,
                    builder: (context) => IconPickerDialog(currentIcon: _selectedIcon),
                  );
                  if (selectedIcon != null) {
                    setState(() => _selectedIcon = selectedIcon);
                  }
                },
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.greyLight.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.greyLight),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          _getIconData(_selectedIcon),
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Toca para elegir icono',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                      Icon(Icons.chevron_right, color: AppColors.grey),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Selector de Color
              Text('Color', style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 8),
              InkWell(
                onTap: () async {
                  final selectedColor = await showDialog<String>(
                    context: context,
                    builder: (context) => ColorPickerDialog(currentColor: _selectedColor),
                  );
                  if (selectedColor != null) {
                    setState(() => _selectedColor = selectedColor);
                  }
                },
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.greyLight.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.greyLight),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: Color(int.parse(_selectedColor.replaceFirst('#', '0xFF'))),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.greyLight, width: 2),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Toca para elegir color',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            Text(
                              _selectedColor,
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: AppColors.grey,
                                fontFamily: 'monospace',
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.chevron_right, color: AppColors.grey),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: _handleSave,
          child: const Text('Crear'),
        ),
      ],
    );
  }
}
