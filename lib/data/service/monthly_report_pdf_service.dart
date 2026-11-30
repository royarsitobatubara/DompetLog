import 'dart:typed_data';
import 'package:dompetlog/data/app_preferences.dart';
import 'package:dompetlog/data/repository/transaction_repository.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class MonthlyReportPdfService {
  MonthlyReportPdfService._();
  static final MonthlyReportPdfService instance = MonthlyReportPdfService._();

  static const List<String> _monthsId = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
  ];

  String _formatRp(double value) {
    final bool isNeg = value < 0;
    final String digits = value.abs().round().toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        );
    return '${isNeg ? '-' : ''}Rp $digits';
  }

  String _formatShortDate(String rawDate) {
    final parsed = DateTime.tryParse(rawDate);
    if (parsed == null) return rawDate;
    final d = parsed.day.toString().padLeft(2, '0');
    final m = parsed.month.toString().padLeft(2, '0');
    return '$d/$m/${parsed.year}';
  }

  Future<Uint8List> buildCurrentMonthPdfBytes({DateTime? targetMonth}) async {
    final now = targetMonth ?? DateTime.now();
    final allTransactions =
        await TransactionRepository.instance.getAllTransactions();

    final monthlyTx = allTransactions.where((trx) {
      final parsed = DateTime.tryParse((trx['date'] ?? '').toString());
      if (parsed == null) return false;
      return parsed.year == now.year && parsed.month == now.month;
    }).toList();

    double totalIncome = 0;
    double totalOutcome = 0;

    for (final trx in monthlyTx) {
      final amount = (trx['amount'] as num?)?.toDouble() ?? 0;
      if (trx['type'] == 'income') {
        totalIncome += amount;
      } else {
        totalOutcome += amount;
      }
    }

    final double netFlow = totalIncome - totalOutcome;
    final String monthLabel = '${_monthsId[now.month - 1]} ${now.year}';
    final String userName = AppPreferences.userName;

    final doc = pw.Document();

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(24),
        build: (context) => [
          // Header Laporan
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'DOMPETLOG — LAPORAN KEUANGAN BULANAN',
                    style: pw.TextStyle(
                      fontSize: 16,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColor.fromInt(0xFF4346E3),
                    ),
                  ),
                  pw.SizedBox(height: 4),
                  pw.Text(
                    'Periode: $monthLabel',
                    style: const pw.TextStyle(
                      fontSize: 12,
                      color: PdfColors.grey700,
                    ),
                  ),
                  if (userName.isNotEmpty)
                    pw.Text(
                      'Pengguna: $userName',
                      style: const pw.TextStyle(
                        fontSize: 11,
                        color: PdfColors.grey700,
                      ),
                    ),
                ],
              ),
              pw.Text(
                'Dicetak: ${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}',
                style: const pw.TextStyle(
                  fontSize: 10,
                  color: PdfColors.grey600,
                ),
              ),
            ],
          ),

          pw.SizedBox(height: 18),

          // Ringkasan Bulanan
          pw.Container(
            padding: const pw.EdgeInsets.all(12),
            decoration: pw.BoxDecoration(
              color: PdfColor.fromInt(0xFFF8FAFC),
              borderRadius: pw.BorderRadius.circular(8),
              border: pw.Border.all(color: PdfColors.grey300),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
              children: [
                pw.Column(
                  children: [
                    pw.Text('Pemasukan', style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700)),
                    pw.SizedBox(height: 3),
                    pw.Text(
                      _formatRp(totalIncome),
                      style: pw.TextStyle(
                        fontSize: 12,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.green700,
                      ),
                    ),
                  ],
                ),
                pw.Column(
                  children: [
                    pw.Text('Pengeluaran', style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700)),
                    pw.SizedBox(height: 3),
                    pw.Text(
                      _formatRp(totalOutcome),
                      style: pw.TextStyle(
                        fontSize: 12,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.red700,
                      ),
                    ),
                  ],
                ),
                pw.Column(
                  children: [
                    pw.Text('Selisih Bersih', style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700)),
                    pw.SizedBox(height: 3),
                    pw.Text(
                      _formatRp(netFlow),
                      style: pw.TextStyle(
                        fontSize: 12,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColor.fromInt(0xFF4346E3),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          pw.SizedBox(height: 18),

          pw.Text(
            'Rincian Transaksi (${monthlyTx.length} transaksi)',
            style: pw.TextStyle(
              fontSize: 12,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 8),

          if (monthlyTx.isEmpty)
            pw.Padding(
              padding: const pw.EdgeInsets.symmetric(vertical: 24),
              child: pw.Center(
                child: pw.Text(
                  'Tidak ada transaksi tercatat pada bulan $monthLabel.',
                  style: const pw.TextStyle(fontSize: 11, color: PdfColors.grey600),
                ),
              ),
            )
          else
            pw.TableHelper.fromTextArray(
              headerStyle: pw.TextStyle(
                fontWeight: pw.FontWeight.bold,
                fontSize: 10,
                color: PdfColors.white,
              ),
              headerDecoration: pw.BoxDecoration(
                color: PdfColor.fromInt(0xFF4346E3),
              ),
              cellStyle: const pw.TextStyle(fontSize: 10),
              cellPadding: const pw.EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 6,
              ),
              headers: const ['Tanggal', 'Judul', 'Kategori', 'Jenis', 'Nominal'],
              data: monthlyTx.map((trx) {
                final bool isIncome = trx['type'] == 'income';
                final double amount = (trx['amount'] as num?)?.toDouble() ?? 0;
                return [
                  _formatShortDate((trx['date'] ?? '').toString()),
                  (trx['title'] ?? '-').toString(),
                  (trx['category'] ?? '-').toString(),
                  isIncome ? 'Masuk' : 'Keluar',
                  '${isIncome ? '+' : '-'} ${_formatRp(amount)}',
                ];
              }).toList(),
            ),
        ],
      ),
    );

    return doc.save();
  }

  Future<void> shareCurrentMonthReport() async {
    final now = DateTime.now();
    final bytes = await buildCurrentMonthPdfBytes(targetMonth: now);
    final monthStr = now.month.toString().padLeft(2, '0');
    final fileName = 'DompetLog_Laporan_${now.year}_$monthStr.pdf';

    await Printing.sharePdf(
      bytes: bytes,
      filename: fileName,
    );
  }
}