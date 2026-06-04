import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../widgets/dish_card.dart';
import '../../widgets/shimmer_loader.dart';
import '../../../data/services/api_service.dart';
import '../../../providers/pantry_provider.dart';
import '../../../data/models/recommend_response.dart';

class AiResultsScreen extends ConsumerStatefulWidget {
  const AiResultsScreen({super.key});

  @override
  ConsumerState<AiResultsScreen> createState() => _AiResultsScreenState();
}

class _AiResultsScreenState extends ConsumerState<AiResultsScreen> {
  Future<RecommendResponse>? _recommendationsFuture;

  @override
  void initState() {
    super.initState();
    // Use Future.microtask to access ref safely after initState
    Future.microtask(() {
      final pantryItems = ref.read(pantryProvider);
      final ingredientNames = pantryItems.map((item) => item.name).toList();
      if (mounted) {
        setState(() {
          _recommendationsFuture = ApiService().getRecommendations(ingredientNames, 'ur');
        });
      }
    });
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
      body: FutureBuilder<RecommendResponse>(
        // Future builder is initially null until the microtask executes. We handle this in waiting state.
        future: _recommendationsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return _buildLoadingState();
          } else if (snapshot.hasError) {
            return Center(
              child: Text(
                'Error: ${snapshot.error}',
                style: const TextStyle(color: AppColors.chiliRed),
              ),
            );
          } else if (snapshot.hasData) {
            return _buildResults(snapshot.data!);
          } else {
             return _buildLoadingState();
          }
        },
      ),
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
                const Text(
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

  Widget _buildResults(RecommendResponse response) {
    final recommendations = response.recommendations;

    if (recommendations.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(20.0),
          child: Text(
            "Koi recipe nahi mili in ingredients ke sath. Kuch aur ingredients add karein!",
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textMuted, fontSize: 16),
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.only(bottom: 40),
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
          child: Text(
            'Aapki pantry ke mutabiq behtareen recipes:',
            style: TextStyle(fontSize: 14, color: AppColors.textMuted),
          ),
        ),
        ...recommendations.asMap().entries.map((entry) {
          final index = entry.key;
          final rec = entry.value;
          return DishCard(
            isMini: false,
            dishName: rec.name, // Use name instead of dish
            cuisine: rec.cuisine,
            rank: index + 1,
            feasibility: rec.feasibilityScore / 100.0,
            availableIngredients: rec.matchedIngredients,
            missingIngredients: rec.missingIngredients,
            cookTime: '${rec.cookingTimeMinutes} min',
            spiceLevel: rec.spiceLevel,
            onPlanTap: () {
              context.push('/home/dish/${rec.name}');
            },
          );
        }),
        Padding(
           padding: const EdgeInsets.all(20.0),
           child: Text(
             "AI Reasoning: \n${response.reasoningTrace.join('\n')}",
             style: const TextStyle(fontSize: 12, color: AppColors.textMuted, fontStyle: FontStyle.italic),
           )
        )
      ],
    );
  }
}