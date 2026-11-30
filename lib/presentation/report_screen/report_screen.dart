import 'package:dompetlog/core/app_color.dart';
import 'package:dompetlog/data/repository/transaction_repository.dart';
import 'package:dompetlog/data/service/monthly_report_pdf_service.dart';
import 'package:dompetlog/presentation/report_screen/widget/report_month_summary_card.dart';
import 'package:dompetlog/presentation/report_screen/widget/report_transaction_preview_list.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  static const List<String> _monthsId = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
  ];

  List<TransactionMap> _monthlyTransactions = [];
  double _totalIncome = 0.0;
  double _totalOutcome = 0.0;
  bool _isLoading = true;
  bool _isDownloading = false;

  @override
  void initState() {
    super.initState();
    _loadCurrentMonthData();
  }

  Future<void> _loadCurrentMonthData() async {
    final now = DateTime.now();
    final allRows = await TransactionRepository.instance.getAllTransactions();

    final filtered = allRows.where((trx) {
      final parsed = DateTime.tryParse((trx['date'] ?? '').toString());
      if (parsed == null) return false;
      return parsed.year == now.year && parsed.month == now.month;
    }).toList();

    double income = 0.0;
    double outcome = 0.0;

    for (final trx in filtered) {
      final amount = (trx['amount'] as num?)?.toDouble() ?? 0.0;
      if (trx['type'] == 'income') {
        income += amount;
      } else {
        outcome += amount;
      }
    }

    if (!mounted) return;
    setState(() {
      _monthlyTransactions = filtered;
      _totalIncome = income;
      _totalOutcome = outcome;
      _isLoading = false;
    });
  }

  Future<void> _handleDownloadPdf() async {
    if (_isDownloading) return;
    setState(() => _isDownloading = true);

    try {
      final now = DateTime.now();
      await MonthlyReportPdfService.instance.shareCurrentMonthReport();
      if (!mounted) return;
      final label = '${_monthsId[now.month - 1]} ${now.year}';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Laporan PDF bulan $label siap diunduh atau dibagikan'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal membuat PDF: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isDownloading = false);
      }
    }
  }

  String _formatCurrency(
    double value, {
    bool withSign = false,
    bool isIncome = false,
  }) {
    final bool isNegative = value < 0;
    final int absVal = value.abs().round();
    final String formatted = absVal.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        );

    if (withSign) {
      return '${isIncome ? '+' : '-'} Rp $formatted';
    }
    return '${isNegative ? '-' : ''}Rp $formatted';
  }

  String _formatDisplayDate(String rawDate) {
    final parsed = DateTime.tryParse(rawDate);
    if (parsed == null) return rawDate;
    final day = parsed.day.toString().padLeft(2, '0');
    final month = _monthsId[parsed.month - 1].substring(0, 3);
    return '$day $month ${parsed.year}';
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final String monthLabel = '${_monthsId[now.month - 1]} ${now.year}';
    final double netFlow = _totalIncome - _totalOutcome;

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
                  const Expanded(
                    child: Text(
                      'Laporan Bulanan',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFF1A1D26),
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ),
                  const SizedBox(width: 44),
                ],
              ),
            ),

            // Konten Utama
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF437BF3),
                      ),
                    )
                  : RefreshIndicator(
                      color: const Color(0xFF437BF3),
                      backgroundColor: AppColor.white,
                      onRefresh: _loadCurrentMonthData,
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
                        children: [
                          ReportMonthSummaryCard(
                            monthLabel: monthLabel,
                            transactionCount: _monthlyTransactions.length,
                            incomeText: _formatCurrency(_totalIncome),
                            outcomeText: _formatCurrency(_totalOutcome),
                            netText: _formatCurrency(netFlow),
                            isDownloading: _isDownloading,
                            onDownloadPdf: _handleDownloadPdf,
                          ),
                          const SizedBox(height: 24),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'PRATINJAU TRANSAKSI BULAN INI',
                                style: TextStyle(
                                  color: Color(0xFF8E95A2),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.0,
                                ),
                              ),
                              Text(
                                monthLabel,
                                style: const TextStyle(
                                  color: Color(0xFF4346E3),
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          ReportTransactionPreviewList(
                            transactions: _monthlyTransactions,
                            formatCurrency: _formatCurrency,
                            formatDisplayDate: _formatDisplayDate,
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