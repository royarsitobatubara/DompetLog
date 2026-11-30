import 'dart:convert';
import 'package:dompetlog/data/app_preferences.dart';
import 'package:dompetlog/data/repository/transaction_repository.dart';

class SpendingLimitStatus {
  final bool isEnabled;
  final double limitAmount;
  final String period; // 'daily', 'monthly', 'yearly'
  final double currentSpent;

  const SpendingLimitStatus({
    required this.isEnabled,
    required this.limitAmount,
    required this.period,
    required this.currentSpent,
  });

  double get ratio => limitAmount > 0 ? (currentSpent / limitAmount) : 0.0;
  double get percentage => ratio * 100;
  bool get isNearLimit => isEnabled && limitAmount > 0 && ratio >= 0.8 && ratio < 1.0;
  bool get isExceeded => isEnabled && limitAmount > 0 && ratio >= 1.0;
}

class SpendingLimitService {
  SpendingLimitService._();
  static final SpendingLimitService instance = SpendingLimitService._();

  Future<SpendingLimitStatus> getCurrentStatus() async {
    final bool enabled = AppPreferences.spendingLimitEnabled;
    final double limit = AppPreferences.spendingLimitAmount;
    final String period = AppPreferences.spendingLimitPeriod;

    final rows = await TransactionRepository.instance.getAllTransactions();
    final DateTime now = DateTime.now();

    double spent = 0.0;
    for (final tx in rows) {
      if (tx['type'] == 'income') continue;
      final DateTime? txDate = DateTime.tryParse(tx['date'] as String);
      if (txDate == null) continue;

      bool matches = false;
      if (period == 'daily') {
        matches = txDate.year == now.year &&
            txDate.month == now.month &&
            txDate.day == now.day;
      } else if (period == 'monthly') {
        matches = txDate.year == now.year && txDate.month == now.month;
      } else if (period == 'yearly') {
        matches = txDate.year == now.year;
      }

      if (matches) {
        spent += (tx['amount'] as num).toDouble();
      }
    }

    return SpendingLimitStatus(
      isEnabled: enabled,
      limitAmount: limit,
      period: period,
      currentSpent: spent,
    );
  }

  /// Dipanggil setelah menambah/mengubah transaksi pengeluaran atau mengubah batas
  Future<Map<String, String>?> evaluateAndRecordAlert() async {
    final status = await getCurrentStatus();
    if (!status.isEnabled || status.limitAmount <= 0) return null;

    final DateTime now = DateTime.now();
    final String periodKey = status.period == 'daily'
        ? '${now.year}-${now.month}-${now.day}'
        : (status.period == 'monthly'
            ? '${now.year}-${now.month}'
            : '${now.year}');

    final String periodLabel = status.period == 'daily'
        ? 'hari ini'
        : (status.period == 'monthly' ? 'bulan ini' : 'tahun ini');

    String? level;
    String? title;
    String? body;

    if (status.isExceeded && AppPreferences.notifyExceeded100) {
      level = 'exceeded';
      title = 'Batas Pengeluaran Terlewati!';
      body =
          'Pengeluaran $periodLabel sudah mencapai ${_formatRp(status.currentSpent)} dari batas ${_formatRp(status.limitAmount)} (${status.percentage.toStringAsFixed(0)}%).';
    } else if (status.isNearLimit && AppPreferences.notifyWarning80) {
      level = 'warning80';
      title = 'Pengeluaran Hampir Mencapai Batas';
      body =
          'Pengeluaran $periodLabel sudah menyentuh ${status.percentage.toStringAsFixed(0)}% (${_formatRp(status.currentSpent)} dari ${_formatRp(status.limitAmount)}).';
    }

    if (level == null || title == null || body == null) return null;

    final String signature = '$periodKey|$level|${status.limitAmount.toInt()}';
    if (AppPreferences.lastAlertSignature == signature) {
      // Sudah pernah memperingatkan level yang sama untuk periode & limit ini
      return null;
    }

    await AppPreferences.setLastAlertSignature(signature);

    final alertItem = {
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'title': title,
      'body': body,
      'type': level,
      'createdAt': now.toIso8601String(),
      'isRead': false,
    };

    final currentList = List<String>.of(AppPreferences.inAppNotifications);
    currentList.insert(0, jsonEncode(alertItem));
    await AppPreferences.setInAppNotifications(currentList);


    return {
      'title': title,
      'body': body,
      'type': level,
    };
  }

  String _formatRp(double val) {
    final digits = val.round().toString();
    final formatted = digits.replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
    return 'Rp $formatted';
  }
}