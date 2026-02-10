import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../config/app_colors.dart';
import '../../services/admin_stats_service.dart';
import '../../core/utils/currency_formatter.dart';

class AdminReportsScreen extends StatefulWidget {
  const AdminReportsScreen({super.key});

  @override
  State<AdminReportsScreen> createState() => _AdminReportsScreenState();
}

class _AdminReportsScreenState extends State<AdminReportsScreen> {
  final AdminStatsService _statsService = AdminStatsService();
  bool _isLoading = true;

  Map<String, dynamic> _systemStats = {};
  List<Map<String, dynamic>> _topCategories = [];
  List<Map<String, dynamic>> _topSpenders = [];
  List<Map<String, dynamic>> _expenseTrend = [];
  List<Map<String, dynamic>> _categoryDistribution = [];
  Map<String, dynamic> _dailyAverage = {};

  // Filtros
  DateTimeRange? _selectedDateRange;
  int _trendMonths = 6;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    _systemStats = await _statsService.getSystemStats();
    _topCategories = await _statsService.getMostUsedCategories(limit: 5);
    _topSpenders = await _statsService.getTopSpenders(limit: 5);
    _expenseTrend = await _statsService.getExpenseTrend(months: _trendMonths);
    _categoryDistribution = await _statsService.getCategoryDistribution();
    _dailyAverage = await _statsService.getDailyAverage();

