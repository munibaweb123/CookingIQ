import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../widgets/dish_card.dart';
import '../../widgets/shimmer_loader.dart';

class AiResultsScreen extends ConsumerStatefulWidget {
  const AiResultsScreen({super.key});

  @override
  ConsumerState<AiResultsScreen> createState() => _AiResultsScreenState();
}

class _AiResultsScreenState extends ConsumerState<AiResultsScreen> {
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadResults();
  }

  Future<void> _loadResults() async {
    // Simulate network delay for AI processing
    await Future.delayed(const Duration(milliseconds: 1500));
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.mintBg,
      appBar: AppBar(
        title: const Text('Yeh ban sakta hai! ✨', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.textPrimary,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primaryGreen),
          onPressed: () => context.pop(),
        ),
      ),
      body: _isLoading ? _buildLoadingState() : _buildResults(),
    );
  }

  Widget _buildLoadingState() {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                const SizedBox(
                  width: 48,
                  height: 48,
                  child: CircularProgressIndicator(
                    color: AppColors.primaryGreen,
                    strokeWidth: 4,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Gemini AI recipes dhoond rahi hai...',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.textMuted,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
          const ShimmerDishCard(isMini: false),
          const ShimmerDishCard(isMini: false),
          const ShimmerDishCard(isMini: false),
        ],
      ),
    );
  }

  Widget _buildResults() {
    return ListView(
      padding: const EdgeInsets.only(bottom: 40),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
          child: Text(
            'Aapki pantry ke mutabiq behtareen recipes:',
            style: TextStyle(fontSize: 14, color: AppColors.textMuted),
          ),
        ),
        DishCard(
          isMini: false,
          dishName: 'Chicken Karahi',
          cuisine: 'Punjabi',
          rank: 1,
          feasibility: 0.9,
          availableIngredients: const ['Chicken', 'Tamatar', 'Dahi', 'Zeera'],
          missingIngredients: const ['Adrak', 'Hari Mirch'],
          cookTime: '45 min',
          spiceLevel: 'High',
          onPlanTap: () => context.push('/home/dish/1'),
        ),
        DishCard(
          isMini: false,
          dishName: 'Sindhi Biryani',
          cuisine: 'Sindhi',
          rank: 2,
          feasibility: 0.6,
          availableIngredients: const ['Chicken', 'Tamatar', 'Piyaz'],
          missingIngredients: const ['Biryani Masala', 'Dahi', 'Aloo'],
          cookTime: '60 min',
          spiceLevel: 'Medium',
          onPlanTap: () => context.push('/home/dish/2'),
        ),
        DishCard(
          isMini: false,
          dishName: 'Aloo Keema',
          cuisine: 'Classic',
          rank: 3,
          feasibility: 0.3,
          availableIngredients: const ['Aloo', 'Tamatar', 'Piyaz'],
          missingIngredients: const ['Keema', 'Lehsan', 'Adrak', 'Dhania Powder'],
          cookTime: '30 min',
          spiceLevel: 'Low',
          onPlanTap: () => context.push('/home/dish/3'),
        ),
      ],
    );
  }
}