import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../core/database/database_helper.dart';

class SystemSettingsScreen extends StatefulWidget {
  const SystemSettingsScreen({super.key});

  @override
  State<SystemSettingsScreen> createState() => _SystemSettingsScreenState();
}

class _SystemSettingsScreenState extends State<SystemSettingsScreen> {
  final _dbHelper = DatabaseHelper.instance;
  Map<String, dynamic>? _databaseInfo;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDatabaseInfo();
  }

  Future<void> _loadDatabaseInfo() async {
    setState(() => _isLoading = true);

    try {
      final db = await _dbHelper.database;

      // Contar registros en cada tabla
      final userCount = await db.rawQuery('SELECT COUNT(*) as count FROM users');
      final categoryCount = await db.rawQuery('SELECT COUNT(*) as count FROM categories');
      final expenseCount = await db.rawQuery('SELECT COUNT(*) as count FROM expenses');

      // Obtener tamaño de base de datos (estimado por número de registros)
      final totalRecords = (userCount[0]['count'] as int) +
                          (categoryCount[0]['count'] as int) +
                          (expenseCount[0]['count'] as int);

      setState(() {
        _databaseInfo = {
          'users': userCount[0]['count'],
          'categories': categoryCount[0]['count'],
          'expenses': expenseCount[0]['count'],
          'totalRecords': totalRecords,
          'version': 1,
        };
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al cargar información: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _showResetDatabaseDialog() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('⚠️ Restablecer Base de Datos'),
        content: const Text(
          'Esta acción eliminará TODOS los datos (usuarios, categorías y gastos) '
          'y restaurará la base de datos a su estado inicial.\n\n'
          '¿Estás completamente seguro?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('SÍ, RESTABLECER'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      await _resetDatabase();
    }
  }

  Future<void> _resetDatabase() async {
    try {
      await _dbHelper.resetDatabase();

      if (mounted) {
        // Cerrar sesión y volver al welcome
        final authProvider = Provider.of<AuthProvider>(context, listen: false);
        authProvider.logout();

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Base de datos restablecida exitosamente'),
            backgroundColor: AppColors.success,
          ),
        );

        Navigator.of(context).pushNamedAndRemoveUntil('/welcome', (route) => false);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al restablecer: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _showClearExpensesDialog() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('⚠️ Limpiar Gastos'),
        content: const Text(
          'Esta acción eliminará TODOS los gastos registrados.\n'
          'Los usuarios y categorías se mantendrán.\n\n'
          '¿Continuar?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.warning),
            child: const Text('SÍ, LIMPIAR'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      await _clearExpenses();
    }
  }

  Future<void> _clearExpenses() async {
    try {
      final db = await _dbHelper.database;
      await db.delete('expenses');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Todos los gastos han sido eliminados'),
            backgroundColor: AppColors.success,
          ),
        );
        _loadDatabaseInfo();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al limpiar gastos: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Configuración del Sistema'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Text(
                      'Panel de Control',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Gestiona la configuración y datos del sistema',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: AppColors.grey,
                          ),
                    ),
                    const SizedBox(height: 32),

                    // Información de la base de datos
                    Text(
                      'Información de la Base de Datos',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 16),

                    _buildInfoCard(
                      icon: Icons.people_outline,
                      label: 'Usuarios Registrados',
                      value: '${_databaseInfo?['users'] ?? 0}',
                      color: AppColors.primary,
                    ),
                    const SizedBox(height: 12),

                    _buildInfoCard(
                      icon: Icons.category_outlined,
                      label: 'Categorías Creadas',
                      value: '${_databaseInfo?['categories'] ?? 0}',
                      color: AppColors.categoryLuxury,
                    ),
                    const SizedBox(height: 12),

                    _buildInfoCard(
                      icon: Icons.receipt_long_outlined,
                      label: 'Gastos Registrados',
                      value: '${_databaseInfo?['expenses'] ?? 0}',
                      color: AppColors.categoryOuting,
                    ),
                    const SizedBox(height: 12),

                    _buildInfoCard(
                      icon: Icons.storage_outlined,
                      label: 'Total de Registros',
                      value: '${_databaseInfo?['totalRecords'] ?? 0}',
                      color: AppColors.categoryCredit,
                    ),
                    const SizedBox(height: 12),

                    _buildInfoCard(
                      icon: Icons.info_outline,
                      label: 'Versión de BD',
                      value: 'v${_databaseInfo?['version'] ?? 1}',
                      color: AppColors.grey,
                    ),

                    const SizedBox(height: 32),

                    // Información del administrador
                    Text(
                      'Información del Administrador',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 16),

                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.admin_panel_settings,
                                  color: AppColors.white,
                                  size: 28,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      user?.fullName ?? user?.username ?? 'Admin',
                                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                    Text(
                                      '@${user?.username ?? ''}',
                                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                            color: AppColors.grey,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Divider(color: AppColors.greyLight),
                          const SizedBox(height: 16),
                          _buildInfoRow(Icons.email_outlined, user?.email ?? ''),
                          const SizedBox(height: 8),
                          _buildInfoRow(Icons.badge_outlined, 'Administrador del Sistema'),
                        ],
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Acciones peligrosas
                    Text(
                      'Acciones del Sistema',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 16),

                    _buildActionButton(
                      icon: Icons.refresh,
                      label: 'Recargar Información',
                      description: 'Actualizar estadísticas de la base de datos',
                      onTap: _loadDatabaseInfo,
                      color: AppColors.primary,
                    ),
                    const SizedBox(height: 12),

                    _buildActionButton(
                      icon: Icons.delete_sweep,
                      label: 'Limpiar Gastos',
                      description: 'Eliminar todos los gastos (mantiene usuarios y categorías)',
                      onTap: _showClearExpensesDialog,
                      color: AppColors.warning,
                    ),
                    const SizedBox(height: 12),

                    _buildActionButton(
                      icon: Icons.restore,
                      label: 'Restablecer Base de Datos',
                      description: 'PELIGRO: Elimina TODO y restaura datos iniciales',
                      onTap: _showResetDatabaseDialog,
                      color: AppColors.error,
                    ),

                    const SizedBox(height: 32),

                    // Información de la app
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.greyLight.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.info_outline,
                            color: AppColors.grey,
                            size: 32,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Conti Diario',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Versión 1.0.0',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: AppColors.grey,
                                ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Sistema de gestión de gastos personales',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: AppColors.grey,
                                ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.greyLight),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.grey,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.grey),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required String description,
    required VoidCallback onTap,
    required Color color,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: AppColors.white, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.grey,
                        ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: color),
          ],
        ),
      ),
    );
  }
}