    setState(() => _isLoading = false);
  }

  void _clearFilters() {
    setState(() {
      _selectedDateRange = null;
      _trendMonths = 6;
    });
    _loadData();
  }

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => _buildFilterSheet(),
    );
  }

  Widget _buildFilterSheet() {
    return StatefulBuilder(
      builder: (context, setModalState) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Filtros de Reportes',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Filtro de tendencia (meses)
              Text(
                'Período de Tendencia',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: [3, 6, 12].map((months) {
                  return ChoiceChip(
                    label: Text('$months meses'),
                    selected: _trendMonths == months,
                    onSelected: (selected) {
                      if (selected) {
                        setModalState(() => _trendMonths = months);
                        setState(() => _trendMonths = months);
                      }
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              // Filtro por fecha
              Text(
                'Rango de Fechas (Próximamente)',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'Filtrar datos por período específico estará disponible pronto',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.grey,
                    ),
              ),
              const SizedBox(height: 24),

              // Botones
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        _clearFilters();
                        Navigator.pop(context);
                      },
                      child: const Text('Resetear'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        _loadData();
                      },
                      child: const Text('Aplicar'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasActiveFilters = _trendMonths != 6 || _selectedDateRange != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reportes del Sistema'),
        actions: [
          IconButton(
            icon: Icon(
              Icons.filter_list,
              color: hasActiveFilters ? AppColors.accent : null,
            ),
            onPressed: _showFilterSheet,
            tooltip: 'Filtros',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Estadísticas globales
                  _buildGlobalStats(),

                  const SizedBox(height: 24),

                  // Tendencia de gastos
                  _buildSectionTitle('Tendencia de Gastos (6 meses)'),
                  const SizedBox(height: 16),
                  _buildTrendChart(),

                  const SizedBox(height: 24),

                  // Distribución por categoría
                  _buildSectionTitle('Distribución por Categoría'),
                  const SizedBox(height: 16),
                  _buildCategoryPieChart(),

                  const SizedBox(height: 24),

                  // Top categorías
                  _buildSectionTitle('Categorías Más Usadas'),
                  const SizedBox(height: 16),
                  _buildTopCategories(),

                  const SizedBox(height: 24),

                  // Top gastadores
                  _buildSectionTitle('Usuarios con Más Gastos'),
                  const SizedBox(height: 16),
                  _buildTopSpenders(),

                  const SizedBox(height: 24),

                  // Promedios
                  _buildSectionTitle('Promedios del Sistema'),
                  const SizedBox(height: 16),
                  _buildAverages(),
                ],
              ),
            ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
    );
  }

  Widget _buildGlobalStats() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary, AppColors.primaryLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            'Estadísticas Globales',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppColors.white,
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  '${_systemStats['totalUsers']}',
                  'Usuarios',
                  Icons.people,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  '${_systemStats['totalExpenses']}',
                  'Gastos',
                  Icons.receipt_long,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  CurrencyFormatter.formatCOPCompact(_systemStats['totalAmount'] ?? 0.0),
                  'Total',
                  Icons.attach_money,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  '${_systemStats['totalCategories']}',
                  'Categorías',
                  Icons.category,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String value, String label, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppColors.white, size: 28),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppColors.white,
                  fontWeight: FontWeight.bold,
                ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.white.withValues(alpha: 0.9),
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildTrendChart() {
    if (_expenseTrend.isEmpty) {
      return _buildEmptyState('No hay datos de tendencia');
    }

    return Container(
      height: 250,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.greyLight),
      ),
      child: LineChart(
        LineChartData(
          gridData: FlGridData(show: true, drawVerticalLine: false),
          titlesData: FlTitlesData(
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  if (value.toInt() >= 0 && value.toInt() < _expenseTrend.length) {
                    return Text(
                      _expenseTrend[value.toInt()]['monthName'],
                      style: Theme.of(context).textTheme.bodySmall,
                    );
                  }
                  return const Text('');
                },
                reservedSize: 30,
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 50,
                getTitlesWidget: (value, meta) {
                  return Text(
                    CurrencyFormatter.formatCOPCompact(value),
                    style: Theme.of(context).textTheme.bodySmall,
                  );
                },
              ),
            ),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          borderData: FlBorderData(show: false),
          lineBarsData: [
            LineChartBarData(
              spots: _expenseTrend.asMap().entries.map((entry) {
                return FlSpot(
                  entry.key.toDouble(),
                  (entry.value['totalAmount'] as num).toDouble(),
                );
              }).toList(),
              isCurved: true,
              color: AppColors.primary,
              barWidth: 3,
              dotData: const FlDotData(show: true),
              belowBarData: BarAreaData(
                show: true,
                color: AppColors.primary.withValues(alpha: 0.1),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryPieChart() {
    if (_categoryDistribution.isEmpty) {
      return _buildEmptyState('No hay datos de categorías');
    }

    final total = _categoryDistribution.fold<double>(
      0,
      (sum, c) => sum + (c['total'] as num).toDouble(),
    );

    return Container(
      height: 280,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.greyLight),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: 50,
                sections: _categoryDistribution.map((category) {
                  final value = (category['total'] as num).toDouble();
                  final percentage = (value / total * 100);
                  final color = Color(
                    int.parse((category['color'] as String).replaceFirst('#', '0xFF')),
                  );

                  return PieChartSectionData(
                    color: color,
                    value: value,
                    title: '${percentage.toStringAsFixed(0)}%',
                    radius: 60,
                    titleStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.white,
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            flex: 1,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: _categoryDistribution.take(5).map((category) {
                final color = Color(
                  int.parse((category['color'] as String).replaceFirst('#', '0xFF')),
                );
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          category['name'],
                          style: Theme.of(context).textTheme.bodySmall,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopCategories() {
    if (_topCategories.isEmpty) {
      return _buildEmptyState('No hay categorías usadas');
    }

    return Column(
      children: _topCategories.map((category) {
        final color = Color(
          int.parse((category['color'] as String).replaceFirst('#', '0xFF')),
        );

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.greyLight),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(_getIcon(category['icon']), color: color, size: 20),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category['name'],
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    Text(
                      '${category['usage_count']} usos',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.grey,
                          ),
                    ),
                  ],
                ),
              ),
              Text(
                CurrencyFormatter.formatCOP((category['total_amount'] as num).toDouble()),
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildTopSpenders() {
    if (_topSpenders.isEmpty) {
      return _buildEmptyState('No hay usuarios con gastos');
    }

    return Column(
      children: _topSpenders.map((user) {
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.greyLight),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                child: Text(
                  (user['username'] as String).substring(0, 1).toUpperCase(),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user['username'],
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    Text(
                      '${user['expense_count']} gastos',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.grey,
                          ),
                    ),
                  ],
                ),
              ),
              Text(
                CurrencyFormatter.formatCOP((user['total_amount'] as num).toDouble()),
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildAverages() {
    if (!_dailyAverage['success']) {
      return _buildEmptyState('Error al calcular promedios');
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.accent.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          _buildAverageRow(
            'Promedio por usuario',
            CurrencyFormatter.formatCOP(_systemStats['avgPerUser'] ?? 0.0),
          ),
          const Divider(height: 24),
          _buildAverageRow(
            'Promedio de gastos por día',
            '${(_dailyAverage['avgExpensesPerDay'] ?? 0.0).toStringAsFixed(1)} gastos',
          ),
          const Divider(height: 24),
          _buildAverageRow(
            'Promedio de monto por día',
            CurrencyFormatter.formatCOP(_dailyAverage['avgAmountPerDay'] ?? 0.0),
          ),
        ],
      ),
    );
  }

  Widget _buildAverageRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(String message) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: AppColors.greyLight.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(
        child: Text(
          message,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.grey,
              ),
        ),
      ),
    );
  }

  IconData _getIcon(String iconName) {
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
      case 'shopping_cart':
        return Icons.shopping_cart;
      case 'local_cafe':
        return Icons.local_cafe;
      case 'directions_car':
        return Icons.directions_car;
      case 'school':
        return Icons.school;
      case 'fitness_center':
        return Icons.fitness_center;
      default:
        return Icons.category;
    }
  }
}
