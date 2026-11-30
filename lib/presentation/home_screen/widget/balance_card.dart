import 'package:dompetlog/core/app_color.dart';
import 'package:dompetlog/data/app_preferences.dart';
import 'package:flutter/material.dart';

class BalanceCard extends StatefulWidget {
  final String balance;
  final String cardNumber;
  final String expiryDate;
  final String cardBrand;
  final VoidCallback? onTap;

  const BalanceCard({
    super.key,
    required this.balance,
    this.cardNumber = '4630  2234  6189  1065',
    this.expiryDate = '11/26',
    this.cardBrand = 'VISA',
    this.onTap,
  });

  @override
  State<BalanceCard> createState() => _BalanceCardState();
}

class _BalanceCardState extends State<BalanceCard> {
  late bool _isHidden;

  @override
  void initState() {
    super.initState();
    // Ambil status terakhir dari SharedPreferences (default: false)
    _isHidden = AppPreferences.hideBalance;
  }

  Future<void> _toggleVisibility() async {
    setState(() {
      _isHidden = !_isHidden;
    });
    // Simpan preferensi terbaru ke SharedPreferences
    await AppPreferences.setHideBalance(_isHidden);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        width: double.infinity,
        height: 196,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF4A80F5),
              Color(0xFF3E6CE3),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF437BF3).withValues(alpha: 0.28),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            children: [
              // Dekorasi lengkungan halus di kanan atas
              Positioned(
                top: -45,
                right: -35,
                child: Container(
                  width: 190,
                  height: 190,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColor.white.withValues(alpha: 0.06),
                  ),
                ),
              ),
              // Dekorasi lengkungan halus di kiri bawah
              Positioned(
                bottom: -75,
                left: -25,
                child: Container(
                  width: 210,
                  height: 210,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.black.withValues(alpha: 0.05),
                  ),
                ),
              ),

              // Konten Utama Kartu
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Baris Atas: Label "Your Balance" & Logo VISA
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Penyimpanan Anda',
                          style: TextStyle(
                            color: AppColor.white.withValues(alpha: 0.85),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 0.2,
                          ),
                        ),
                        Text(
                          widget.cardBrand,
                          style: const TextStyle(
                            color: AppColor.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            fontStyle: FontStyle.italic,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),

                    // Bagian Tengah: Nominal Saldo + Tombol Eye Toggle
                    Row(
                      children: [
                        Flexible(
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 200),
                            child: Text(
                              _isHidden ? 'Rp ••••••••' : widget.balance,
                              key: ValueKey<bool>(_isHidden),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColor.white,
                                fontSize: 32,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.5,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Material(
                          color: AppColor.white.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(10),
                          child: InkWell(
                            onTap: _toggleVisibility,
                            borderRadius: BorderRadius.circular(10),
                            child: Padding(
                              padding: const EdgeInsets.all(7),
                              child: Icon(
                                _isHidden
                                    ? Icons.visibility_off_rounded
                                    : Icons.visibility_rounded,
                                color: AppColor.white,
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    // Baris Bawah: Nomor Kartu & Tanggal Kadaluarsa
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _isHidden
                              ? '••••  ••••  ••••  ${widget.cardNumber.trim().split(' ').last}'
                              : widget.cardNumber,
                          style: TextStyle(
                            color: AppColor.white.withValues(alpha: 0.9),
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 1.2,
                          ),
                        ),
                        Text(
                          widget.expiryDate,
                          style: TextStyle(
                            color: AppColor.white.withValues(alpha: 0.9),
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}