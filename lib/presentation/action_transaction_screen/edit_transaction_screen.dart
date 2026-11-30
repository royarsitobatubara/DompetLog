import 'package:dompetlog/core/app_color.dart';
import 'package:dompetlog/data/model/category_data.dart';
import 'package:dompetlog/data/repository/transaction_repository.dart';
import 'package:dompetlog/presentation/action_transaction_screen/widget/amount_input_card.dart';
import 'package:dompetlog/presentation/action_transaction_screen/widget/category_grid_selector.dart';
import 'package:dompetlog/presentation/action_transaction_screen/widget/date_picker_field.dart';
import 'package:dompetlog/presentation/action_transaction_screen/widget/transaction_type_switch.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class EditTransactionScreen extends StatefulWidget {
  final int transactionId;

  const EditTransactionScreen({
    super.key,
    required this.transactionId,
  });

  @override
  State<EditTransactionScreen> createState() => _EditTransactionScreenState();
}

class _EditTransactionScreenState extends State<EditTransactionScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _titleController = TextEditingController();

  bool _isIncome = false;
  DateTime _selectedDate = DateTime.now();
  int _selectedCategoryIndex = 0;
  bool _isLoading = true;
  bool _isSaving = false;
  TransactionMap? _existingTransaction;

  List<CategoryOption> get _activeCategories => _isIncome
      ? CategoryData.incomeCategories
      : CategoryData.expenseCategories;

  @override
  void initState() {
    super.initState();
    _loadTransactionById();
  }

  Future<void> _loadTransactionById() async {
    final tx = await TransactionRepository.instance
        .getTransactionById(widget.transactionId);

    if (tx != null) {
      _existingTransaction = tx;
      _isIncome = tx['type'] == 'income';
      _titleController.text = tx['title'] as String;
      _amountController.text =
          _formatThousands((tx['amount'] as num).toInt());
      _selectedDate =
          DateTime.tryParse(tx['date'] as String) ?? DateTime.now();

      final String savedCategory = (tx['category'] as String).toLowerCase();
      final int catIndex = _activeCategories.indexWhere(
        (c) => c.name.toLowerCase() == savedCategory,
      );
      _selectedCategoryIndex = catIndex != -1 ? catIndex : 0;
    }

    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _titleController.dispose();
    super.dispose();
  }

  String _formatThousands(int value) {
    return value.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        );
  }

  String _formatDisplayDate(DateTime date) {
    const List<String> months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];
    final String day = date.day.toString().padLeft(2, '0');
    final String month = months[date.month - 1];
    return '$day $month ${date.year}';
  }

  String _formatIsoDate(DateTime date) {
    final DateTime? original =
        DateTime.tryParse(_existingTransaction?['date'] as String? ?? '');
    final combined = DateTime(
      date.year,
      date.month,
      date.day,
      original?.hour ?? DateTime.now().hour,
      original?.minute ?? DateTime.now().minute,
      original?.second ?? DateTime.now().second,
    );
    return combined.toIso8601String();
  }

  void _switchType(bool isIncome) {
    if (_isIncome == isIncome) return;
    setState(() {
      _isIncome = isIncome;
      _selectedCategoryIndex = 0;
    });
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF437BF3),
              onPrimary: Colors.white,
              onSurface: Color(0xFF1A1D26),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != _selectedDate) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _updateTransaction() async {
    if (_isSaving) return;
    if (!_formKey.currentState!.validate()) return;

    final String cleanDigits =
        _amountController.text.replaceAll(RegExp(r'[^0-9]'), '');
    final double amount = double.tryParse(cleanDigits) ?? 0;

    if (amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nominal transaksi harus lebih dari 0')),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      final CategoryOption selectedCat =
          _activeCategories[_selectedCategoryIndex];

      await TransactionRepository.instance.updateTransaction(
        widget.transactionId,
        {
          'title': _titleController.text.trim(),
          'amount': amount,
          'category': selectedCat.name,
          'type': _isIncome ? 'income' : 'outcome',
          'icon_path': selectedCat.iconPath,
          'color_hex': selectedCat.colorHex,
          'date': _formatIsoDate(_selectedDate),
        },
      );

      if (!mounted) return;
      context.pop(true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memperbarui transaksi: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _confirmDelete() async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Hapus Transaksi?',
          style: TextStyle(
            color: Color(0xFF1A1D26),
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        content: const Text(
          'Catatan transaksi ini akan dihapus secara permanen.',
          style: TextStyle(
            color: Color(0xFF6B7280),
            fontSize: 14,
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text(
              'Batal',
              style: TextStyle(
                color: Color(0xFF8E95A2),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Hapus',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await TransactionRepository.instance.deleteTransaction(widget.transactionId);
      if (!mounted) return;
      context.pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: AppColor.white,
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFF437BF3)),
        ),
      );
    }

    if (_existingTransaction == null) {
      return Scaffold(
        backgroundColor: AppColor.white,
        body: SafeArea(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Transaksi tidak ditemukan',
                  style: TextStyle(
                    color: Color(0xFF1A1D26),
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => context.pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF437BF3),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text('Kembali'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColor.white,
      body: SafeArea(
        child: Column(
          children: [
            // 1. Top Bar (Tombol Back + Judul + Tombol Hapus)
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
                      'Edit Transaksi',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFF1A1D26),
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ),
                  Material(
                    color: const Color(0xFFEF4444).withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      onTap: _confirmDelete,
                      borderRadius: BorderRadius.circular(14),
                      child: const SizedBox(
                        width: 44,
                        height: 44,
                        child: Icon(
                          Icons.delete_outline_rounded,
                          color: Color(0xFFEF4444),
                          size: 21,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // 2. Form Konten
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TransactionTypeSwitch(
                        isIncome: _isIncome,
                        onChanged: _switchType,
                      ),
                      const SizedBox(height: 24),

                      AmountInputCard(
                        controller: _amountController,
                        isIncome: _isIncome,
                      ),
                      const SizedBox(height: 24),

                      const Text(
                        'Keterangan',
                        style: TextStyle(
                          color: Color(0xFF1A1D26),
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _titleController,
                        textCapitalization: TextCapitalization.sentences,
                        style: const TextStyle(
                          color: Color(0xFF1A1D26),
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                        decoration: InputDecoration(
                          hintText: _isIncome
                              ? 'Contoh: Gaji Bulanan, Proyek Desain'
                              : 'Contoh: Makan Siang, Kopi Susu',
                          hintStyle: const TextStyle(
                            color: Color(0xFF8E95A2),
                            fontWeight: FontWeight.w400,
                          ),
                          filled: true,
                          fillColor: const Color(0xFFF8FAFC),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 16,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide(
                              color: Colors.black.withValues(alpha: 0.05),
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide(
                              color: Colors.black.withValues(alpha: 0.05),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: const BorderSide(
                              color: Color(0xFF437BF3),
                              width: 1.5,
                            ),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Keterangan tidak boleh kosong';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),

                      const Text(
                        'Tanggal',
                        style: TextStyle(
                          color: Color(0xFF1A1D26),
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      DatePickerField(
                        formattedDate: _formatDisplayDate(_selectedDate),
                        onTap: _pickDate,
                      ),
                      const SizedBox(height: 24),

                      const Text(
                        'Kategori',
                        style: TextStyle(
                          color: Color(0xFF1A1D26),
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      CategoryGridSelector(
                        categories: _activeCategories,
                        selectedIndex: _selectedCategoryIndex,
                        onSelect: (index) {
                          setState(() => _selectedCategoryIndex = index);
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // 3. Tombol Simpan Perubahan
            Container(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
              decoration: BoxDecoration(
                color: AppColor.white,
                border: Border(
                  top: BorderSide(
                    color: Colors.black.withValues(alpha: 0.05),
                  ),
                ),
              ),
              child: SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _updateTransaction,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF437BF3),
                    foregroundColor: AppColor.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: _isSaving
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'Simpan Perubahan',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.2,
                          ),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}