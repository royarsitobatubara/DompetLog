import 'package:dompetlog/presentation/widgets/profile_avatar_image.dart';
import 'package:flutter/material.dart';

class ProfileAvatarSection extends StatelessWidget {
  final String avatarPath;
  final bool isCustomPhoto;
  final String displayName;
  final VoidCallback onCameraTap;

  const ProfileAvatarSection({
    super.key,
    required this.avatarPath,
    required this.isCustomPhoto,
    required this.displayName,
    required this.onCameraTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Stack(
          alignment: Alignment.bottomRight,
          children: [
            Container(
              width: 108,
              height: 108,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                border: Border.all(
                  color: const Color(0xFF437BF3).withValues(alpha: 0.25),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF437BF3).withValues(alpha: 0.08),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: ClipOval(
                child: ProfileAvatarImage(
                  imagePath: avatarPath,
                  isCustomFile: isCustomPhoto,
                  size: 100,
                ),
              ),
            ),
            Material(
              color: const Color(0xFF437BF3),
              shape: const CircleBorder(),
              elevation: 2,
              child: InkWell(
                onTap: onCameraTap,
                customBorder: const CircleBorder(),
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2.5),
                  ),
                  child: const Icon(
                    Icons.camera_alt_rounded,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          displayName,
          style: const TextStyle(
            color: Color(0xFF1A1D26),
            fontSize: 21,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFF437BF3).withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Text(
            'Akun Lokal • Offline Ready',
            style: TextStyle(
              color: Color(0xFF437BF3),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}