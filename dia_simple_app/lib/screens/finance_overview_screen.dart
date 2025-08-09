import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/metric_card.dart';
import 'incomes_screen.dart';
import 'expenses_screen.dart';
import 'quotations_screen.dart';
import 'categories_screen.dart';

class FinanceOverviewScreen extends StatelessWidget {
  final int userId;
  const FinanceOverviewScreen({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.neutral50,
      appBar: AppBar(
        title: const Text('💰 Módulo Financiero'),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 📊 RESUMEN FINANCIERO
            const Text(
              'Resumen Financiero',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppTheme.neutral900,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            
            // 💰 HERO CARDS ROW
            Row(
              children: [
                Expanded(
                  child: MetricCard(
                    title: 'Ingresos',
                    value: '\$25.4K',
                    icon: Icons.trending_up,
                    color: AppTheme.successGreen,
                    subtitle: 'Este mes',
                    onTap: () => _navigateToIncomes(context),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: MetricCard(
                    title: 'Gastos',
                    value: '\$18.2K',
                    icon: Icons.trending_down,
                    color: AppTheme.dangerRed,
                    subtitle: 'Este mes',
                    onTap: () => _navigateToExpenses(context),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: AppSpacing.md),
            
            // 📈 BALANCE CARD
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(AppRadius.md),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryBlue.withOpacity(0.2),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Balance Neto',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  const Text(
                    '\$7,200',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.successGreen,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text(
                      '+28% vs mes anterior',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: AppSpacing.xl),
            
            // 🛠️ HERRAMIENTAS FINANCIERAS
            const Text(
              'Herramientas',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppTheme.neutral900,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            
            // 🎯 GRID DE HERRAMIENTAS
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: AppSpacing.md,
              crossAxisSpacing: AppSpacing.md,
              childAspectRatio: 1.2,
              children: [
                _buildToolCard(
                  context,
                  icon: Icons.receipt_long,
                  title: 'Cotizaciones',
                  subtitle: 'Gestionar ofertas',
                  color: AppTheme.premiumPurple,
                  onTap: () => _navigateToQuotations(context),
                ),
                _buildToolCard(
                  context,
                  icon: Icons.category,
                  title: 'Categorías',
                  subtitle: 'Organizar gastos',
                  color: AppTheme.warningYellow,
                  onTap: () => _navigateToCategories(context),
                ),
                _buildToolCard(
                  context,
                  icon: Icons.analytics,
                  title: 'Reportes',
                  subtitle: 'Análisis detallado',
                  color: AppTheme.primaryBlue,
                  onTap: () => _showComingSoon(context),
                ),
                _buildToolCard(
                  context,
                  icon: Icons.file_download,
                  title: 'Exportar',
                  subtitle: 'Datos para contador',
                  color: AppTheme.neutral600,
                  onTap: () => _showComingSoon(context),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildToolCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppRadius.md),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                color: color,
                size: 28,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppTheme.neutral900,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 12,
                color: AppTheme.neutral600,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _navigateToIncomes(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => IncomesScreen(userId: userId)),
    );
  }

  void _navigateToExpenses(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => ExpensesScreen(userId: userId)),
    );
  }

  void _navigateToQuotations(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const QuotationsScreen()),
    );
  }

  void _navigateToCategories(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const CategoriesScreen()),
    );
  }

  void _showComingSoon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('🚀 Próximamente - Esta función estará disponible pronto'),
        backgroundColor: AppTheme.primaryBlue,
      ),
    );
  }
}
