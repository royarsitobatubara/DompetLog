import 'dart:convert';

enum AutoFrequency { daily, weekly, monthly }

extension AutoFrequencyExtension on AutoFrequency {
  String get label {
    switch (this) {
      case AutoFrequency.daily:
        return 'Setiap Hari';
      case AutoFrequency.weekly:
        return 'Setiap Minggu';
      case AutoFrequency.monthly:
        return 'Setiap Bulan';
    }
  }
}

class AutoTransactionModel {
  final String id;
  final String title;
  final double amount;
  final String category;
  final String type; // 'income' atau 'expense'
  final String iconPath;
  final int colorHex;
  final AutoFrequency frequency;
  final int scheduleDay; // 1-7 untuk mingguan (Senin-Minggu), 1-31 untuk bulanan
  final bool isActive;
  final String? lastExecutedDate; // Format: yyyy-MM-dd

  const AutoTransactionModel({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.type,
    required this.iconPath,
    required this.colorHex,
    required this.frequency,
    this.scheduleDay = 1,
    this.isActive = true,
    this.lastExecutedDate,
  });

  bool get isIncome => type == 'income';

  String get scheduleDescription {
    switch (frequency) {
      case AutoFrequency.daily:
        return 'Otomatis setiap hari';
      case AutoFrequency.weekly:
        const days = [
          'Senin',
          'Selasa',
          'Rabu',
          'Kamis',
          'Jumat',
          'Sabtu',
          'Minggu',
        ];
        final dayName = days[(scheduleDay - 1).clamp(0, 6)];
        return 'Setiap hari $dayName';
      case AutoFrequency.monthly:
        return 'Setiap tanggal $scheduleDay';
    }
  }

  String get formattedAmount {
    final digits = amount.toInt().toString();
    final formatted = digits.replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
    return '${isIncome ? '+' : '-'}Rp $formatted';
  }

  AutoTransactionModel copyWith({
    String? title,
    double? amount,
    String? category,
    String? type,
    String? iconPath,
    int? colorHex,
    AutoFrequency? frequency,
    int? scheduleDay,
    bool? isActive,
    String? lastExecutedDate,
  }) {
    return AutoTransactionModel(
      id: id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      type: type ?? this.type,
      iconPath: iconPath ?? this.iconPath,
      colorHex: colorHex ?? this.colorHex,
      frequency: frequency ?? this.frequency,
      scheduleDay: scheduleDay ?? this.scheduleDay,
      isActive: isActive ?? this.isActive,
      lastExecutedDate: lastExecutedDate ?? this.lastExecutedDate,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'category': category,
      'type': type,
      'iconPath': iconPath,
      'colorHex': colorHex,
      'frequency': frequency.name,
      'scheduleDay': scheduleDay,
      'isActive': isActive,
      'lastExecutedDate': lastExecutedDate,
    };
  }

  factory AutoTransactionModel.fromMap(Map<String, dynamic> map) {
    final String parsedType = map['type'] ?? 'income';
    return AutoTransactionModel(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      amount: (map['amount'] as num?)?.toDouble() ?? 0,
      category: map['category'] ?? (parsedType == 'income' ? 'Gaji' : 'Tagihan'),
      type: parsedType,
      iconPath: map['iconPath'] ?? '',
      colorHex: map['colorHex'] ??
          (parsedType == 'income' ? 0xFF437BF3 : 0xFFEF4444),
      frequency: AutoFrequency.values.firstWhere(
        (e) => e.name == map['frequency'],
        orElse: () => AutoFrequency.monthly,
      ),
      scheduleDay: map['scheduleDay'] ?? 1,
      isActive: map['isActive'] ?? true,
      lastExecutedDate: map['lastExecutedDate'],
    );
  }

  static String encodeList(List<AutoTransactionModel> items) =>
      jsonEncode(items.map((e) => e.toMap()).toList());

  static List<AutoTransactionModel> decodeList(String raw) {
    final List<dynamic> decoded = jsonDecode(raw);
    return decoded.map((e) => AutoTransactionModel.fromMap(e)).toList();
  }
}