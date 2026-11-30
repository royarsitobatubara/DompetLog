import 'dart:io';
import 'package:dompetlog/core/app_image.dart';
import 'package:flutter/material.dart';

class ProfileAvatarImage extends StatelessWidget {
  final String imagePath;
  final bool isCustomFile;
  final double size;

  const ProfileAvatarImage({
    super.key,
    required this.imagePath,
    required this.isCustomFile,
    this.size = 48,
  });

  @override
  Widget build(BuildContext context) {
    if (isCustomFile) {
      final File file = File(imagePath);
      if (file.existsSync()) {
        return Image.file(
          file,
          width: size,
          height: size,
          fit: BoxFit.cover,
        );
      }
      // Fallback jika file di galeri sudah dihapus user
      return Image.asset(
        AppImage.profileDefault,
        width: size,
        height: size,
        cacheWidth: 96,
        fit: BoxFit.cover,
      );
    }

    return Image.asset(
      imagePath,
      width: size,
      height: size,
      fit: BoxFit.cover,
    );
  }
}