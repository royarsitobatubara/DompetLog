import 'package:flutter/material.dart';

class DrawerMenuItem {
  final String title;
  final IconData icon;
  final String route;
  final Color iconColor;
  final String? section; // Opsional: untuk mengelompokkan menu

  const DrawerMenuItem({
    required this.title,
    required this.icon,
    required this.route,
    this.iconColor = const Color(0xFF437BF3),
    this.section,
  });
}