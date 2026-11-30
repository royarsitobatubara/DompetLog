import 'package:dompetlog/data/repository/transaction_repository.dart';
import 'package:dompetlog/presentation/widgets/transaction_item_card.dart';
import 'package:flutter/material.dart';

class ReportTransactionPreviewList extends StatelessWidget {
  final List<TransactionMap> transactions;
  final String Function(double, {bool withSign, bool isIncome}) formatCurrency;
  final String Function(String) formatDisplayDate;

  const ReportTransactionPreviewList({
    super.key,
    required this.transactions,
    required this.formatCurrency,
    required this.formatDisplayDate,
  });

  @override
  Widget build(BuildContext context) {
    if (transactions.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: Colors.black.withValues(alpha: 0.05),
          ),
        ),
        child: const Column(
          children: [
            Icon(
              Icons.description_outlined,
              size: 42,
              color: Color(0xFFB0B7C3),
            ),
            SizedBox(height: 10),
            Text(
              'Belum Ada Transaksi di Bulan Ini',
              style: TextStyle(
                color: Color(0xFF1A1D26),
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(height: 4),
            Text(
              'Kamu tetap bisa mengunduh PDF laporan kosong atau mencatat transaksi terlebih dahulu.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFF8E95A2),
                fontSize: 12.5,
                height: 1.45,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: List.generate(transactions.length, (index) {
        final tx = transactions[index];
        final int id = tx['id'] as int;
        final bool isIncome = tx['type'] == 'income';
        final double amount = (tx['amount'] as num).toDouble();

        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: TransactionItemCard(
            itemKey: ValueKey('report_$id'),
            title: tx['title'] as String,
            date: formatDisplayDate(tx['date'] as String),
            amount: formatCurrency(
              amount,
              withSign: true,
              isIncome: isIncome,
            ),
            category: tx['category'] as String,
            imageAsset: tx['icon_path'] as String,
            bgColor: Color(tx['color_hex'] as int),
            isIncome: isIncome,
          ),
        );
      }),
    );
  }
}