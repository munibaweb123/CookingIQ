import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';

class DishDetailScreen extends StatefulWidget {
  const DishDetailScreen({super.key});

  @override
  State<DishDetailScreen> createState() => _DishDetailScreenState();
}

class _DishDetailScreenState extends State<DishDetailScreen> {
  bool _isSpiceGuideExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.mintBg,
      appBar: AppBar(
        backgroundColor: AppColors.mintBg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primaryGreen),
          onPressed: () => context.pop(),
        ),
        titleSpacing: 0,
        title: Text(
          'PakCook AI',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: AppColors.primaryGreen,
                fontWeight: FontWeight.bold,
              ),
        ),
        actions: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.primaryGreen.withValues(alpha: 0.3), width: 2),
              image: const DecorationImage(
                image: NetworkImage(
                    'https://lh3.googleusercontent.com/aida-public/AB6AXuAYdg7V3WHPd8jLWg35VhQkUIM272HztD6LwZ6-Ee-09zguNgvGzWxXIHQizQfzHJB0vt1nGDoDkgeRJ9EL1pHUByT4oCeG8ZM7lXlH56dWJ2HHOQEXqDyCsjEDQaUVGBORBED3EM6obTZNTNWNmiw25QmEQm49XxQpTJbx293oDZx9osEiTR1gFLavHjllEUqIsOqx_uoufBeSqP7qTxpfUjcGzFLdPay8nhazw9EATzPINlV8GA4lCg92R3NhlI94sSfQSg1clIU'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            color: AppColors.primaryGreen,
            onPressed: () {},
          ),
        ],
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 120.0), // Space for sticky footer
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeroSection(context),
                const SizedBox(height: 24),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildProTipCard(context),
                      const SizedBox(height: 24),
                      _buildSpiceGuide(context),
                      const SizedBox(height: 24),
                      _buildCookingSteps(context),
                      const SizedBox(height: 24),
                      _buildMissingIngredients(context),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Sticky Footer Actions
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.mintBg.withValues(alpha: 0.0),
                    AppColors.mintBg,
                    AppColors.mintBg,
                  ],
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        context.push('/cooking-mode');
                      },
                      icon: const Icon(Icons.restaurant, color: Colors.white),
                      label: const Text('Cooking mode', style: TextStyle(fontSize: 16)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryGreen,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        elevation: 8,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.list_alt, color: AppColors.primaryGreen),
                      label: const Text('Shopping list', style: TextStyle(fontSize: 16)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.primaryGreen,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: const BorderSide(color: AppColors.primaryGreen, width: 2),
                        ),
                        elevation: 8,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroSection(BuildContext context) {
    return SizedBox(
      height: 300,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            'https://lh3.googleusercontent.com/aida-public/AB6AXuBqNwesLykqE-TRoJcVOLtFggdfqJxHwcUj5xqWjjALfuGR8eF3P5Cy5DQG4943gyjrrf8k0VR_ikKAwDkvhKkSs89VoE2Og9DRkUkLUtkliOxwJa_YlZ6Iy8RJwMv77SnVGUe4koX-IULmaeJthqLGzUwWkjRTAix1ITLQhLKtca3I3Evgxj-S7BwjF6Pvw91II713f8smR6ZDmtN84y6ZFsTw3Ez3ew6v0J_iqL1UT40IFhYmmElkYfi4VMOa7qf-hC9oc_FrmhI',
            fit: BoxFit.cover,
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.black.withValues(alpha: 0.8),
                ],
              ),
            ),
          ),
          Positioned(
            bottom: 20,
            left: 20,
            right: 20,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Authentic Chicken Karahi',
                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                        color: Colors.white,
                        fontSize: 28,
                      ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _buildHeroPill(Icons.schedule, '45 min', AppColors.primaryGreen, Colors.white),
                    _buildHeroPill(Icons.local_fire_department, 'Spice: High', AppColors.secondaryContainer, Colors.white),
                    _buildHeroPill(Icons.public, 'Punjabi', Colors.white, AppColors.primaryGreen),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroPill(IconData icon, String text, Color bgColor, Color textColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: textColor),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              color: textColor,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProTipCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.secondaryContainer, width: 2),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryGreen.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('👨‍🍳', style: TextStyle(fontSize: 24)),
              const SizedBox(width: 8),
              Text(
                'Pro Tip',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: const Color(0xFF815500), // secondary text
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Bhuna hua masala delivers the richest flavor. Don\'t rush the onion browning process!',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppColors.textVariant,
                  height: 1.5,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildSpiceGuide(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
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
          GestureDetector(
            onTap: () {
              setState(() {
                _isSpiceGuideExpanded = !_isSpiceGuideExpanded;
              });
            },
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surfaceLow,
                borderRadius: BorderRadius.vertical(
                  top: const Radius.circular(16),
                  bottom: Radius.circular(_isSpiceGuideExpanded ? 0 : 16),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.kitchen, color: AppColors.primaryGreen),
                      const SizedBox(width: 8),
                      Text(
                        'Masalon ki miqdar',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: AppColors.primaryGreen,
                            ),
                      ),
                    ],
                  ),
                  Icon(
                    _isSpiceGuideExpanded ? Icons.expand_less : Icons.expand_more,
                    color: AppColors.textVariant,
                  ),
                ],
              ),
            ),
          ),
          if (_isSpiceGuideExpanded)
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Spice Name', style: Theme.of(context).textTheme.labelLarge?.copyWith(color: AppColors.textVariant)),
                      Text('Amount', style: Theme.of(context).textTheme.labelLarge?.copyWith(color: AppColors.textVariant)),
                    ],
                  ),
                  const Divider(),
                  _buildSpiceRow('Haldi (Turmeric)', '1 tsp'),
                  const Divider(),
                  _buildSpiceRow('Lal Mirch (Red Chili)', '2 tsp'),
                  const Divider(),
                  _buildSpiceRow('Garam Masala', '0.5 tsp'),
                  const Divider(),
                  _buildSpiceRow('Sukha Dhania', '1.5 tsp'),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSpiceRow(String name, String amount) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(name, style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: AppColors.textDark)),
          Text(amount, style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold, color: AppColors.textDark)),
        ],
      ),
    );
  }

  Widget _buildCookingSteps(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Cooking Steps',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: AppColors.textDark,
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 16),
        _buildStepItem(1, 'Saute onions in heavy-bottomed karahi until golden brown. Ensure consistent heat.'),
        const SizedBox(height: 12),
        _buildStepItem(2, 'Add ginger-garlic paste and stir for 2 minutes until the raw smell disappears.'),
        const SizedBox(height: 12),
        _buildStepItem(3, 'Introduce chicken pieces and sear on high heat until the color changes to white.'),
      ],
    );
  }

  Widget _buildStepItem(int number, String text) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: const Border(left: BorderSide(color: AppColors.primaryGreen, width: 4)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryGreen.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
              color: AppColors.secondaryContainer,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '$number',
                style: const TextStyle(
                  color: AppColors.onSecondaryContainer,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppColors.textVariant,
                    height: 1.5,
                  ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMissingIngredients(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.errorRed.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.errorRed.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.shopping_cart_checkout, color: AppColors.errorRed),
              const SizedBox(width: 8),
              Text(
                'Missing Ingredients',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppColors.errorRed,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildMissingItem('Coriander', 'Sub: Parsley', 'Rs. 30', 'NEAR SHOP'),
          const SizedBox(height: 8),
          _buildMissingItem('Tomatoes (2)', 'Sub: Puree', 'Rs. 60', 'QUICK MART'),
        ],
      ),
    );
  }

  Widget _buildMissingItem(String name, String sub, String price, String location) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
              Text(sub, style: TextStyle(fontSize: 12, color: AppColors.textVariant, fontStyle: FontStyle.italic)),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(price, style: const TextStyle(color: AppColors.primaryGreen, fontWeight: FontWeight.bold)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.surfaceLow,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(location, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textVariant)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
