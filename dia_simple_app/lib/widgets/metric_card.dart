import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class MetricCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final bool isCompact;
  final String? subtitle;
  final VoidCallback? onTap;

  const MetricCard({
    Key? key,
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    this.isCompact = false,
    this.subtitle,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(isCompact ? AppSpacing.md : AppSpacing.lg),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppRadius.md),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // 🔝 Header con icono
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    icon,
                    color: color,
                    size: isCompact ? 20 : 24,
                  ),
                ),
                if (!isCompact)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppTheme.successGreen.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      '+12%',
                      style: TextStyle(
                        color: AppTheme.successGreen,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
            
            SizedBox(height: isCompact ? AppSpacing.sm : AppSpacing.md),
            
            // 💰 Valor principal
            Text(
              value,
              style: TextStyle(
                fontSize: isCompact ? 18 : 28,
                fontWeight: FontWeight.bold,
                color: AppTheme.neutral900,
              ),
            ),
            
            SizedBox(height: AppSpacing.xs),
            
            // 📝 Título
            Text(
              title,
              style: TextStyle(
                fontSize: isCompact ? 11 : 14,
                color: AppTheme.neutral600,
                fontWeight: FontWeight.w500,
              ),
            ),
            
            // 📊 Subtitle opcional
            if (subtitle != null) ...[
              SizedBox(height: AppSpacing.xs),
              Text(
                subtitle!,
                style: TextStyle(
                  fontSize: 10,
                  color: AppTheme.neutral600.withOpacity(0.8),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// 🎨 HERO FINANCIAL CARD
class HeroFinancialCard extends StatelessWidget {
  final String balance;
  final String growth;
  final List<Widget> miniCards;

  const HeroFinancialCard({
    Key? key,
    required this.balance,
    required this.growth,
    required this.miniCards,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: AppTheme.primaryGradient,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryBlue.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 📊 Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                '💰 Balance Actual',
                style: AppTextStyles.cardTitle,
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Julio 2025',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: AppSpacing.md),
          
          // 💰 Balance principal
          Text(
            balance,
            style: AppTextStyles.heroTitle,
          ),
          
          const SizedBox(height: AppSpacing.sm),
          
          // 📈 Growth indicator
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: 4,
            ),
            decoration: BoxDecoration(
              color: AppTheme.successGreen,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              growth,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          
          const SizedBox(height: AppSpacing.lg),
          
          // 📊 Mini cards row
          Row(
            children: miniCards
                .map((card) => Expanded(child: card))
                .toList()
                .expand((widget) => [
                      widget,
                      if (miniCards.indexOf(widget) < miniCards.length - 1)
                        const SizedBox(width: AppSpacing.sm),
                    ])
                .toList(),
          ),
        ],
      ),
    );
  }
}
