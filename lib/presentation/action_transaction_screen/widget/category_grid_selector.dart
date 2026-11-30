import 'package:dompetlog/data/model/category_data.dart';
import 'package:flutter/material.dart';

class CategoryGridSelector extends StatelessWidget {
  final List<CategoryOption> categories;
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  const CategoryGridSelector({
    super.key,
    required this.categories,
    required this.selectedIndex,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: categories.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: 12,
        crossAxisSpacing: 10,
        childAspectRatio: 0.86,
      ),
      itemBuilder: (context, index) {
        final cat = categories[index];
        final bool isSelected = selectedIndex == index;
        final Color catColor = Color(cat.colorHex);

        return GestureDetector(
          onTap: () => onSelect(index),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
            decoration: BoxDecoration(
              color: isSelected
                  ? catColor.withValues(alpha: 0.12)
                  : const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isSelected
                    ? catColor
                    : Colors.black.withValues(alpha: 0.04),
                width: isSelected ? 1.5 : 1,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  cat.iconPath,
                  width: 40,
                  height: 40,
                  cacheWidth: 96,
                  fit: BoxFit.contain,
                ),
                const SizedBox(height: 8),
                Text(
                  cat.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: isSelected
                        ? const Color(0xFF1A1D26)
                        : const Color(0xFF6B7280),
                    fontSize: 11.5,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}