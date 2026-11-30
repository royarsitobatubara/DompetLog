import 'package:dompetlog/core/app_color.dart';
import 'package:dompetlog/data/model/auto_transaction_model.dart';
import 'package:dompetlog/data/repository/transaction_repository.dart';
import 'package:dompetlog/presentation/control_transaction_screen/widget/auto_schedule_card.dart';
import 'package:dompetlog/presentation/control_transaction_screen/widget/auto_schedule_form_sheet.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AutoScheduleBaseView extends StatefulWidget {
  final bool isIncome;

  const AutoScheduleBaseView({super.key, required this.isIncome});

  @override
  State<AutoScheduleBaseView> createState() => _AutoScheduleBaseViewState();
}

class _AutoScheduleBaseViewState extends State<AutoScheduleBaseView> {
  List<AutoTransactionModel> _schedules = [];
  bool _isLoading = true;

  String get _scheduleType => widget.isIncome ? 'income' : 'outcome';

  Color get _themeColor =>
      widget.isIncome ? const Color(0xFF437BF3) : const Color(0xFFEF4444);

  List<Color> get _cardGradient => widget.isIncome
      ? const [Color(0xFF437BF3), Color(0xFF2D62D8)]
      : const [Color(0xFFEF4444), Color(0xFFDC2626)];

  @override
  void initState() {
    super.initState();
    _loadSchedules();
  }

  Future<void> _loadSchedules() async {
    final items = await TransactionRepository.instance
        .getAutoTransactions(_scheduleType);
    if (!mounted) return;
    setState(() {
      _schedules = items;
      _isLoading = false;
    });
  }

  double get _estimatedMonthlyTotal {
    double total = 0;
    for (final item in _schedules) {
      if (!item.isActive) continue;
      switch (item.frequency) {
        case AutoFrequency.daily:
          total += item.amount * 30;
          break;
        case AutoFrequency.weekly:
          total += item.amount * 4;
          break;
        case AutoFrequency.monthly:
          total += item.amount;
          break;
      }
    }
    return total;
  }

  String _formatRupiah(double amount) {
    final digits = amount.toInt().toString();
    final formatted = digits.replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
    return 'Rp $formatted';
  }

  void _openForm({AutoTransactionModel? existing}) {
    AutoScheduleFormSheet.show(
      context: context,
      isIncome: widget.isIncome,
      existingItem: existing,
      onSave: (savedItem) async {
        final normalizedItem = savedItem.copyWith(type: _scheduleType);
        await TransactionRepository.instance
            .upsertAutoTransaction(normalizedItem);
        _loadSchedules();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final int activeCount = _schedules.where((e) => e.isActive).length;

    return Scaffold(
      backgroundColor: AppColor.white,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        backgroundColor: _themeColor,
        foregroundColor: Colors.white,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Jadwal Baru',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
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
                      widget.isIncome
                          ? 'Pemasukan Otomatis'
                          : 'Pengeluaran Otomatis',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFF1A1D26),
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ),
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: _themeColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      widget.isIncome
                          ? Icons.autorenew_rounded
                          : Icons.event_repeat_rounded,
                      color: _themeColor,
                      size: 21,
                    ),
                  ),
                ],
              ),
            ),

            // Konten
            Expanded(
              child: _isLoading
                  ? Center(
                      child: CircularProgressIndicator(color: _themeColor),
                    )
                  : RefreshIndicator(
                      color: _themeColor,
                      onRefresh: _loadSchedules,
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(24, 8, 24, 96),
                        children: [
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: _cardGradient,
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: [
                                BoxShadow(
                                  color: _themeColor.withValues(alpha: 0.25),
                                  blurRadius: 18,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      widget.isIncome
                                          ? 'Estimasi Rutin / Bulan'
                                          : 'Estimasi Tagihan / Bulan',
                                      style: const TextStyle(
                                        color: Colors.white70,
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
                                        color: Colors.white
                                            .withValues(alpha: 0.18),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        '$activeCount Jadwal Aktif',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  _formatRupiah(_estimatedMonthlyTotal),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 26,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.5,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  widget.isIncome
                                      ? 'Saldo otomatis bertambah saat tanggal atau hari jadwal tiba tanpa perlu input manual.'
                                      : 'Pengeluaran rutin otomatis tercatat dan mengurangi saldo saat jadwal tiba.',
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 12,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 24),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Daftar Jadwal',
                                style: TextStyle(
                                  color: Color(0xFF1A1D26),
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                '${_schedules.length} jadwal',
                                style: const TextStyle(
                                  color: Color(0xFF8E95A2),
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 14),

                          if (_schedules.isEmpty)
                            Container(
                              padding: const EdgeInsets.all(32),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(22),
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    widget.isIncome ? '🗓️' : '🧾',
                                    style: const TextStyle(fontSize: 32),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    widget.isIncome
                                        ? 'Belum Ada Jadwal Otomatis'
                                        : 'Belum Ada Pengeluaran Otomatis',
                                    style: const TextStyle(
                                      color: Color(0xFF1A1D26),
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    widget.isIncome
                                        ? 'Tambahkan jadwal gaji bulanan atau pendapatan rutin harianmu di tombol bawah.'
                                        : 'Tambahkan jadwal tagihan bulanan atau pengeluaran harianmu di tombol bawah.',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: Color(0xFF8E95A2),
                                      fontSize: 13,
                                      height: 1.5,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else
                            ..._schedules.map(
                              (item) => Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: AutoScheduleCard(
                                  item: item,
                                  onToggle: (val) async {
                                    final updated =
                                        item.copyWith(isActive: val);
                                    await TransactionRepository.instance
                                        .upsertAutoTransaction(updated);
                                    _loadSchedules();
                                  },
                                  onEdit: () => _openForm(existing: item),
                                  onDelete: () async {
                                    await TransactionRepository.instance
                                        .deleteAutoTransaction(item.id);
                                    _loadSchedules();
                                  },
                                ),
                              ),
                            ),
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