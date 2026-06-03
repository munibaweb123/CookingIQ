import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import 'feasibility_bar.dart';
import 'ingredient_chip.dart';

class DishCard extends StatelessWidget {
  final bool isMini;
  final String dishName;
  final String cuisine;
  final int rank; // 1, 2, 3
  final double feasibility; // 0.0 to 1.0
  final List<String> availableIngredients;
  final List<String> missingIngredients;
  final String cookTime;
  final String spiceLevel;
  final VoidCallback onPlanTap;

  const DishCard({
    super.key,
    this.isMini = false,
    required this.dishName,
    this.cuisine = '',
    this.rank = 0,
    required this.feasibility,
    this.availableIngredients = const [],
    this.missingIngredients = const [],
    required this.cookTime,
    required this.spiceLevel,
    required this.onPlanTap,
  });

  Color _getRankColor() {
    if (rank == 1) return AppColors.saffronGold;
    if (rank == 2) return const Color(0xFFB0B0B0); // Silver
    if (rank == 3) return const Color(0xFFCD7F32); // Bronze
    return AppColors.primaryGreen;
  }

  @override
  Widget build(BuildContext context) {
    if (isMini) {
      return _buildMiniCard(context);
    }
    return _buildFullCard(context);
  }

  Widget _buildMiniCard(BuildContext context) {
    return Container(
      width: 180,
      margin: const EdgeInsets.only(right: 16),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            dishName,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          FeasibilityBar(percentage: feasibility, height: 4),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.schedule, size: 14, color: AppColors.textMuted),
              const SizedBox(width: 4),
              Text(cookTime, style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
              const Spacer(),
              const Icon(Icons.local_fire_department, size: 14, color: AppColors.textMuted),
              const SizedBox(width: 2),
              Text(spiceLevel, style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 36,
            child: ElevatedButton(
              onPressed: onPlanTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryGreen,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                padding: EdgeInsets.zero,
              ),
              child: const Text('Banao →', style: TextStyle(fontSize: 12)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFullCard(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (rank > 0)
                Container(
                  width: 24,
                  height: 24,
                  margin: const EdgeInsets.only(right: 12),
                  decoration: BoxDecoration(
                    color: _getRankColor(),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '#$rank',
                      style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              Expanded(
                child: Text(
                  dishName,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 18),
                ),
              ),
              if (cuisine.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.mintBg,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    cuisine,
                    style: const TextStyle(fontSize: 11, color: AppColors.primaryGreen, fontWeight: FontWeight.bold),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Feasibility Bar
          FeasibilityBar(percentage: feasibility),
          const SizedBox(height: 4),
          Text(
            '${(feasibility * 100).toInt()}% ingredients available',
            style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
          ),
          const SizedBox(height: 16),
          
          // Ingredients Chips
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              ...availableIngredients.map((ing) => IngredientChip(
                label: ing,
                category: IngredientCategory.vegetable, // default to green
                isAvailable: true,
              )),
              ...missingIngredients.map((ing) => IngredientChip(
                label: ing,
                isAvailable: false,
              )),
            ],
          ),
          const SizedBox(height: 16),
          
          // Footer Row
          Row(
            children: [
              const Icon(Icons.schedule, size: 16, color: AppColors.textMuted),
              const SizedBox(width: 4),
              Text(cookTime, style: const TextStyle(fontSize: 13, color: AppColors.textPrimary)),
              const SizedBox(width: 16),
              const Icon(Icons.local_fire_department, size: 16, color: AppColors.saffronGold),
              const SizedBox(width: 4),
              Text(spiceLevel, style: const TextStyle(fontSize: 13, color: AppColors.textPrimary)),
              
              const Spacer(),
              
              ElevatedButton(
                onPressed: onPlanTap,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.cardBg,
                  foregroundColor: AppColors.primaryGreen,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: const BorderSide(color: AppColors.primaryGreen),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                ),
                child: const Text('Plan banao →', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
