import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../../core/constants/app_colors.dart';

class ShimmerLoader extends StatelessWidget {
  final double width;
  final double height;
  final double borderRadius;

  const ShimmerLoader({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius = 8.0,
  });

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.surfaceHigh,
      highlightColor: AppColors.surfaceLow,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
      ),
    );
  }
}

class ShimmerDishCard extends StatelessWidget {
  final bool isMini;
  const ShimmerDishCard({super.key, this.isMini = false});

  @override
  Widget build(BuildContext context) {
    if (isMini) {
      return Container(
        width: 180,
        margin: const EdgeInsets.only(right: 16),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ShimmerLoader(width: 140, height: 16),
            const SizedBox(height: 4),
            const ShimmerLoader(width: 100, height: 16),
            const SizedBox(height: 12),
            const ShimmerLoader(width: double.infinity, height: 4),
            const SizedBox(height: 12),
            Row(
              children: [
                const ShimmerLoader(width: 40, height: 12),
                const Spacer(),
                const ShimmerLoader(width: 40, height: 12),
              ],
            ),
            const SizedBox(height: 12),
            const ShimmerLoader(width: double.infinity, height: 36),
          ],
        ),
      );
    }
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const ShimmerLoader(width: 24, height: 24, borderRadius: 12),
              const SizedBox(width: 12),
              const Expanded(child: ShimmerLoader(width: double.infinity, height: 20)),
            ],
          ),
          const SizedBox(height: 16),
          const ShimmerLoader(width: double.infinity, height: 10),
          const SizedBox(height: 16),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: List.generate(4, (index) => const ShimmerLoader(width: 60, height: 30, borderRadius: 15)),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const ShimmerLoader(width: 60, height: 16),
              const SizedBox(width: 16),
              const ShimmerLoader(width: 60, height: 16),
              const Spacer(),
              const ShimmerLoader(width: 100, height: 36, borderRadius: 12),
            ],
          ),
        ],
      ),
    );
  }
}
