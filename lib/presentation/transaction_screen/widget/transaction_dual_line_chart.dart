import 'dart:ui' as ui;
import 'package:dompetlog/presentation/transaction_screen/widget/time_period_selector.dart';
import 'package:flutter/material.dart';

class DualLinePoint {
  final String label;
  final double income;
  final double expense;

  const DualLinePoint({
    required this.label,
    required this.income,
    required this.expense,
  });
}

class TransactionDualLineChart extends StatefulWidget {
  final TimePeriod period;
  final double totalIncome;
  final double totalExpense;
  final List<DualLinePoint> points;

  const TransactionDualLineChart({
    super.key,
    required this.period,
    required this.totalIncome,
    required this.totalExpense,
    required this.points,
  });

  @override
  State<TransactionDualLineChart> createState() =>
      _TransactionDualLineChartState();
}

class _TransactionDualLineChartState extends State<TransactionDualLineChart> {
  int? _selectedIndex;

  static const Color _incomeColor = Color(0xFF437BF3);
  static const Color _expenseColor = Color(0xFFEF4444);

  @override
  void didUpdateWidget(covariant TransactionDualLineChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.period != widget.period) {
      _selectedIndex = null;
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

  @override
  Widget build(BuildContext context) {
    final DualLinePoint? activePoint =
        (_selectedIndex != null && _selectedIndex! < widget.points.length)
            ? widget.points[_selectedIndex!]
            : null;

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
            color: const Color(0xFF437BF3).withValues(alpha: 0.06),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Ringkasan Pemasukan (Biru) vs Pengeluaran (Merah)
          Row(
            children: [
              Expanded(
                child: _SummaryPill(
                  label: 'Pemasukan',
                  amount: _formatRupiah(widget.totalIncome),
                  color: _incomeColor,
                  icon: Icons.south_west_rounded,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _SummaryPill(
                  label: 'Pengeluaran',
                  amount: _formatRupiah(widget.totalExpense),
                  color: _expenseColor,
                  icon: Icons.north_east_rounded,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // 2. Baris Legend / Tooltip Titik yang Diketuk
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            child: activePoint != null
                ? Container(
                    key: ValueKey('tip_${activePoint.label}'),
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.black.withValues(alpha: 0.05),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          activePoint.label,
                          style: const TextStyle(
                            color: Color(0xFF1A1D26),
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Row(
                          children: [
                            Text(
                              '+${_formatRupiah(activePoint.income)}',
                              style: const TextStyle(
                                color: _incomeColor,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              '-${_formatRupiah(activePoint.expense)}',
                              style: const TextStyle(
                                color: _expenseColor,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  )
                : Row(
                    key: const ValueKey('legend_default'),
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Arus Kas (${widget.period.label})',
                        style: const TextStyle(
                          color: Color(0xFF8E95A2),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Row(
                        children: [
                          _LegendDot(color: _incomeColor, label: 'Masuk'),
                          SizedBox(width: 12),
                          _LegendDot(color: _expenseColor, label: 'Keluar'),
                        ],
                      ),
                    ],
                  ),
          ),

          const SizedBox(height: 16),

          // 3. Kanvas Grafik Garis Gabungan (Biru & Merah)
          SizedBox(
            height: 165,
            width: double.infinity,
            child: LayoutBuilder(
              builder: (context, constraints) {
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (details) {
                    if (widget.points.isEmpty) return;
                    final double stepWidth =
                        constraints.maxWidth / widget.points.length;
                    final int tapped =
                        (details.localPosition.dx / stepWidth).floor().clamp(
                              0,
                              widget.points.length - 1,
                            );
                    setState(() {
                      _selectedIndex =
                          _selectedIndex == tapped ? null : tapped;
                    });
                  },
                  child: Column(
                    children: [
                      Expanded(
                        child: TweenAnimationBuilder<double>(
                          tween: Tween<double>(begin: 0.0, end: 1.0),
                          duration: const Duration(milliseconds: 550),
                          curve: Curves.easeOutCubic,
                          builder: (context, progress, _) {
                            return CustomPaint(
                              size: Size(constraints.maxWidth, 138),
                              painter: _DualLineChartPainter(
                                points: widget.points,
                                selectedIndex: _selectedIndex,
                                progress: progress,
                                incomeColor: _incomeColor,
                                expenseColor: _expenseColor,
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Label Sumbu X
                      Row(
                        children: List.generate(widget.points.length, (i) {
                          final bool isSelected = _selectedIndex == i;
                          return Expanded(
                            child: Text(
                              widget.points[i].label,
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.clip,
                              style: TextStyle(
                                color: isSelected
                                    ? const Color(0xFF1A1D26)
                                    : const Color(0xFF8E95A2),
                                fontSize: widget.points.length > 8 ? 9.5 : 11,
                                fontWeight: isSelected
                                    ? FontWeight.w800
                                    : FontWeight.w600,
                              ),
                            ),
                          );
                        }),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryPill extends StatelessWidget {
  final String label;
  final String amount;
  final Color color;
  final IconData icon;

  const _SummaryPill({
    required this.label,
    required this.amount,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 16),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: Color(0xFF8E95A2),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  amount,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: color,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF1A1D26),
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _DualLineChartPainter extends CustomPainter {
  final List<DualLinePoint> points;
  final int? selectedIndex;
  final double progress;
  final Color incomeColor;
  final Color expenseColor;

  _DualLineChartPainter({
    required this.points,
    required this.selectedIndex,
    required this.progress,
    required this.incomeColor,
    required this.expenseColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    const double topPad = 12;
    const double bottomPad = 8;
    final double chartHeight = size.height - topPad - bottomPad;

    // 1. Garis grid horizontal tipis
    final Paint gridPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.05)
      ..strokeWidth = 1;
    for (int i = 0; i <= 3; i++) {
      final double y = topPad + (chartHeight / 3) * i;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // 2. Hitung nilai maksimum dari kedua garis
    double maxVal = 0;
    for (final p in points) {
      if (p.income > maxVal) maxVal = p.income;
      if (p.expense > maxVal) maxVal = p.expense;
    }
    if (maxVal <= 0) maxVal = 1;

    // 3. Hitung koordinat titik-titik untuk masing-masing garis
    final double slotWidth = size.width / points.length;
    final List<Offset> incomeOffsets = [];
    final List<Offset> expenseOffsets = [];

    for (int i = 0; i < points.length; i++) {
      final double x = slotWidth * i + (slotWidth / 2);
      final double incNorm = (points[i].income / maxVal) * progress;
      final double expNorm = (points[i].expense / maxVal) * progress;

      final double yInc = topPad + chartHeight * (1 - incNorm);
      final double yExp = topPad + chartHeight * (1 - expNorm);

      incomeOffsets.add(Offset(x, yInc));
      expenseOffsets.add(Offset(x, yExp));
    }

    // 4. Garis vertikal penanda saat salah satu titik diketuk
    if (selectedIndex != null && selectedIndex! < incomeOffsets.length) {
      final double selX = incomeOffsets[selectedIndex!].dx;
      final Paint guidePaint = Paint()
        ..color = Colors.black.withValues(alpha: 0.14)
        ..strokeWidth = 1.2;
      canvas.drawLine(
        Offset(selX, topPad),
        Offset(selX, size.height - bottomPad),
        guidePaint,
      );
    }

    // 5. Gambar area gradasi & kurva halus untuk Pengeluaran (Merah) dan Pemasukan (Biru)
    _drawSmoothSeries(
      canvas: canvas,
      offsets: expenseOffsets,
      baseY: size.height - bottomPad,
      color: expenseColor,
    );
    _drawSmoothSeries(
      canvas: canvas,
      offsets: incomeOffsets,
      baseY: size.height - bottomPad,
      color: incomeColor,
    );

    // 6. Gambar titik node pada setiap posisi
    _drawNodes(canvas, expenseOffsets, expenseColor);
    _drawNodes(canvas, incomeOffsets, incomeColor);
  }

  void _drawSmoothSeries({
    required Canvas canvas,
    required List<Offset> offsets,
    required double baseY,
    required Color color,
  }) {
    if (offsets.isEmpty) return;

    final Path linePath = Path()..moveTo(offsets.first.dx, offsets.first.dy);
    for (int i = 0; i < offsets.length - 1; i++) {
      final Offset p0 = offsets[i];
      final Offset p1 = offsets[i + 1];
      final double midX = (p0.dx + p1.dx) / 2;
      linePath.cubicTo(midX, p0.dy, midX, p1.dy, p1.dx, p1.dy);
    }

    // Fill gradasi lembut di bawah garis
    final Path fillPath = Path.from(linePath)
      ..lineTo(offsets.last.dx, baseY)
      ..lineTo(offsets.first.dx, baseY)
      ..close();

    final Paint fillPaint = Paint()
      ..shader = ui.Gradient.linear(
        const Offset(0, 0),
        Offset(0, baseY),
        [
          color.withValues(alpha: 0.16),
          color.withValues(alpha: 0.0),
        ],
      );
    canvas.drawPath(fillPath, fillPaint);

    // Garis utama
    final Paint strokePaint = Paint()
      ..color = color
      ..strokeWidth = 2.6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(linePath, strokePaint);
  }

  void _drawNodes(Canvas canvas, List<Offset> offsets, Color color) {
    for (int i = 0; i < offsets.length; i++) {
      final bool isSelected = selectedIndex == i;
      final double radius = isSelected ? 5.0 : 3.2;

      canvas.drawCircle(
        offsets[i],
        radius + 1.5,
        Paint()..color = Colors.white,
      );
      canvas.drawCircle(
        offsets[i],
        radius,
        Paint()..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DualLineChartPainter oldDelegate) {
    return oldDelegate.points != points ||
        oldDelegate.selectedIndex != selectedIndex ||
        oldDelegate.progress != progress;
  }
}