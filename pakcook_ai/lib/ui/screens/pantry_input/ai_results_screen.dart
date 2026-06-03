import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';

class AiResultsScreen extends StatelessWidget {
  const AiResultsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.mintBg,
      appBar: AppBar(
        backgroundColor: AppColors.mintBg,
        elevation: 0,
        titleSpacing: 0,
        title: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              margin: const EdgeInsets.only(left: 16),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.primaryContainer, width: 2),
                image: const DecorationImage(
                  image: NetworkImage(
                      'https://lh3.googleusercontent.com/aida-public/AB6AXuB5hnhwRcA4jkRGDMNNTrbtuR1l2fG5uLjPglEsPzvHXGsw7llUWpRt56gA7kvnNRGShC9rtVaXsHnSPhnX6V5Te0b04bR0PjZC18hrhS6PNo4idhzRGacFEe45jQ136KaXsfFRXS105Rv-z7tqpvnbTHA2ye7FxxoRSpI6CE90IXegwaalkZsCYWuEttfxxMTme6D13AT6pswCfWDDh3kqbYYuQNlzR1Rp6B1rK3bDZ69ICNi5SxMvd8QBl1mfKXXZ5W0No0ZjMAs'),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'PakCook AI',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: AppColors.primaryGreen,
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            color: AppColors.textVariant,
            onPressed: () {},
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(
          left: 20.0,
          right: 20.0,
          top: 16.0,
          bottom: 120.0,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Yeh dishes ban sakti hain! 🍛',
              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                    color: AppColors.primaryGreen,
                    fontSize: 28,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Based on the ingredients you have at home.',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppColors.textVariant,
                  ),
            ),
            const SizedBox(height: 24),
            _buildDishCard(
              context,
              title: 'Mutton Karahi',
              category: 'Punjabi',
              readyPercent: 92,
              imageUrl:
                  'https://lh3.googleusercontent.com/aida-public/AB6AXuAoAKnDUZ0puTZN0VDhsnyOLpfXWKCEfOdeqcB-uHq6VnyrB0FNuIYw0lk8QzRgfoGB-kw_qeFCe-LALT9OmatOmER8dUJ2JrlARn0IhMHfs_jonK1qsmZHZGsmEE5MsoBZ_mvtUzbWK2TjRsjYKo-dzDpWef-TQznCtUxz5p8GtnpysyuHK7kBb64QNmnS0hTDsZWXi8MMwNiQSGkCCwdMMgObaPNC5HBsvhkzNl5Cowf199NiSNtSjCjqLxkdeLhD37DABXxmlNE',
              availableItems: ['Mutton', 'Ginger', 'Tomatoes'],
              missingItems: ['Coriander'],
              time: '45 min',
              heat: 'High',
            ),
            const SizedBox(height: 16),
            _buildDishCard(
              context,
              title: 'Sindhi Biryani',
              category: 'Sindhi',
              readyPercent: 78,
              imageUrl:
                  'https://lh3.googleusercontent.com/aida-public/AB6AXuCpIqNg68Ets9ERjWJ7x1RLq1konOjavBnveNnfP-bXpqWXqMR7kiFbTJtbhgyUnd1qSHvkQRaBGzvBYqRTGRsbP9tJvF2d61HYY-EheebuQ7xPp2bWtNx0nA_rqowT9LkSCRB2VTkOVXBlSj9UgLWGPVWqK0-QtErs7qd36eeNuMDe13q2RKyUqqerhzJllraYhRP8oO6TbYRj1Tauw7m34GAUJWq2aXxZ3QWPCJ8nSgWNKCUxmnTMzVmdNlyT2ZshKuh3WJ-IEtA',
              availableItems: ['Rice', 'Onions'],
              missingItems: ['Yogurt', 'Saffron'],
              time: '60 min',
              heat: 'Medium',
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        backgroundColor: AppColors.secondaryContainer,
        child: const Icon(Icons.psychology, color: AppColors.onSecondaryContainer, size: 28),
      ),
    );
  }

  Widget _buildDishCard(
    BuildContext context, {
    required String title,
    required String category,
    required int readyPercent,
    required String imageUrl,
    required List<String> availableItems,
    required List<String> missingItems,
    required String time,
    required String heat,
  }) {
    return GestureDetector(
      onTap: () {
        // Navigate to dish detail. Let's assume the router has /home/dish/:id
        context.push('/home/dish/1');
      },
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceLowest,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.primaryGreen.withValues(alpha: 0.05)),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryGreen.withValues(alpha: 0.08),
              blurRadius: 20,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            // Image Section
            SizedBox(
              height: 160,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                    child: Image.network(imageUrl, fit: BoxFit.cover),
                  ),
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.9),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.primaryGreen.withValues(alpha: 0.1)),
                      ),
                      child: Text(
                        '$readyPercent% Ready',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              color: AppColors.primaryGreen,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Details Section
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: AppColors.primaryGreen,
                            ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          border: Border.all(color: AppColors.surfaceHigh),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          category,
                          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                color: AppColors.textVariant,
                              ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Progress Bar
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Ingredients feasibility',
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: AppColors.primaryContainer,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      Text(
                        '$readyPercent% available',
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: AppColors.primaryContainer,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Container(
                    height: 10,
                    decoration: BoxDecoration(
                      color: AppColors.primaryGreen.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: readyPercent / 100,
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.primaryContainer,
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Ingredients Chips
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ...availableItems.map((item) => _buildIngredientChip(item, true)),
                      ...missingItems.map((item) => _buildIngredientChip(item, false)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Divider(color: AppColors.surfaceHigh),
                  const SizedBox(height: 8),
                  // Footer Meta
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.schedule, size: 18, color: AppColors.textVariant),
                          const SizedBox(width: 4),
                          Text(time, style: Theme.of(context).textTheme.labelLarge?.copyWith(color: AppColors.textVariant)),
                          const SizedBox(width: 16),
                          const Icon(Icons.local_fire_department, size: 18, color: AppColors.secondaryContainer),
                          const SizedBox(width: 4),
                          Text(heat, style: Theme.of(context).textTheme.labelLarge?.copyWith(color: AppColors.textVariant)),
                        ],
                      ),
                      Row(
                        children: [
                          Text(
                            'Plan banao',
                            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                  color: AppColors.primaryGreen,
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.arrow_forward, size: 18, color: AppColors.primaryGreen),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIngredientChip(String text, bool isAvailable) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isAvailable ? AppColors.primaryGreen.withValues(alpha: 0.05) : AppColors.errorRed.withValues(alpha: 0.05),
        border: Border.all(
          color: isAvailable ? AppColors.primaryGreen : AppColors.errorRed,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isAvailable ? Icons.check_circle : Icons.cancel,
            size: 14,
            color: isAvailable ? AppColors.primaryGreen : AppColors.errorRed,
          ),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: isAvailable ? AppColors.primaryGreen : AppColors.errorRed,
            ),
          ),
        ],
      ),
    );
  }
}
