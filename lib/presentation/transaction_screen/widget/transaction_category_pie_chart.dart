import 'dart:math' as math;
import 'package:dompetlog/presentation/transaction_screen/widget/time_period_selector.dart';
import 'package:flutter/material.dart';

class CategoryPieSlice {
  final String category;
  final double amount;
  final Color color;

  const CategoryPieSlice({
    required this.category,
    required this.amount,
    required this.color,
  });
}

class TransactionCategoryPieChart extends StatefulWidget {
  final bool isIncome;
  final Color themeColor;
  final TimePeriod period;
  final double totalAmount;
  final int transactionCount;
  final List<CategoryPieSlice> slices;

  const TransactionCategoryPieChart({
    super.key,
    required this.isIncome,
    required this.themeColor,
    required this.period,
    required this.totalAmount,
    required this.transactionCount,
    required this.slices,
  });

  @override
  State<TransactionCategoryPieChart> createState() =>
      _TransactionCategoryPieChartState();
}

class _TransactionCategoryPieChartState
    extends State<TransactionCategoryPieChart> {
  int? _selectedIndex;

  @override
  void didUpdateWidget(covariant TransactionCategoryPieChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.slices.length != widget.slices.length ||
        oldWidget.period != widget.period) {
      _selectedIndex = null;
    }
  }

  String _formatFullRupiah(double value) {
    final int absVal = value.abs().round();
    final String formatted = absVal.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        );
    return 'Rp $formatted';
  }

  @override
  Widget build(BuildContext context) {
    final bool hasData = widget.slices.isNotEmpty && widget.totalAmount > 0;
    final CategoryPieSlice? activeSlice = (_selectedIndex != null &&
            _selectedIndex! >= 0 &&
            _selectedIndex! < widget.slices.length)
        ? widget.slices[_selectedIndex!]
        : null;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: Colors.black.withValues(alpha: 0.05),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Ringkasan
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                widget.isIncome
                    ? 'Proporsi Pemasukan (${widget.period.label})'
                    : 'Proporsi Pengeluaran (${widget.period.label})',
                style: const TextStyle(
                  color: Color(0xFF8E95A2),
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: widget.themeColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${widget.slices.length} kategori',
                  style: TextStyle(
                    color: widget.themeColor,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            _formatFullRupiah(widget.totalAmount),
            style: const TextStyle(
              color: Color(0xFF1A1D26),
              fontSize: 24,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 20),

          if (!hasData)
            Container(
              height: 160,
              alignment: Alignment.center,
              child: const Text(
                'Belum ada data kategori untuk ditampilkan',
                style: TextStyle(
                  color: Color(0xFF8E95A2),
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            )
          else ...[
            // Donut Pie Chart di Tengah
            Center(
              child: SizedBox(
                width: 190,
                height: 190,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.0, end: 1.0),
                  duration: const Duration(milliseconds: 550),
                  curve: Curves.easeOutCubic,
                  builder: (context, progress, _) {
                    return Stack(
                      alignment: Alignment.center,
                      children: [
                        CustomPaint(
                          size: const Size(190, 190),
                          painter: _DonutPiePainter(
                            slices: widget.slices,
                            total: widget.totalAmount,
                            progress: progress,
                            selectedIndex: _selectedIndex,
                          ),
                        ),
                        // Label Tengah Donut
                        SizedBox(
                          width: 108,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                activeSlice != null
                                    ? activeSlice.category
                                    : 'Total',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Color(0xFF8E95A2),
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                activeSlice != null
                                    ? '${((activeSlice.amount / widget.totalAmount) * 100).toStringAsFixed(1)}%' : '${widget.transactionCount}x',
                                style: TextStyle(
                                  color: activeSlice != null
                                      ? activeSlice.color
                                      : const Color(0xFF1A1D26),
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Daftar Rincian Kategori (Bisa diketuk untuk highlight slice)
            ...List.generate(widget.slices.length, (index) {
              final slice = widget.slices[index];
              final double pct = (slice.amount / widget.totalAmount) * 100;
              final bool isSelected = _selectedIndex == index;

              return Padding(
                padding: EdgeInsets.only(
                  bottom: index == widget.slices.length - 1 ? 0 : 8,
                ),
                child: InkWell(
                  onTap: () {
                    setState(() {
                      _selectedIndex = isSelected ? null : index;
                    });
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? slice.color.withValues(alpha: 0.08)
                          : const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected
                            ? slice.color.withValues(alpha: 0.4)
                            : Colors.transparent,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 11,
                          height: 11,
                          decoration: BoxDecoration(
                            color: slice.color,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            slice.category,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFF1A1D26),
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Text(
                          '${pct.toStringAsFixed(0)}%',
                          style: TextStyle(
                            color: slice.color,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          _formatFullRupiah(slice.amount),
                          style: const TextStyle(
                            color: Color(0xFF1A1D26),
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ],
        ],
      ),
    );
  }
}

class _DonutPiePainter extends CustomPainter {
  final List<CategoryPieSlice> slices;
  final double total;
  final double progress;
  final int? selectedIndex;

  _DonutPiePainter({
    required this.slices,
    required this.total,
    required this.progress,
    required this.selectedIndex,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (total <= 0 || slices.isEmpty) return;

    final Offset center = Offset(size.width / 2, size.height / 2);
    final double baseRadius = (size.width / 2) - 10;
    const double strokeWidth = 28;
    final double gapRadians = slices.length > 1 ? 0.035 : 0.0;

    double startAngle = -math.pi / 2;

    for (int i = 0; i < slices.length; i++) {
      final slice = slices[i];
      final double sweepTotal = (slice.amount / total) * (2 * math.pi);
      final double sweepAngle =
          math.max(0.0, (sweepTotal - gapRadians) * progress);

      final bool isSelected = selectedIndex == i;
      final double radius = isSelected ? baseRadius + 4 : baseRadius;

      final Paint paint = Paint()
        ..color = (selectedIndex != null && !isSelected)
            ? slice.color.withValues(alpha: 0.45)
            : slice.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = isSelected ? strokeWidth + 3 : strokeWidth
        ..strokeCap = StrokeCap.butt;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius - (strokeWidth / 2)),
        startAngle + (gapRadians / 2),
        sweepAngle,
        false,
        paint,
      );

      startAngle += sweepTotal;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPiePainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.selectedIndex != selectedIndex ||
        oldDelegate.slices != slices;
  }
}