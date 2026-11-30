import 'package:flutter/material.dart';

class ProfileFormCard extends StatelessWidget {
  final TextEditingController controller;
  final bool isEditing;
  final ValueChanged<String>? onChanged;

  const ProfileFormCard({
    super.key,
    required this.controller,
    required this.isEditing,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: Colors.black.withValues(alpha: 0.05),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Username',
            style: TextStyle(
              color: Color(0xFF8E95A2),
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller,
            enabled: isEditing,
            textCapitalization: TextCapitalization.words,
            onChanged: onChanged,
            style: const TextStyle(
              color: Color(0xFF1A1D26),
              fontSize: 15.5,
              fontWeight: FontWeight.w700,
            ),
            decoration: InputDecoration(
              hintText: 'Masukkan nama panggilan',
              prefixIcon: const Icon(
                Icons.person_outline_rounded,
                color: Color(0xFF437BF3),
                size: 20,
              ),
              filled: true,
              fillColor: isEditing ? Colors.white : const Color(0xFFF1F4F9),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(
                  color: Colors.black.withValues(alpha: 0.06),
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(
                  color: const Color(0xFF437BF3).withValues(alpha: 0.4),
                ),
              ),
              disabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(
                  color: Colors.black.withValues(alpha: 0.04),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(
                  color: Color(0xFF437BF3),
                  width: 1.5,
                ),
              ),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Username tidak boleh kosong';
              }
              if (value.trim().length < 2) {
                return 'Minimal 2 karakter';
              }
              return null;
            },
          ),
        ],
      ),
    );
  }
}