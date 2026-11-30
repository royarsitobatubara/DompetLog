import 'package:dompetlog/core/app_color.dart';
import 'package:dompetlog/data/repository/transaction_repository.dart';
import 'package:dompetlog/presentation/transaction_screen/widget/time_period_selector.dart';
import 'package:dompetlog/presentation/transaction_screen/widget/transaction_category_pie_chart.dart';
import 'package:dompetlog/presentation/transaction_screen/widget/transaction_dual_line_chart.dart';
import 'package:dompetlog/presentation/transaction_screen/widget/transaction_summary_chart.dart';
import 'package:dompetlog/presentation/widgets/transaction_item_card.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

enum _ChartMode { bar, pie }

class TransactionScreen extends StatefulWidget {
  final String? initialType;

  const TransactionScreen({super.key, this.initialType});

  @override
  State<TransactionScreen> createState() => _TransactionScreenState();
}

class _TransactionScreenState extends State<TransactionScreen> {
  TimePeriod _selectedPeriod = TimePeriod.all;
  _ChartMode _chartMode = _ChartMode.bar;
  List<TransactionMap> _allTransactions = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTransactions();
  }

  Future<void> _loadTransactions() async {
    final rows = await TransactionRepository.instance.getAllTransactions();
    if (!mounted) return;
    setState(() {
      _allTransactions = rows;
      _isLoading = false;
    });
  }

  String? _resolveTransactionType(BuildContext context) {
    if (widget.initialType != null) {
      return widget.initialType!.toLowerCase();
    }
    final String path = GoRouterState.of(context).uri.path.toLowerCase();
    if (path.contains('income')) return 'income';
    if (path.contains('outcome') || path.contains('expense')) return 'outcome';
    return null;
  }

  DateTime _parseDate(String dateStr) {
    final isoParsed = DateTime.tryParse(dateStr);
    if (isoParsed != null) return isoParsed;

    try {
      const Map<String, int> monthMap = {
        'Jan': 1, 'Feb': 2, 'Mar': 3, 'Apr': 4, 'Mei': 5, 'Jun': 6,
        'Jul': 7, 'Agu': 8, 'Sep': 9, 'Okt': 10, 'Nov': 11, 'Des': 12,
      };
      final parts = dateStr.split(' ');
      if (parts.length == 3) {
        return DateTime(
          int.parse(parts[2]),
          monthMap[parts[1]] ?? 1,
          int.parse(parts[0]),
        );
      }
    } catch (_) {}
    return DateTime.now();
  }

  String _formatDisplayDate(String rawDate) {
    final parsed = _parseDate(rawDate);
    const List<String> months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];
    final String day = parsed.day.toString().padLeft(2, '0');
    final String month = months[parsed.month - 1];
    return '$day $month ${parsed.year}';
  }

  String _formatCurrency(double value, {required bool isIncome}) {
    final int absVal = value.abs().round();
    final String formatted = absVal.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        );
    return '${isIncome ? '+' : '-'} Rp $formatted';
  }

  bool _isToday(DateTime date) {
    final DateTime now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  bool _isInSelectedPeriod(DateTime date, TimePeriod period) {
    if (period == TimePeriod.all) return true;

    final DateTime now = DateTime.now();
    switch (period) {
      case TimePeriod.all:
        return true;
      case TimePeriod.today:
        return _isToday(date);
      case TimePeriod.week:
        final DateTime startOfWeek =
            DateTime(now.year, now.month, now.day).subtract(
          Duration(days: now.weekday - 1),
        );
        final DateTime endOfWeek = startOfWeek.add(const Duration(days: 7));
        return !date.isBefore(startOfWeek) && date.isBefore(endOfWeek);
      case TimePeriod.month:
        return date.year == now.year && date.month == now.month;
      case TimePeriod.year:
        return date.year == now.year;
    }
  }

  List<TransactionMap> _sortWithTodayPriority(List<TransactionMap> list) {
    final sorted = List<TransactionMap>.of(list);
    sorted.sort((a, b) {
      final dateA = _parseDate(a['date'] as String);
      final dateB = _parseDate(b['date'] as String);

      final bool aIsToday = _isToday(dateA);
      final bool bIsToday = _isToday(dateB);

      if (aIsToday && !bIsToday) return -1;
      if (!aIsToday && bIsToday) return 1;

      final int dateCompare = dateB.compareTo(dateA);
      if (dateCompare != 0) return dateCompare;

      return ((b['id'] as int?) ?? 0).compareTo((a['id'] as int?) ?? 0);
    });
    return sorted;
  }

  List<CategoryPieSlice> _buildCategoryPieSlices(List<TransactionMap> filtered) {
    final Map<String, double> amountByCategory = {};
    final Map<String, Color> colorByCategory = {};

    for (final tx in filtered) {
      final String category = tx['category'] as String;
      final double amount = (tx['amount'] as num).toDouble();
      final Color color = Color(tx['color_hex'] as int);

      amountByCategory[category] = (amountByCategory[category] ?? 0) + amount;
      colorByCategory.putIfAbsent(category, () => color);
    }

    final slices = amountByCategory.entries.map((entry) {
      return CategoryPieSlice(
        category: entry.key,
        amount: entry.value,
        color: colorByCategory[entry.key] ?? const Color(0xFF437BF3),
      );
    }).toList();

    slices.sort((a, b) => b.amount.compareTo(a.amount));
    return slices;
  }

  List<ChartBarPoint> _buildSingleChartPoints(
    List<TransactionMap> filtered,
    TimePeriod period,
  ) {
    switch (period) {
      case TimePeriod.all:
      case TimePeriod.year:
        const months = [
          'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
          'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
        ];
        final List<double> totals = List.filled(12, 0);
        for (final tx in filtered) {
          totals[_parseDate(tx['date'] as String).month - 1] +=
              (tx['amount'] as num).toDouble();
        }
        return List.generate(
          12,
          (i) => ChartBarPoint(label: months[i], value: totals[i]),
        );

      case TimePeriod.today:
        final double total = filtered.fold(
          0,
          (s, e) => s + (e['amount'] as num).toDouble(),
        );
        return [
          ChartBarPoint(label: 'Pagi', value: total * 0.25),
          ChartBarPoint(label: 'Siang', value: total * 0.45),
          ChartBarPoint(label: 'Sore', value: total * 0.20),
          ChartBarPoint(label: 'Malam', value: total * 0.10),
        ];

      case TimePeriod.week:
        const days = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
        final List<double> totals = List.filled(7, 0);
        for (final tx in filtered) {
          totals[_parseDate(tx['date'] as String).weekday - 1] +=
              (tx['amount'] as num).toDouble();
        }
        return List.generate(
          7,
          (i) => ChartBarPoint(label: days[i], value: totals[i]),
        );

      case TimePeriod.month:
        final List<double> weeks = List.filled(4, 0);
        for (final tx in filtered) {
          final int weekIdx =
              ((_parseDate(tx['date'] as String).day - 1) ~/ 7).clamp(0, 3);
          weeks[weekIdx] += (tx['amount'] as num).toDouble();
        }
        return List.generate(
          4,
          (i) => ChartBarPoint(label: 'Mgg ${i + 1}', value: weeks[i]),
        );
    }
  }

  List<DualLinePoint> _buildDualLinePoints(
    List<TransactionMap> filtered,
    TimePeriod period,
  ) {
    switch (period) {
      case TimePeriod.all:
      case TimePeriod.year:
        const months = [
          'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
          'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
        ];
        final List<double> inc = List.filled(12, 0);
        final List<double> exp = List.filled(12, 0);
        for (final tx in filtered) {
          final int m = _parseDate(tx['date'] as String).month - 1;
          final double amt = (tx['amount'] as num).toDouble();
          if (tx['type'] == 'income') {
            inc[m] += amt;
          } else {
            exp[m] += amt;
          }
        }
        return List.generate(
          12,
          (i) =>
              DualLinePoint(label: months[i], income: inc[i], expense: exp[i]),
        );

      case TimePeriod.today:
        final double totInc = filtered
            .where((e) => e['type'] == 'income')
            .fold(0, (s, e) => s + (e['amount'] as num).toDouble());
        final double totExp = filtered
            .where((e) => e['type'] != 'income')
            .fold(0, (s, e) => s + (e['amount'] as num).toDouble());
        return [
          DualLinePoint(
              label: 'Pagi', income: totInc * 0.25, expense: totExp * 0.20),
          DualLinePoint(
              label: 'Siang', income: totInc * 0.45, expense: totExp * 0.45),
          DualLinePoint(
              label: 'Sore', income: totInc * 0.20, expense: totExp * 0.25),
          DualLinePoint(
              label: 'Malam', income: totInc * 0.10, expense: totExp * 0.10),
        ];

      case TimePeriod.week:
        const days = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
        final List<double> inc = List.filled(7, 0);
        final List<double> exp = List.filled(7, 0);
        for (final tx in filtered) {
          final int d = _parseDate(tx['date'] as String).weekday - 1;
          final double amt = (tx['amount'] as num).toDouble();
          if (tx['type'] == 'income') {
            inc[d] += amt;
          } else {
            exp[d] += amt;
          }
        }
        return List.generate(
          7,
          (i) => DualLinePoint(label: days[i], income: inc[i], expense: exp[i]),
        );

      case TimePeriod.month:
        final List<double> inc = List.filled(4, 0);
        final List<double> exp = List.filled(4, 0);
        for (final tx in filtered) {
          final int w =
              ((_parseDate(tx['date'] as String).day - 1) ~/ 7).clamp(0, 3);
          final double amt = (tx['amount'] as num).toDouble();
          if (tx['type'] == 'income') {
            inc[w] += amt;
          } else {
            exp[w] += amt;
          }
        }
        return List.generate(
          4,
          (i) => DualLinePoint(
            label: 'Mgg ${i + 1}',
            income: inc[i],
            expense: exp[i],
          ),
        );
    }
  }

  Future<void> _navigateAndRefresh(String route) async {
    await context.push(route);
    _loadTransactions();
  }

  @override
  Widget build(BuildContext context) {
    final String? txType = _resolveTransactionType(context);
    final bool isAllMode = txType == null;
    final bool isIncome = txType != 'outcome';

    final String screenTitle = txType == 'income'
        ? 'Income'
        : (txType == 'outcome' ? 'Outcome' : 'Semua Transaksi');
    final Color themeColor = txType == 'outcome'
        ? const Color(0xFFEF4444)
        : const Color(0xFF437BF3);

    final List<TransactionMap> filtered = _allTransactions.where((tx) {
      final bool txIsIncome = tx['type'] == 'income';
      final bool matchesType =
          isAllMode ? true : (txType == 'income' ? txIsIncome : !txIsIncome);
      final bool matchesTime = _isInSelectedPeriod(
        _parseDate(tx['date'] as String),
        _selectedPeriod,
      );
      return matchesType && matchesTime;
    }).toList();

    final List<TransactionMap> sortedList = _sortWithTodayPriority(filtered);

    final double totalIncome = sortedList
        .where((e) => e['type'] == 'income')
        .fold(0, (sum, item) => sum + (item['amount'] as num).toDouble());
    final double totalExpense = sortedList
        .where((e) => e['type'] != 'income')
        .fold(0, (sum, item) => sum + (item['amount'] as num).toDouble());
    final double totalSingle = sortedList.fold(
        0, (sum, item) => sum + (item['amount'] as num).toDouble());

    return Scaffold(
      backgroundColor: AppColor.white,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 12),
              child: Row(
                children: [
                  Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      onTap: () => context.pop(),
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: Colors.black.withValues(alpha: 0.06),
                          ),
                        ),
                        child: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: Color(0xFF1A1D26),
                          size: 18,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      screenTitle,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: isAllMode
                            ? const Color(0xFF1A1D26)
                            : themeColor,
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ),
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: themeColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      txType == 'outcome'
                          ? Icons.north_east_rounded
                          : (txType == 'income'
                              ? Icons.south_west_rounded
                              : Icons.show_chart_rounded),
                      color: themeColor,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),

            // Konten Scrollable
            Expanded(
              child: _isLoading
                  ? Center(
                      child: CircularProgressIndicator(color: themeColor),
                    )
                  : RefreshIndicator(
                      color: themeColor,
                      onRefresh: _loadTransactions,
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(24, 8, 24, 96),
                        children: [
                          // Filter Periode Waktu
                          TimePeriodSelector(
                            selectedPeriod: _selectedPeriod,
                            themeColor: themeColor,
                            onChanged: (period) {
                              setState(() => _selectedPeriod = period);
                            },
                          ),

                          const SizedBox(height: 14),

                          // Pemilih Jenis Grafik khusus halaman Income & Outcome
                          if (!isAllMode) ...[
                            _ChartTypeToggle(
                              selectedMode: _chartMode,
                              themeColor: themeColor,
                              onChanged: (mode) {
                                setState(() => _chartMode = mode);
                              },
                            ),
                            const SizedBox(height: 14),
                          ] else
                            const SizedBox(height: 4),

                          // Grafik
                          if (isAllMode)
                            TransactionDualLineChart(
                              period: _selectedPeriod,
                              totalIncome: totalIncome,
                              totalExpense: totalExpense,
                              points: _buildDualLinePoints(
                                  sortedList, _selectedPeriod),
                            )
                          else
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 280),
                              switchInCurve: Curves.easeOutCubic,
                              switchOutCurve: Curves.easeInCubic,
                              child: _chartMode == _ChartMode.bar
                                  ? TransactionSummaryChart(
                                      key: const ValueKey('bar_chart'),
                                      isIncome: isIncome,
                                      themeColor: themeColor,
                                      period: _selectedPeriod,
                                      totalAmount: totalSingle,
                                      transactionCount: sortedList.length,
                                      chartData: _buildSingleChartPoints(
                                          sortedList, _selectedPeriod),
                                    )
                                  : TransactionCategoryPieChart(
                                      key: const ValueKey('pie_chart'),
                                      isIncome: isIncome,
                                      themeColor: themeColor,
                                      period: _selectedPeriod,
                                      totalAmount: totalSingle,
                                      transactionCount: sortedList.length,
                                      slices:
                                          _buildCategoryPieSlices(sortedList),
                                    ),
                            ),

                          const SizedBox(height: 24),

                          // Sub-header Daftar Transaksi
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                txType == 'income'
                                    ? 'Daftar Pemasukan'
                                    : (txType == 'outcome'
                                        ? 'Daftar Pengeluaran'
                                        : 'Semua Aktivitas'),
                                style: const TextStyle(
                                  color: Color(0xFF1A1D26),
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.2,
                                ),
                              ),
                              Text(
                                '${sortedList.length} catatan',
                                style: const TextStyle(
                                  color: Color(0xFF8E95A2),
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 14),

                          if (sortedList.isEmpty)
                            _EmptyTransactionState(
                              isAllMode: isAllMode,
                              isIncome: isIncome,
                              periodLabel: _selectedPeriod.label,
                              themeColor: themeColor,
                            )
                          else
                            ...List.generate(sortedList.length, (index) {
                              final tx = sortedList[index];
                              final int id = tx['id'] as int;
                              final bool itemIsIncome = tx['type'] == 'income';
                              final String rawDate = tx['date'] as String;
                              final String formattedDate =
                                  _formatDisplayDate(rawDate);

                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: TransactionItemCard(
                                  itemKey: ValueKey('tx_$id'),
                                  title: tx['title'] as String,
                                  date: _isToday(_parseDate(rawDate))
                                      ? 'Hari ini • $formattedDate'
                                      : formattedDate,
                                  amount: _formatCurrency(
                                    (tx['amount'] as num).toDouble(),
                                    isIncome: itemIsIncome,
                                  ),
                                  category: tx['category'] as String,
                                  imageAsset: tx['icon_path'] as String,
                                  bgColor: Color(tx['color_hex'] as int),
                                  isIncome: itemIsIncome,
                                  onTap: () =>
                                      _navigateAndRefresh('/transaction/$id'),
                                  onEdit: () =>
                                      _navigateAndRefresh('/transaction/$id'),
                                  onDelete: () async {
                                    await TransactionRepository.instance
                                        .deleteTransaction(id);
                                    _loadTransactions();
                                  },
                                ),
                              );
                            }),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChartTypeToggle extends StatelessWidget {
  final _ChartMode selectedMode;
  final Color themeColor;
  final ValueChanged<_ChartMode> onChanged;

  const _ChartTypeToggle({
    required this.selectedMode,
    required this.themeColor,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F5F9),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildOption(
              mode: _ChartMode.bar,
              icon: Icons.bar_chart_rounded,
              label: 'Grafik Waktu',
            ),
          ),
          Expanded(
            child: _buildOption(
              mode: _ChartMode.pie,
              icon: Icons.pie_chart_rounded,
              label: 'Grafik Kategori',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOption({
    required _ChartMode mode,
    required IconData icon,
    required String label,
  }) {
    final bool isSelected = selectedMode == mode;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onChanged(mode),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeInOutCubic,
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(11),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected ? themeColor : const Color(0xFF8E95A2),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? themeColor : const Color(0xFF8E95A2),
                fontSize: 12.5,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyTransactionState extends StatelessWidget {
  final bool isAllMode;
  final bool isIncome;
  final String periodLabel;
  final Color themeColor;

  const _EmptyTransactionState({
    required this.isAllMode,
    required this.isIncome,
    required this.periodLabel,
    required this.themeColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: Colors.black.withValues(alpha: 0.04),
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: themeColor.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              isAllMode ? '📭' : (isIncome ? '🌱' : '🎉'),
              style: const TextStyle(fontSize: 30),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            isAllMode
                ? 'Belum Ada Transaksi'
                : (isIncome ? 'Dompet Masih Santai' : 'Wah, Belum Ada Jajan!'),
            style: const TextStyle(
              color: Color(0xFF1A1D26),
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            isAllMode
                ? 'Belum ada catatan pemasukan maupun pengeluaran pada periode ${periodLabel.toLowerCase()}.'
                : (isIncome
                    ? 'Belum ada catatan pemasukan pada periode ${periodLabel.toLowerCase()}.'
                    : 'Pengeluaran masih Rp 0 untuk ${periodLabel.toLowerCase()}. Pertahankan!'),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF8E95A2),
              fontSize: 13,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}