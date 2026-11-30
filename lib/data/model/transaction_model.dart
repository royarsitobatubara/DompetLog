import 'package:flutter/material.dart';

class TransactionModel {
  final int? id;
  final String title;
  final String category;
  final String type; // 'income' atau 'expense'
  final double amount;
  final String date;
  final String iconPath;
  final int colorHex;

  const TransactionModel({
    this.id,
    required this.title,
    required this.category,
    required this.type,
    required this.amount,
    required this.date,
    required this.iconPath,
    required this.colorHex,
  });

  bool get isIncome => type == 'income';
  Color get color => Color(colorHex);

  // Format nominal sederhana (misal: +Rp 5.500.000 atau -Rp 35.000)
  String get formattedAmount {
    final int intAmount = amount.toInt();
    final String formatted = intAmount.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        );
    return isIncome ? '+Rp $formatted' : '-Rp $formatted';
  }

  // Konversi dari Map SQLite ke Object Dart
  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      id: map['id'] as int?,
      title: map['title'] as String,
      category: map['category'] as String,
      type: map['type'] as String,
      amount: (map['amount'] as num).toDouble(),
      date: map['date'] as String,
      iconPath: map['icon_path'] as String,
      colorHex: map['color_hex'] as int,
    );
  }

  // Konversi dari Object Dart ke Map untuk disimpan ke SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'category': category,
      'type': type,
      'amount': amount,
      'date': date,
      'icon_path': iconPath,
      'color_hex': colorHex,
    };
  }
}