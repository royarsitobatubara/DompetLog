import 'package:dompetlog/core/app_color.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class HomeQuickActions extends StatelessWidget {
  final String remainingLimitText;
  final bool isLimitWarning;
  final int todayTransactionCount;
  final double storagePercentage;
  final VoidCallback? onLimitTap;
  final VoidCallback? onTodayTap;
  final VoidCallback? onStorageTap;

  const HomeQuickActions({
    super.key,
    required this.remainingLimitText,
    required this.isLimitWarning,
    required this.todayTransactionCount,
    required this.storagePercentage,
    this.onLimitTap,
    this.onTodayTap,
    this.onStorageTap,
  });

  @override
  Widget build(BuildContext context) {
    final String storageText = '${storagePercentage.toStringAsFixed(0)}%';

    return Row(
      children: [
        Expanded(
          child: _QuickActionTile(
            icon: Icons.pie_chart_outline_rounded,
            accentColor: isLimitWarning
                ? const Color(0xFFEF4444)
                : const Color(0xFFEE6C00),
            valueText: remainingLimitText,
            label: 'Sisa Limit',
            onTap: null,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _QuickActionTile(
            icon: Icons.receipt_long_rounded,
            accentColor: AppColor.blue,
            valueText: '${todayTransactionCount}x',
            label: 'Hari Ini',
            onTap: null,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _QuickActionTile(
            icon: Icons.savings_outlined,
            accentColor: const Color(0xFF10B981),
            valueText: storageText,
            label: 'Simpanan',
            onTap: null,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _QuickActionTile(
            icon: Icons.calculate_rounded,
            accentColor: const Color(0xFF6366F1),
            valueText: 'Hitung',
            label: 'Kalkulator',
            onTap: () => context.push('/calculate'),
          ),
        ),
      ],
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  final IconData icon;
  final Color accentColor;
  final String valueText;
  final String label;
  final VoidCallback? onTap;

  const _QuickActionTile({
    required this.icon,
    required this.accentColor,
    required this.valueText,
    required this.label,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColor.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: Colors.black.withValues(alpha: 0.06),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.025),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: accentColor,
                  size: 20,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                valueText,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFF1A1D26),
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.2,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFF8E95A2),
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}