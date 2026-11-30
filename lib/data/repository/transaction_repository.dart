import 'dart:async';
import 'package:dompetlog/data/database/database_helper.dart';
import 'package:dompetlog/data/model/auto_transaction_model.dart';
import 'package:sqflite/sqflite.dart';

typedef TransactionMap = Map<String, dynamic>;
typedef SummaryMap = Map<String, double>;

class TransactionRepository {
  TransactionRepository._();
  static final TransactionRepository instance = TransactionRepository._();

  Future<int> insertTransaction(TransactionMap data) async {
    final db = await DatabaseHelper.instance.database;
    return await db.insert(
      'transactions',
      data,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<TransactionMap>> getAllTransactions({String? type}) async {
    final db = await DatabaseHelper.instance.database;
    if (type != null && (type == 'income' || type == 'outcome')) {
      return await db.query(
        'transactions',
        where: 'type = ?',
        whereArgs: [type],
        orderBy: 'date DESC, id DESC',
      );
    }
    return await db.query(
      'transactions',
      orderBy: 'date DESC, id DESC',
    );
  }

  Future<TransactionMap?> getTransactionById(int id) async {
    final db = await DatabaseHelper.instance.database;
    final res = await db.query(
      'transactions',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return res.isNotEmpty ? res.first : null;
  }

  Future<int> updateTransaction(int id, TransactionMap data) async {
    final db = await DatabaseHelper.instance.database;
    return await db.update(
      'transactions',
      data,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteTransaction(int id) async {
    final db = await DatabaseHelper.instance.database;
    return await db.delete(
      'transactions',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Ringkasan Total Pemasukan, Pengeluaran, & Saldo untuk HomeScreen
  Future<SummaryMap> getSummary() async {
    final db = await DatabaseHelper.instance.database;
    final incomeRes = await db.rawQuery(
      "SELECT SUM(amount) as total FROM transactions WHERE type = 'income'",
    );
    final outcomeRes = await db.rawQuery(
      "SELECT SUM(amount) as total FROM transactions WHERE type != 'income'",
    );

    final double totalIncome =
        (incomeRes.first['total'] as num?)?.toDouble() ?? 0.0;
    final double totalOutcome =
        (outcomeRes.first['total'] as num?)?.toDouble() ?? 0.0;

    return {
      'income': totalIncome,
      'outcome': totalOutcome,
      'balance': totalIncome - totalOutcome,
    };
  }

  // ================= CRUD TRANSAKSI OTOMATIS =================

  Future<void> upsertAutoTransaction(AutoTransactionModel item) async {
    final db = await DatabaseHelper.instance.database;
    await db.insert(
      'auto_transactions',
      {
        'id': item.id,
        'title': item.title,
        'amount': item.amount,
        'category': item.category,
        'type': item.type,
        'icon_path': item.iconPath,
        'color_hex': item.colorHex,
        'frequency': item.frequency.name,
        'schedule_day': item.scheduleDay,
        'is_active': item.isActive ? 1 : 0,
        'last_executed_date': item.lastExecutedDate,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<AutoTransactionModel>> getAutoTransactions(String type) async {
    final db = await DatabaseHelper.instance.database;
    final rows = await db.query(
      'auto_transactions',
      where: 'type = ?',
      whereArgs: [type],
    );

    return rows.map((row) {
      return AutoTransactionModel(
        id: row['id'] as String,
        title: row['title'] as String,
        amount: (row['amount'] as num).toDouble(),
        category: row['category'] as String,
        type: row['type'] as String,
        iconPath: row['icon_path'] as String,
        colorHex: row['color_hex'] as int,
        frequency: AutoFrequency.values.firstWhere(
          (f) => f.name == row['frequency'],
          orElse: () => AutoFrequency.monthly,
        ),
        scheduleDay: row['schedule_day'] as int,
        isActive: (row['is_active'] as int) == 1,
        lastExecutedDate: row['last_executed_date'] as String?,
      );
    }).toList();
  }

  Future<void> deleteAutoTransaction(String id) async {
    final db = await DatabaseHelper.instance.database;
    await db.delete(
      'auto_transactions',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ================= AUTO-EKSEKUSI JADWAL JATUH TEMPO =================

  Future<int> executeDueAutoTransactions() async {
    final db = await DatabaseHelper.instance.database;
    final rows = await db.query(
      'auto_transactions',
      where: 'is_active = ?',
      whereArgs: [1],
    );

    if (rows.isEmpty) return 0;

    final DateTime now = DateTime.now();
    final String todayKey =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

    // Jumlah hari maksimum pada bulan berjalan (misal Nov = 30, Feb = 28/29)
    final int lastDayOfMonth = DateTime(now.year, now.month + 1, 0).day;

    int executedCount = 0;

    for (final row in rows) {
      final String? lastExec = row['last_executed_date'] as String?;
      // Lewati jika sudah dieksekusi hari ini (mencegah duplikasi saat app dibuka berkali-kali)
      if (lastExec != null && lastExec.startsWith(todayKey)) {
        continue;
      }

      final String frequency = row['frequency'] as String;
      final int scheduleDay = row['schedule_day'] as int;
      bool isDueToday = false;

      if (frequency == 'daily') {
        isDueToday = true;
      } else if (frequency == 'weekly') {
        isDueToday = (now.weekday == scheduleDay);
      } else if (frequency == 'monthly') {
        final int targetDay =
            scheduleDay > lastDayOfMonth ? lastDayOfMonth : scheduleDay;
        isDueToday = (now.day == targetDay);
      }

      if (isDueToday) {
        await db.insert('transactions', {
          'title': '${row['title']} (Otomatis)',
          'amount': (row['amount'] as num).toDouble(),
          'category': row['category'] as String,
          'type': row['type'] as String,
          'icon_path': row['icon_path'] as String,
          'color_hex': row['color_hex'] as int,
          'date': now.toIso8601String(),
          'note': 'Dicatat otomatis oleh jadwal ${row['id']}',
        });

        await db.update(
          'auto_transactions',
          {'last_executed_date': now.toIso8601String()},
          where: 'id = ?',
          whereArgs: [row['id']],
        );

        executedCount++;
      }
    }

    return executedCount;
  }
}