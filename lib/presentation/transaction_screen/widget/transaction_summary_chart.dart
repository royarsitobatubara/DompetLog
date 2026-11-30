import 'package:dompetlog/presentation/transaction_screen/widget/time_period_selector.dart';
import 'package:flutter/material.dart';

class ChartBarPoint {
  final String label;
  final double value;

  const ChartBarPoint({required this.label, required this.value});
}

class TransactionSummaryChart extends StatefulWidget {
  final bool isIncome;
  final Color themeColor;
  final TimePeriod period;
  final double totalAmount;
  final int transactionCount;
  final List<ChartBarPoint> chartData;

  const TransactionSummaryChart({
    super.key,
    required this.isIncome,
    required this.themeColor,
    required this.period,
    required this.totalAmount,
    required this.transactionCount,
    required this.chartData,
  });

  @override
  State<TransactionSummaryChart> createState() =>
      _TransactionSummaryChartState();
}

class _TransactionSummaryChartState extends State<TransactionSummaryChart> {
  int? _tappedBarIndex;

  @override
  void didUpdateWidget(covariant TransactionSummaryChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.period != widget.period ||
        oldWidget.isIncome != widget.isIncome) {
      _tappedBarIndex = null;
    }
  }

  String _formatRupiah(double amount) {
    final String digits = amount.toInt().toString();
    final String formatted = digits.replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
    return 'Rp $formatted';
  }

  String _formatCompact(double amount) {
    if (amount >= 1000000) {
      return '${(amount / 1000000).toStringAsFixed(1)}jt';
    } else if (amount >= 1000) {
      return '${(amount / 1000).toInt()}rb';
    }
    return amount.toInt().toString();
  }

  @override
  Widget build(BuildContext context) {
    final double maxVal = widget.chartData.isEmpty
        ? 1
        : widget.chartData
            .map((e) => e.value)
            .reduce((a, b) => a > b ? a : b);
    final double safeMax = maxVal <= 0 ? 1 : maxVal;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: Colors.black.withValues(alpha: 0.05),
        ),
        boxShadow: [
          BoxShadow(
            color: widget.themeColor.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Total + Badge Emoji Status
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Total ${widget.isIncome ? "Pemasukan" : "Pengeluaran"} (${widget.period.label})',
                    style: const TextStyle(
                      color: Color(0xFF8E95A2),
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _formatRupiah(widget.totalAmount),
                    style: TextStyle(
                      color: widget.themeColor,
                      fontSize: 25,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.6,
                    ),
                  ),
                ],
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: widget.themeColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.isIncome ? '💰' : '💸',
                      style: const TextStyle(fontSize: 14),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${widget.transactionCount}x',
                      style: TextStyle(
                        color: widget.themeColor,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 22),

          // Area Grafik Batang Interaktif
          SizedBox(
            height: 150,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(widget.chartData.length, (index) {
                final item = widget.chartData[index];
                final double ratio = (item.value / safeMax).clamp(0.0, 1.0);
                final bool isHighlighted = _tappedBarIndex == index ||
                    (_tappedBarIndex == null &&
                        item.value == maxVal &&
                        item.value > 0);

                return Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      setState(() {
                        _tappedBarIndex =
                            _tappedBarIndex == index ? null : index;
                      });
                    },
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        // Tooltip Nominal Mini di atas batang aktif
                        AnimatedOpacity(
                          duration: const Duration(milliseconds: 180),
                          opacity: isHighlighted && item.value > 0 ? 1.0 : 0.0,
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 6),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1A1D26),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              _formatCompact(item.value),
                              maxLines: 1,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),

                        // Batang Kapsul dengan Latar Track
                        Container(
                          width: widget.chartData.length > 8 ? 14 : 22,
                          height: 92,
                          alignment: Alignment.bottomCenter,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3F5F9),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: TweenAnimationBuilder<double>(
                            tween: Tween<double>(
                              begin: 0,
                              end: item.value == 0 ? 0.06 : ratio.clamp(0.12, 1.0),
                            ),
                            duration: const Duration(milliseconds: 450),
                            curve: Curves.easeOutBack,
                            builder: (context, animRatio, _) {
                              return Container(
                                width: double.infinity,
                                height: 92 * animRatio,
                                decoration: BoxDecoration(
                                  color: item.value == 0
                                      ? Colors.black.withValues(alpha: 0.06)
                                      : (isHighlighted
                                          ? widget.themeColor
                                          : widget.themeColor
                                              .withValues(alpha: 0.35)),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              );
                            },
                          ),
                        ),

                        const SizedBox(height: 8),

                        // Label Sumbu X (Jam / Hari / Minggu / Bulan)
                        Text(
                          item.label,
                          style: TextStyle(
                            color: isHighlighted
                                ? const Color(0xFF1A1D26)
                                : const Color(0xFF8E95A2),
                            fontSize: 11,
                            fontWeight: isHighlighted
                                ? FontWeight.w800
                                : FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}