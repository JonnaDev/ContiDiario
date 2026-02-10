import 'package:flutter/material.dart';
import '../../config/app_colors.dart';
import '../../widgets/auth/login_modal.dart';
import '../../widgets/auth/register_modal.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  void _showLoginModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const LoginModal(),
    );
  }

  void _showRegisterModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const RegisterModal(),
    );
  }

        @override
        Widget build(BuildContext context) {
          return Scaffold(
            body: Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.primary,      // Azul oscuro arriba
            AppColors.primaryLight, // Azul claro abajo
          ],
        ),
      ),

        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 40),

                      // Logo o icono
                      Center(
                        child: Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(30),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.black.withValues(alpha: 0.1),
                                blurRadius: 20,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.account_balance_wallet_rounded,
                            size: 60,
                            color: AppColors.primary,
                          ),
                        ),
                      ),

                      const SizedBox(height: 40),

                      // Título
                      Center(
                        child: Text(
                          'Conti Diario',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.displayLarge?.copyWith(
                                color: AppColors.white,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Subtítulo
                      Center(
                        child: Text(
                          'Tu aliado financiero personal',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                color: AppColors.white.withValues(alpha: 0.9),
                                fontWeight: FontWeight.w500,
                              ),
                        ),
                      ),

                      const SizedBox(height: 40),

                      // Características
                      _buildFeatureItem(
                        context,
                        icon: Icons.trending_down_rounded,
                        title: 'Control Total',
                        description:
                            'Registra y organiza todos tus gastos diarios de manera simple y eficiente',
                      ),

                      const SizedBox(height: 24),

                      _buildFeatureItem(
                        context,
                        icon: Icons.pie_chart_rounded,
                        title: 'Visualiza tus Gastos',
                        description:
                            'Gráficas intuitivas que te muestran en qué gastas tu dinero',
                      ),

                      const SizedBox(height: 24),

                      _buildFeatureItem(
                        context,
                        icon: Icons.category_rounded,
                        title: 'Categorías Personalizadas',
                        description:
                            'Organiza tus gastos en categorías: Hogar, Salidas, Lujo, Emergencias y más',
                      ),

                      const SizedBox(height: 24),

                      _buildFeatureItem(
                        context,
                        icon: Icons.insights_rounded,
                        title: 'Análisis Inteligente',
                        description:
                            'Identifica patrones de gasto y toma mejores decisiones financieras',
                      ),

                      const SizedBox(height: 24),

                      _buildFeatureItem(
                        context,
                        icon: Icons.lock_rounded,
                        title: 'Seguro y Privado',
                        description:
                            'Tus datos están protegidos y almacenados de forma local en tu dispositivo',
                      ),

                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),

              // Botones de acción
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.black.withValues(alpha: 0.1),
                      blurRadius: 20,
                      offset: const Offset(0, -5),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Botón Iniciar Sesión
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => _showLoginModal(context),
                        child: const Text('Iniciar Sesión'),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Botón Registrarse
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () => _showRegisterModal(context),
                        child: const Text('Crear Cuenta'),
                      ),
                    ),

                    const SizedBox(height: 8),

                    // Texto informativo
                    Text(
                      '100% gratis y sin anuncios (sin funciones premium)',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.black,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.white.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: AppColors.white,
            size: 24,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppColors.white,
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.white.withValues(alpha: 0.85),
                      height: 1.5,
                    ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
