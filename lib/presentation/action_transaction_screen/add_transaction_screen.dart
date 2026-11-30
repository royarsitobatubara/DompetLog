import 'package:dompetlog/core/app_color.dart';
import 'package:dompetlog/data/model/category_data.dart';
import 'package:dompetlog/data/repository/transaction_repository.dart';
import 'package:dompetlog/data/service/spending_limit_service.dart';
import 'package:dompetlog/presentation/action_transaction_screen/widget/amount_input_card.dart';
import 'package:dompetlog/presentation/action_transaction_screen/widget/category_grid_selector.dart';
import 'package:dompetlog/presentation/action_transaction_screen/widget/date_picker_field.dart';
import 'package:dompetlog/presentation/action_transaction_screen/widget/transaction_type_switch.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _titleController = TextEditingController();

  bool _isIncome = false;
  bool _isSaving = false;
  DateTime _selectedDate = DateTime.now();
  int _selectedCategoryIndex = 0;

  List<CategoryOption> get _activeCategories => _isIncome
      ? CategoryData.incomeCategories
      : CategoryData.expenseCategories;

  @override
  void dispose() {
    _amountController.dispose();
    _titleController.dispose();
    super.dispose();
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

  String _formatDisplayDate(DateTime date) {
    const List<String> months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];
    final String day = date.day.toString().padLeft(2, '0');
    final String month = months[date.month - 1];
    return '$day $month ${date.year}';
  }

  // Format ISO-8601 (YYYY-MM-DD HH:mm:ss) agar urutan sorting & filter bulan di SQLite akurat
  String _formatIsoDate(DateTime date) {
    final now = DateTime.now();
    final combined = DateTime(
      date.year,
      date.month,
      date.day,
      now.hour,
      now.minute,
      now.second,
    );
    return combined.toIso8601String();
  }

Future<void> _saveTransaction() async {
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

      await TransactionRepository.instance.insertTransaction({
        'title': _titleController.text.trim(),
        'amount': amount,
        'category': selectedCat.name,
        'type': _isIncome ? 'income' : 'outcome',
        'icon_path': selectedCat.iconPath,
        'color_hex': selectedCat.colorHex,
        'date': _formatIsoDate(_selectedDate),
        'note': null,
      });

      // Cek batas pengeluaran jika transaksi adalah pengeluaran (outcome)
      if (!_isIncome) {
        final alert =
            await SpendingLimitService.instance.evaluateAndRecordAlert();
        if (alert != null && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: alert['type'] == 'exceeded'
                  ? const Color(0xFFEF4444)
                  : const Color(0xFFF59E0B),
              content: Text('${alert['title']}: ${alert['body']}'),
            ),
          );
        }
      }

      if (!mounted) return;
      context.pop(true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan transaksi: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.white,
      body: SafeArea(
        child: Column(
          children: [
            // 1. Top Bar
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
                      'Tambah Transaksi',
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

            // 3. Tombol Simpan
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
                  onPressed: _isSaving ? null : _saveTransaction,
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
                          'Simpan Transaksi',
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