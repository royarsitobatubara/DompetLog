import 'package:flutter/material.dart';

class NotificationSettingsCard extends StatelessWidget {
  final bool notifyWarning80;
  final bool notifyExceeded100;
  final ValueChanged<bool> onChanged80;
  final ValueChanged<bool> onChanged100;
  final VoidCallback onTestNotification;

  const NotificationSettingsCard({
    super.key,
    required this.notifyWarning80,
    required this.notifyExceeded100,
    required this.onChanged80,
    required this.onChanged100,
    required this.onTestNotification,
  });

  void _dismissKeyboard() {
    FocusManager.instance.primaryFocus?.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.black.withValues(alpha: 0.05),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: const Color(0xFFF59E0B).withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(
                  Icons.trending_up_rounded,
                  color: Color(0xFFD97706),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hampir Mencapai Batas (80%)',
                      style: TextStyle(
                        color: Color(0xFF1A1D26),
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Aktif langsung tanpa perlu simpan ulang',
                      style: TextStyle(
                        color: Color(0xFF8E95A2),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Switch.adaptive(
                value: notifyWarning80,
                activeTrackColor: const Color(0xFFF59E0B),
                onChanged: (value) {
                  _dismissKeyboard();
                  onChanged80(value);
                },
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Divider(
              height: 1,
              color: Colors.black.withValues(alpha: 0.05),
            ),
          ),
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: const Color(0xFFEF4444).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(
                  Icons.warning_amber_rounded,
                  color: Color(0xFFEF4444),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Melewati Batas Pengeluaran (100%+)',
                      style: TextStyle(
                        color: Color(0xFF1A1D26),
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Peringatan prioritas saat melebihi batas',
                      style: TextStyle(
                        color: Color(0xFF8E95A2),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Switch.adaptive(
                value: notifyExceeded100,
                activeTrackColor: const Color(0xFFEF4444),
                onChanged: (value) {
                  _dismissKeyboard();
                  onChanged100(value);
                },
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                _dismissKeyboard();
                onTestNotification();
              },
              icon: const Icon(
                Icons.notifications_active_outlined,
                size: 18,
              ),
              label: const Text(
                'Uji Notifikasi di Status Bar HP',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF437BF3),
                side: BorderSide(
                  color: const Color(0xFF437BF3).withValues(alpha: 0.35),
                ),
                padding: const EdgeInsets.symmetric(vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}