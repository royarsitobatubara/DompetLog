import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class SpendingAlertInfoBox extends StatelessWidget {
  const SpendingAlertInfoBox({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFF59E0B).withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.info_outline_rounded,
                color: Color(0xFFD97706),
                size: 18,
              ),
              SizedBox(width: 8),
              Text(
                'Aturan Peringatan Otomatis',
                style: TextStyle(
                  color: Color(0xFF92400E),
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            '• Mencapai 80%: Mengirim notifikasi "Pengeluaran hampir mencapai batas".\n'
            '• Mencapai 100%+: Mengirim notifikasi "Batas pengeluaran terlewati".',
            style: TextStyle(
              color: Color(0xFF78350F),
              fontSize: 12.5,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 10),
          GestureDetector(
            onTap: () => context.push('/notification'),
            child: const Text(
              'Atur atau nonaktifkan notifikasi di menu Notifikasi →',
              style: TextStyle(
                color: Color(0xFFD97706),
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}