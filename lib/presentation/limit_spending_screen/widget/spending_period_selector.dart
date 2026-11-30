import 'package:flutter/material.dart';

class SpendingPeriodSelector extends StatelessWidget {
  final String selectedPeriod;
  final ValueChanged<String> onChanged;

  const SpendingPeriodSelector({
    super.key,
    required this.selectedPeriod,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _PeriodChip(
          label: 'Per Hari',
          isSelected: selectedPeriod == 'daily',
          onTap: () => onChanged('daily'),
        ),
        const SizedBox(width: 10),
        _PeriodChip(
          label: 'Per Bulan',
          isSelected: selectedPeriod == 'monthly',
          onTap: () => onChanged('monthly'),
        ),
        const SizedBox(width: 10),
        _PeriodChip(
          label: 'Per Tahun',
          isSelected: selectedPeriod == 'yearly',
          onTap: () => onChanged('yearly'),
        ),
      ],
    );
  }
}

class _PeriodChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _PeriodChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected
                ? const Color(0xFFF59E0B).withValues(alpha: 0.12)
                : const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected
                  ? const Color(0xFFF59E0B)
                  : Colors.black.withValues(alpha: 0.06),
              width: isSelected ? 1.5 : 1,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: isSelected
                  ? const Color(0xFFD97706)
                  : const Color(0xFF6B7280),
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}