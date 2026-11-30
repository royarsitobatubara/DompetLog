import 'package:flutter/material.dart';

class DatePickerField extends StatelessWidget {
  final String formattedDate;
  final VoidCallback onTap;

  const DatePickerField({
    super.key,
    required this.formattedDate,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.black.withValues(alpha: 0.05),
          ),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.calendar_today_rounded,
              color: Color(0xFF437BF3),
              size: 20,
            ),
            const SizedBox(width: 12),
            Text(
              formattedDate,
              style: const TextStyle(
                color: Color(0xFF1A1D26),
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            const Icon(
              Icons.keyboard_arrow_down_rounded,
              color: Color(0xFF8E95A2),
            ),
          ],
        ),
      ),
    );
  }
}