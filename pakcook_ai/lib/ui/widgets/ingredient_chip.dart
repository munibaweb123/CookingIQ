import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

enum IngredientCategory { protein, vegetable, spice, dairy, other }

class IngredientChip extends StatelessWidget {
  final String label;
  final IngredientCategory category;
  final bool isAvailable;
  final VoidCallback? onDelete;

  const IngredientChip({
    super.key,
    required this.label,
    this.category = IngredientCategory.other,
    this.isAvailable = true,
    this.onDelete,
  });

  Color _getCategoryColor() {
    switch (category) {
      case IngredientCategory.protein:
        return AppColors.chiliRed;
      case IngredientCategory.vegetable:
        return AppColors.primaryGreen;
      case IngredientCategory.spice:
        return AppColors.saffronGold;
      case IngredientCategory.dairy:
        return const Color(0xFF2196F3);
      case IngredientCategory.other:
      default:
        return const Color(0xFF9E9E9E);
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _getCategoryColor();

    if (!isAvailable) {
      // Missing ingredient style (red outlined)
      return Container(
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: AppColors.chiliRed),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$label ✗',
              style: const TextStyle(
                color: AppColors.chiliRed,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (onDelete != null) ...[
              const SizedBox(width: 4),
              GestureDetector(
                onTap: onDelete,
                child: const Icon(Icons.close, size: 16, color: AppColors.chiliRed),
              ),
            ]
          ],
        ),
      );
    }

    // Available ingredient style (colored fill)
    return Container(
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          if (onDelete != null) ...[
            const SizedBox(width: 6),
            GestureDetector(
              onTap: onDelete,
              child: const Icon(Icons.close, size: 16, color: Colors.white),
            ),
          ]
        ],
      ),
    );
  }
}
