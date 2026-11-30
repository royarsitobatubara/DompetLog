import 'dart:math' as math;
import 'package:dompetlog/core/app_color.dart';
import 'package:dompetlog/core/app_image.dart';
import 'package:dompetlog/data/app_preferences.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class StartingScreen extends StatefulWidget {
  const StartingScreen({super.key});

  @override
  State<StartingScreen> createState() => _StartingScreenState();
}

class _StartingScreenState extends State<StartingScreen> {
  final PageController _pageController = PageController();
  final TextEditingController _nameController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  static const Color _bgBlue = Color(0xFF437BF3);

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _nextPage() {
    _pageController.nextPage(
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _submitAndStart() async {
    if (!_formKey.currentState!.validate()) return;

    final String username = _nameController.text.trim();

    await AppPreferences.setUserName(username);
    await AppPreferences.setFirstLaunch(false);

    if (mounted) {
      context.go('/');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgBlue,
      body: SafeArea(
        child: PageView(
          controller: _pageController,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            _firstBuild(),
            _secondBuild(),
          ],
        ),
      ),
    );
  }

  Widget _firstBuild() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Spacer(flex: 1),

          Center(
            child: Image.asset(
              AppImage.wallet3D,
              width: 280,
              cacheWidth: 96,
              fit: BoxFit.contain,
            ),
          ),

          const Spacer(flex: 2),

          const Text(
            'Mengelola keuangan\njadi mudah',
            style: TextStyle(
              color: AppColor.white,
              fontSize: 32,
              fontWeight: FontWeight.w700,
              height: 1.2,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 14),

          Text(
            'Aplikasi dompet terbaik yang pernah ada; Anda bisa mencatat dan mengatur uang ke mana saja.',
            style: TextStyle(
              color: AppColor.white.withValues(alpha: 0.8),
              fontSize: 15,
              fontWeight: FontWeight.w400,
              height: 1.55,
            ),
          ),
          const SizedBox(height: 36),

          _CircularNextButton(
            progress: 0.5,
            onTap: _nextPage,
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _secondBuild() {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: constraints.maxHeight - 48,
            ),
            child: IntrinsicHeight(
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Tombol Kembali Minimalis
                    GestureDetector(
                      onTap: () {
                        _pageController.previousPage(
                          duration: const Duration(milliseconds: 450),
                          curve: Curves.easeOutCubic,
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Icon(
                          Icons.arrow_back_rounded,
                          color: AppColor.white.withValues(alpha: 0.9),
                          size: 26,
                        ),
                      ),
                    ),

                    const Spacer(flex: 1),

                    const Text(
                      'Siapa nama\npanggilanmu?',
                      style: TextStyle(
                        color: AppColor.white,
                        fontSize: 32,
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Nama ini akan tampil di beranda untuk menyapa dan mempersonalisasi catatan dompetmu.',
                      style: TextStyle(
                        color: AppColor.white.withValues(alpha: 0.8),
                        fontSize: 15,
                        fontWeight: FontWeight.w400,
                        height: 1.55,
                      ),
                    ),
                    const SizedBox(height: 36),

                    TextFormField(
                      controller: _nameController,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _submitAndStart(),
                      style: const TextStyle(
                        color: Color(0xFF1A1D26),
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Masukkan namamu...',
                        hintStyle: TextStyle(
                          color: const Color(0xFF1A1D26).withValues(alpha: 0.35),
                          fontWeight: FontWeight.w400,
                        ),
                        filled: true,
                        fillColor: AppColor.white,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 18,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18),
                          borderSide: BorderSide.none,
                        ),
                        errorStyle: const TextStyle(
                          color: Color(0xFFFFE082),
                          fontSize: 13,
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Nama tidak boleh kosong';
                        }
                        if (value.trim().length < 2) {
                          return 'Minimal 2 karakter';
                        }
                        return null;
                      },
                    ),

                    const Spacer(flex: 2),
                    const SizedBox(height: 24),

                    // Hanya Tombol "Mulai Sekarang"
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: _submitAndStart,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColor.white,
                          foregroundColor: _bgBlue,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        child: const Text(
                          'Mulai Sekarang',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CircularNextButton extends StatelessWidget {
  final double progress;
  final VoidCallback onTap;

  const _CircularNextButton({
    required this.progress,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 76,
        height: 76,
        child: CustomPaint(
          painter: _ArcProgressPainter(
            progress: progress,
            color: AppColor.white,
          ),
          child: Center(
            child: Container(
              width: 58,
              height: 58,
              decoration: const BoxDecoration(
                color: AppColor.white,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.arrow_forward_rounded,
                color: Color(0xFF437BF3),
                size: 26,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ArcProgressPainter extends CustomPainter {
  final double progress;
  final Color color;

  _ArcProgressPainter({
    required this.progress,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..strokeWidth = 2.6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final Rect rect = Rect.fromLTWH(2, 2, size.width - 4, size.height - 4);
    const double startAngle = -math.pi * 0.4;
    final double sweepAngle = -math.pi * 1.15 * progress;

    canvas.drawArc(rect, startAngle, sweepAngle, false, paint);
  }

  @override
  bool shouldRepaint(covariant _ArcProgressPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}