import 'package:dompetlog/data/service/spending_limit_service.dart';
import 'package:flutter/material.dart';

class SpendingProgressCard extends StatelessWidget {
  final bool isEnabled;
  final String selectedPeriod;
  final SpendingLimitStatus? status;

  const SpendingProgressCard({
    super.key,
    required this.isEnabled,
    required this.selectedPeriod,
    required this.status,
  });

  String _formatRupiah(double value) {
    final digits = value.round().toString();
    final formatted = digits.replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
    return 'Rp $formatted';
  }

  String _periodTitle(String period) {
    switch (period) {
      case 'daily':
        return 'Per Hari';
      case 'monthly':
        return 'Per Bulan';
      case 'yearly':
        return 'Per Tahun';
      default:
        return 'Per Hari';
    }
  }

  @override
  Widget build(BuildContext context) {
    final double ratio = (status?.ratio ?? 0.0).clamp(0.0, 1.0);
    final double rawPct = status?.percentage ?? 0.0;

    final Color progressColor = rawPct >= 100
        ? const Color(0xFFEF4444)
        : (rawPct >= 80 ? const Color(0xFFF59E0B) : const Color(0xFF437BF3));

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: Colors.black.withValues(alpha: 0.05),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Pengeluaran ${_periodTitle(selectedPeriod)}',
                style: const TextStyle(
                  color: Color(0xFF8E95A2),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: progressColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  !isEnabled
                      ? 'Nonaktif'
                      : (rawPct >= 100
                          ? 'Melewati Batas'
                          : (rawPct >= 80
                              ? 'Hampir Batas (80%+)'
                              : 'Aman')),
                  style: TextStyle(
                    color: progressColor,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                _formatRupiah(status?.currentSpent ?? 0),
                style: const TextStyle(
                  color: Color(0xFF1A1D26),
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
              if (isEnabled && (status?.limitAmount ?? 0) > 0) ...[
                const SizedBox(width: 6),
                Text(
                  '/ ${_formatRupiah(status!.limitAmount)}',
                  style: const TextStyle(
                    color: Color(0xFF8E95A2),
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: isEnabled ? ratio : 0,
              minHeight: 9,
              backgroundColor: const Color(0xFFE5E9F0),
              valueColor: AlwaysStoppedAnimation<Color>(progressColor),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            !isEnabled
                ? 'Aktifkan pengingat di bawah agar mendapat peringatan saat pengeluaran mendekati atau melewati target.'
                : 'Terpakai ${rawPct.toStringAsFixed(0)}% dari batas ${_periodTitle(selectedPeriod).toLowerCase()}.',
            style: const TextStyle(
              color: Color(0xFF6B7280),
              fontSize: 12.5,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}