import 'package:dompetlog/core/app_color.dart';
import 'package:dompetlog/data/app_preferences.dart';
import 'package:dompetlog/data/service/spending_limit_service.dart';
import 'package:dompetlog/presentation/limit_spending_screen/widget/spending_alert_info_box.dart';
import 'package:dompetlog/presentation/limit_spending_screen/widget/spending_period_selector.dart';
import 'package:dompetlog/presentation/limit_spending_screen/widget/spending_progress_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

class LimitSpendingScreen extends StatefulWidget {
  const LimitSpendingScreen({super.key});

  @override
  State<LimitSpendingScreen> createState() => _LimitSpendingScreenState();
}

class _LimitSpendingScreenState extends State<LimitSpendingScreen> {
  final TextEditingController _limitController = TextEditingController();

  bool _isEnabled = false;
  String _selectedPeriod = 'daily';
  SpendingLimitStatus? _status;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _limitController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final status = await SpendingLimitService.instance.getCurrentStatus();
    if (!mounted) return;
    setState(() {
      _isEnabled = status.isEnabled;
      _selectedPeriod = status.period;
      _status = status;
      if (status.limitAmount > 0) {
        _limitController.text = _formatThousands(status.limitAmount.toInt());
      }
      _isLoading = false;
    });
  }

  String _formatThousands(int value) {
    return value.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        );
  }

  Future<void> _saveSettings() async {
    final cleanDigits =
        _limitController.text.replaceAll(RegExp(r'[^0-9]'), '');
    final double amount = double.tryParse(cleanDigits) ?? 0.0;

    if (_isEnabled && amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Masukkan nominal batas pengeluaran terlebih dahulu'),
        ),
      );
      return;
    }

    await AppPreferences.setSpendingLimitEnabled(_isEnabled);
    await AppPreferences.setSpendingLimitPeriod(_selectedPeriod);
    await AppPreferences.setSpendingLimitAmount(amount);
    await AppPreferences.setLastAlertSignature('');

    final triggeredAlert =
        await SpendingLimitService.instance.evaluateAndRecordAlert();

    await _loadData();

    if (!mounted) return;

    if (triggeredAlert != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: triggeredAlert['type'] == 'exceeded'
              ? const Color(0xFFEF4444)
              : const Color(0xFFF59E0B),
          content: Text('${triggeredAlert['title']}: ${triggeredAlert['body']}'),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pengaturan batas pengeluaran berhasil disimpan'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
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
                      'Batasi Pengeluaran',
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
                    color: const Color(0xFFF59E0B).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      onTap: () => context.push('/notification'),
                      borderRadius: BorderRadius.circular(14),
                      child: const SizedBox(
                        width: 44,
                        height: 44,
                        child: Icon(
                          Icons.notifications_active_outlined,
                          color: Color(0xFFF59E0B),
                          size: 21,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Konten
            Expanded(
              child: _isLoading
                  ? const Center(
                      child:
                          CircularProgressIndicator(color: Color(0xFFF59E0B)),
                    )
                  : SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SpendingProgressCard(
                            isEnabled: _isEnabled,
                            selectedPeriod: _selectedPeriod,
                            status: _status,
                          ),
                          const SizedBox(height: 22),

                          // Switch Aktifkan Peringatan
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: Colors.black.withValues(alpha: 0.06),
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF59E0B)
                                        .withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    Icons.shield_outlined,
                                    color: Color(0xFFF59E0B),
                                    size: 21,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                const Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Aktifkan Peringatan Batas',
                                        style: TextStyle(
                                          color: Color(0xFF1A1D26),
                                          fontSize: 14.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      SizedBox(height: 2),
                                      Text(
                                        'Hanya pengingat, transaksi tetap bisa dicatat',
                                        style: TextStyle(
                                          color: Color(0xFF8E95A2),
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Switch.adaptive(
                                  value: _isEnabled,
                                  activeTrackColor: const Color(0xFFF59E0B),
                                  onChanged: (val) {
                                    setState(() => _isEnabled = val);
                                  },
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 22),

                          const Text(
                            'Periode Batas',
                            style: TextStyle(
                              color: Color(0xFF1A1D26),
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 10),
                          SpendingPeriodSelector(
                            selectedPeriod: _selectedPeriod,
                            onChanged: (val) {
                              setState(() => _selectedPeriod = val);
                            },
                          ),

                          const SizedBox(height: 22),

                          const Text(
                            'Nominal Maksimal Pengeluaran',
                            style: TextStyle(
                              color: Color(0xFF1A1D26),
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _limitController,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              _ThousandsSeparatorFormatter(),
                            ],
                            style: const TextStyle(
                              color: Color(0xFF1A1D26),
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                            decoration: InputDecoration(
                              prefixText: 'Rp ',
                              prefixStyle: const TextStyle(
                                color: Color(0xFF1A1D26),
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                              hintText: '80.000',
                              hintStyle: const TextStyle(
                                color: Color(0xFF8E95A2),
                                fontWeight: FontWeight.w500,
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
                                  color: Colors.black.withValues(alpha: 0.06),
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide(
                                  color: Colors.black.withValues(alpha: 0.06),
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: const BorderSide(
                                  color: Color(0xFFF59E0B),
                                  width: 1.5,
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 18),
                          const SpendingAlertInfoBox(),
                        ],
                      ),
                    ),
            ),

            // Tombol Simpan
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
                  onPressed: _saveSettings,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF59E0B),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'Simpan Pengaturan Batas',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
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

class _ThousandsSeparatorFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return newValue.copyWith(text: '');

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