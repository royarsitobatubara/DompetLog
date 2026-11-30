import 'package:dompetlog/presentation/widgets/profile_avatar_image.dart';
import 'package:flutter/material.dart';

class AvatarPickerBottomSheet extends StatelessWidget {
  final List<String> avatarOptions;
  final String selectedAvatar;
  final bool isCustomPhoto;
  final ValueChanged<String> onSelectAvatar;
  final VoidCallback onPickFromGallery;

  const AvatarPickerBottomSheet({
    super.key,
    required this.avatarOptions,
    required this.selectedAvatar,
    required this.isCustomPhoto,
    required this.onSelectAvatar,
    required this.onPickFromGallery,
  });

  static Future<void> show({
    required BuildContext context,
    required List<String> avatarOptions,
    required String selectedAvatar,
    required bool isCustomPhoto,
    required ValueChanged<String> onSelectAvatar,
    required VoidCallback onPickFromGallery,
  }) {
    return showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => AvatarPickerBottomSheet(
        avatarOptions: avatarOptions,
        selectedAvatar: selectedAvatar,
        isCustomPhoto: isCustomPhoto,
        onSelectAvatar: onSelectAvatar,
        onPickFromGallery: onPickFromGallery,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 14, 24, 24),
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
            const SizedBox(height: 20),
            const Text(
              'Ubah Foto Profil',
              style: TextStyle(
                color: Color(0xFF1A1D26),
                fontSize: 18,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Pilih avatar dari aplikasi atau ambil foto dari galeri.',
              style: TextStyle(
                color: Color(0xFF8E95A2),
                fontSize: 13.5,
              ),
            ),
            const SizedBox(height: 20),

            // Opsi 1: Avatar Bawaan Aplikasi (profileDefault + photo1..photo4)
            const Text(
              'Avatar Aplikasi',
              style: TextStyle(
                color: Color(0xFF1A1D26),
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: avatarOptions.map((avatarPath) {
                final bool isSelected =
                    !isCustomPhoto && selectedAvatar == avatarPath;
                return GestureDetector(
                  onTap: () {
                    onSelectAvatar(avatarPath);
                    Navigator.of(context).pop();
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 56,
                    height: 56,
                    padding: const EdgeInsets.all(2.5),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected
                            ? const Color(0xFF437BF3)
                            : Colors.black.withValues(alpha: 0.08),
                        width: isSelected ? 2.5 : 1,
                      ),
                    ),
                    child: ClipOval(
                      child: ProfileAvatarImage(
                        imagePath: avatarPath,
                        isCustomFile: false,
                        size: 52,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 24),

            // Opsi 2: Ambil dari Galeri HP
            SizedBox(
              width: double.infinity,
              height: 50,
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.of(context).pop();
                  onPickFromGallery();
                },
                icon: const Icon(
                  Icons.photo_library_outlined,
                  size: 20,
                  color: Color(0xFF437BF3),
                ),
                label: const Text(
                  'Pilih dari Galeri',
                  style: TextStyle(
                    color: Color(0xFF1A1D26),
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(
                    color: Colors.black.withValues(alpha: 0.08),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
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