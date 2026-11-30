import 'package:dompetlog/core/app_image.dart';

class CategoryOption {
  final String name;
  final String iconPath;
  final int colorHex;

  const CategoryOption({
    required this.name,
    required this.iconPath,
    required this.colorHex,
  });
}

class CategoryData {
  CategoryData._();

  static const List<CategoryOption> expenseCategories = [
    CategoryOption(name: 'Makanan', iconPath: AppImage.food, colorHex: 0xFFEE6C00),
    CategoryOption(name: 'Minuman', iconPath: AppImage.drink, colorHex: 0xFF8B5CF6),
    CategoryOption(name: 'Jajan', iconPath: AppImage.snack, colorHex: 0xFFF97316),
    CategoryOption(name: 'Transport', iconPath: AppImage.motorbike, colorHex: 0xFF437BF3),
    CategoryOption(name: 'Belanja', iconPath: AppImage.shopping, colorHex: 0xFFEC4899),
    CategoryOption(name: 'Token', iconPath: AppImage.electric, colorHex: 0xFFF59E0B),
    CategoryOption(name: 'Internet', iconPath: AppImage.wireless, colorHex: 0xFF4346E3),
    CategoryOption(name: 'Kesehatan', iconPath: AppImage.medicine, colorHex: 0xFFEF4444),
    CategoryOption(name: 'Edukasi', iconPath: AppImage.education, colorHex: 0xFF0EA5E9),
    CategoryOption(name: 'Hobi', iconPath: AppImage.hobby, colorHex: 0xFF10B981),
    CategoryOption(name: 'Hadiah', iconPath: AppImage.gift, colorHex: 0xFFD946EF),
    CategoryOption(name: 'Laundry', iconPath: AppImage.washing, colorHex: 0xFF06B6D4),
    CategoryOption(name: 'Perjalanan', iconPath: AppImage.map, colorHex: 0xFF14B8A6),
    CategoryOption(name: 'Servis', iconPath: AppImage.gear, colorHex: 0xFF64748B),
    CategoryOption(name: 'Lainnya', iconPath: AppImage.unkown, colorHex: 0xFF6B7280),
  ];

  static const List<CategoryOption> incomeCategories = [
    CategoryOption(name: 'Gaji', iconPath: AppImage.salary, colorHex: 0xFF16A34A),
    CategoryOption(name: 'Freelance', iconPath: AppImage.freelance, colorHex: 0xFF0EA5E9),
    CategoryOption(name: 'Penjualan', iconPath: AppImage.penjualan, colorHex: 0xFF437BF3),
    CategoryOption(name: 'Bonus', iconPath: AppImage.bonus, colorHex: 0xFFF59E0B),
    CategoryOption(name: 'Investasi', iconPath: AppImage.investasi, colorHex: 0xFF8B5CF6),
    CategoryOption(name: 'Refund', iconPath: AppImage.refund, colorHex: 0xFF14B8A6),
  ];
}