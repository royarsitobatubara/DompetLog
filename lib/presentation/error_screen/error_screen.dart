import 'package:dompetlog/core/app_color.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ErrorScreen extends StatelessWidget {
  final String? errorMessage;

  static const String errorPict = 'assets/error_pict.webp';

  const ErrorScreen({
    super.key,
    this.errorMessage,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Gambar Kucing Gemoy
                Image.asset(
                  errorPict,
                  width: 180,
                  height: 180,
                  fit: BoxFit.contain,
                ),
                const SizedBox(height: 16),

                // Badge Status Santai
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF437BF3).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'LAGI DIMASAK 🍳',
                    style: TextStyle(
                      color: Color(0xFF437BF3),
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.0,
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Judul Utama
                const Text(
                  'Eits, sabar dulu bestie!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF1A1D26),
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 10),

                // Deskripsi Bahasa Anak Muda
                Text(
                  errorMessage ??
                      'Mohon maaf, fitur ini lagi dikembangin sama Developer biar makin kece. Tungguin ya, bentar lagi kelar kok! 🚀',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFF8E95A2),
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    height: 1.55,
                  ),
                ),
                const SizedBox(height: 32),

                // Tombol Balik ke Beranda
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () {
                      if (context.canPop()) {
                        context.pop();
                      } else {
                        context.go('/home');
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF437BF3),
                      foregroundColor: AppColor.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Text(
                      'Balik ke Beranda dulu yuk',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}