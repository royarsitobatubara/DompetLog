import 'package:dompetlog/data/model/auto_transaction_model.dart';
import 'package:dompetlog/data/model/category_data.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AutoScheduleFormSheet extends StatefulWidget {
  final bool isIncome;
  final AutoTransactionModel? existingItem;
  final ValueChanged<AutoTransactionModel> onSave;

  const AutoScheduleFormSheet({
    super.key,
    required this.isIncome,
    this.existingItem,
    required this.onSave,
  });

  static Future<void> show({
    required BuildContext context,
    required bool isIncome,
    AutoTransactionModel? existingItem,
    required ValueChanged<AutoTransactionModel> onSave,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => AutoScheduleFormSheet(
        isIncome: isIncome,
        existingItem: existingItem,
        onSave: onSave,
      ),
    );
  }

  @override
  State<AutoScheduleFormSheet> createState() => _AutoScheduleFormSheetState();
}

class _AutoScheduleFormSheetState extends State<AutoScheduleFormSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _amountController;

  late AutoFrequency _frequency;
  late int _scheduleDay;
  int _selectedCategoryIndex = 0;

  Color get _themeColor =>
      widget.isIncome ? const Color(0xFF437BF3) : const Color(0xFFEF4444);

  List<CategoryOption> get _categories => widget.isIncome
      ? CategoryData.incomeCategories
      : CategoryData.expenseCategories;

  @override
  void initState() {
    super.initState();
    final item = widget.existingItem;
    _titleController = TextEditingController(text: item?.title ?? '');
    _amountController = TextEditingController(
      text: item != null ? _formatThousands(item.amount.toInt()) : '',
    );
    _frequency = item?.frequency ?? AutoFrequency.monthly;
    _scheduleDay = item?.scheduleDay ?? (widget.isIncome ? 5 : 1);

    if (item != null) {
      final idx = _categories.indexWhere(
        (c) => c.name.toLowerCase() == item.category.toLowerCase(),
      );
      _selectedCategoryIndex = idx != -1 ? idx : 0;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  String _formatThousands(int value) {
    return value.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final String digits =
        _amountController.text.replaceAll(RegExp(r'[^0-9]'), '');
    final double amount = double.tryParse(digits) ?? 0;
    if (amount <= 0) return;

    final cat = _categories[_selectedCategoryIndex];
    final result = AutoTransactionModel(
      id: widget.existingItem?.id ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      title: _titleController.text.trim(),
      amount: amount,
      category: cat.name,
      type: widget.isIncome ? 'income' : 'expense',
      iconPath: cat.iconPath,
      colorHex: cat.colorHex,
      frequency: _frequency,
      scheduleDay: _scheduleDay,
      isActive: widget.existingItem?.isActive ?? true,
      lastExecutedDate: widget.existingItem?.lastExecutedDate,
    );

    widget.onSave(result);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(24, 14, 24, 24 + bottomInset),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                widget.existingItem == null
                    ? (widget.isIncome
                        ? 'Tambah Pemasukan Otomatis'
                        : 'Tambah Pengeluaran Otomatis')
                    : (widget.isIncome
                        ? 'Edit Jadwal Pemasukan'
                        : 'Edit Jadwal Pengeluaran'),
                style: const TextStyle(
                  color: Color(0xFF1A1D26),
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 18),

              Text(
                widget.isIncome
                    ? 'Nama Pendapatan'
                    : 'Nama Tagihan / Pengeluaran',
                style: const TextStyle(
                  color: Color(0xFF1A1D26),
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _titleController,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: widget.isIncome
                      ? 'Contoh: Gaji Bulanan, Freelance Harian'
                      : 'Contoh: WiFi Bulanan, Kos, Kopi Harian',
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(
                      color: Colors.black.withValues(alpha: 0.06),
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(
                      color: Colors.black.withValues(alpha: 0.06),
                    ),
                  ),
                ),
                validator: (val) => (val == null || val.trim().isEmpty)
                    ? 'Nama jadwal wajib diisi'
                    : null,
              ),

              const SizedBox(height: 16),

              const Text(
                'Nominal Otomatis',
                style: TextStyle(
                  color: Color(0xFF1A1D26),
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  _ThousandsSeparatorFormatter(),
                ],
                style: TextStyle(
                  color: _themeColor,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
                decoration: InputDecoration(
                  prefixText: 'Rp ',
                  prefixStyle: TextStyle(
                    color: _themeColor,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                  hintText: '0',
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(
                      color: Colors.black.withValues(alpha: 0.06),
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(
                      color: Colors.black.withValues(alpha: 0.06),
                    ),
                  ),
                ),
                validator: (val) => (val == null || val.trim().isEmpty)
                    ? 'Masukkan nominal'
                    : null,
              ),

              const SizedBox(height: 16),

              const Text(
                'Frekuensi Jadwal',
                style: TextStyle(
                  color: Color(0xFF1A1D26),
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: AutoFrequency.values.map((freq) {
                  final bool isSelected = _frequency == freq;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _frequency = freq;
                            _scheduleDay = freq == AutoFrequency.monthly
                                ? (widget.isIncome ? 5 : 1)
                                : 1;
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 11),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? _themeColor
                                : const Color(0xFFF3F5F9),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            freq.label,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: isSelected
                                  ? Colors.white
                                  : const Color(0xFF6B7280),
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),

              if (_frequency == AutoFrequency.monthly) ...[
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Setiap Tanggal',
                      style: TextStyle(
                        color: Color(0xFF1A1D26),
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.black.withValues(alpha: 0.06),
                        ),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<int>(
                          value: _scheduleDay,
                          items: List.generate(31, (i) => i + 1)
                              .map(
                                (day) => DropdownMenuItem(
                                  value: day,
                                  child: Text(
                                    'Tanggal $day',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13.5,
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (val) {
                            if (val != null) setState(() => _scheduleDay = val);
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ] else if (_frequency == AutoFrequency.weekly) ...[
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Setiap Hari',
                      style: TextStyle(
                        color: Color(0xFF1A1D26),
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.black.withValues(alpha: 0.06),
                        ),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<int>(
                          value: _scheduleDay.clamp(1, 7),
                          items: const [
                            DropdownMenuItem(value: 1, child: Text('Senin')),
                            DropdownMenuItem(value: 2, child: Text('Selasa')),
                            DropdownMenuItem(value: 3, child: Text('Rabu')),
                            DropdownMenuItem(value: 4, child: Text('Kamis')),
                            DropdownMenuItem(value: 5, child: Text('Jumat')),
                            DropdownMenuItem(value: 6, child: Text('Sabtu')),
                            DropdownMenuItem(value: 7, child: Text('Minggu')),
                          ],
                          onChanged: (val) {
                            if (val != null) setState(() => _scheduleDay = val);
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ],

              const SizedBox(height: 16),

              const Text(
                'Kategori',
                style: TextStyle(
                  color: Color(0xFF1A1D26),
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: List.generate(_categories.length, (i) {
                  final cat = _categories[i];
                  final isSelected = _selectedCategoryIndex == i;
                  return ChoiceChip(
                    label: Text(cat.name),
                    selected: isSelected,
                    selectedColor: _themeColor.withValues(alpha: 0.14),
                    labelStyle: TextStyle(
                      color: isSelected
                          ? _themeColor
                          : const Color(0xFF1A1D26),
                      fontWeight: FontWeight.w700,
                      fontSize: 12.5,
                    ),
                    onSelected: (_) =>
                        setState(() => _selectedCategoryIndex = i),
                  );
                }),
              ),

              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _themeColor,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'Simpan Jadwal Otomatis',
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ThousandsSeparatorFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) return newValue;
    final digits = newValue.text.replaceAll('.', '');
    final formatted = digits.replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}