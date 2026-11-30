import 'package:flutter/material.dart';

enum TimePeriod { all, today, week, month, year }

extension TimePeriodExtension on TimePeriod {
  String get label {
    switch (this) {
      case TimePeriod.all:
        return 'Semua';
      case TimePeriod.today:
        return 'Hari Ini';
      case TimePeriod.week:
        return 'Minggu Ini';
      case TimePeriod.month:
        return 'Bulan Ini';
      case TimePeriod.year:
        return 'Tahun Ini';
    }
  }
}

class TimePeriodSelector extends StatefulWidget {
  final TimePeriod selectedPeriod;
  final Color themeColor;
  final ValueChanged<TimePeriod> onChanged;

  const TimePeriodSelector({
    super.key,
    required this.selectedPeriod,
    required this.themeColor,
    required this.onChanged,
  });

  @override
  State<TimePeriodSelector> createState() => _TimePeriodSelectorState();
}

class _TimePeriodSelectorState extends State<TimePeriodSelector> {
  final ScrollController _scrollController = ScrollController();
  final List<GlobalKey> _tabKeys =
      List.generate(TimePeriod.values.length, (_) => GlobalKey());

  double _indicatorLeft = 0;
  double _indicatorWidth = 0;
  bool _hasMeasured = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _updateIndicator());
  }

  @override
  void didUpdateWidget(covariant TimePeriodSelector oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedPeriod != widget.selectedPeriod) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _updateIndicator());
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _updateIndicator() {
    final int selectedIndex = TimePeriod.values.indexOf(widget.selectedPeriod);
    if (selectedIndex == -1) return;

    final RenderBox? tabBox =
        _tabKeys[selectedIndex].currentContext?.findRenderObject() as RenderBox?;
    if (tabBox == null || !mounted) return;

    double leftOffset = 0;
    for (int i = 0; i < selectedIndex; i++) {
      final RenderBox? prevBox =
          _tabKeys[i].currentContext?.findRenderObject() as RenderBox?;
      if (prevBox != null) {
        leftOffset += prevBox.size.width;
      }
    }

    setState(() {
      _indicatorLeft = leftOffset;
      _indicatorWidth = tabBox.size.width;
      _hasMeasured = true;
    });

    if (_scrollController.hasClients) {
      final double maxScroll = _scrollController.position.maxScrollExtent;
      final double viewportWidth = _scrollController.position.viewportDimension;
      final double targetScroll =
          (leftOffset + (tabBox.size.width / 2) - (viewportWidth / 2))
              .clamp(0.0, maxScroll);

      _scrollController.animateTo(
        targetScroll,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F5F9),
        borderRadius: BorderRadius.circular(16),
      ),
      child: SingleChildScrollView(
        controller: _scrollController,
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        child: Stack(
          alignment: Alignment.centerLeft,
          children: [
            // 1. Pil Putih Meluncur Mulus
            if (_hasMeasured)
              AnimatedPositioned(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOutCubic,
                left: _indicatorLeft,
                width: _indicatorWidth,
                top: 0,
                bottom: 0,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                ),
              ),

            // 2. Barisan Label Tab
            Row(
              children: List.generate(TimePeriod.values.length, (index) {
                final period = TimePeriod.values[index];
                final bool isSelected = widget.selectedPeriod == period;

                return GestureDetector(
                  key: _tabKeys[index],
                  behavior: HitTestBehavior.opaque,
                  onTap: () => widget.onChanged(period),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    child: AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 240),
                      curve: Curves.easeInOutCubic,
                      style: TextStyle(
                        color: isSelected
                            ? widget.themeColor
                            : const Color(0xFF8E95A2),
                        fontSize: 12.5,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w600,
                      ),
                      child: Text(
                        period.label,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}