import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../widgets/dish_card.dart';
import '../../widgets/youtube_card.dart';
import '../../widgets/section_header.dart';
import '../../widgets/stat_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour >= 6 && hour < 12) {
      return "Subah Bakhair! 🌅";
    } else if (hour >= 12 && hour < 16) {
      return "Assalam o Alaikum! ☀️";
    } else if (hour >= 16 && hour < 20) {
      return "Shaam Bakhair! 🌆";
    } else {
      return "Khair Maqdam! 🌙";
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.mintBg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 100.0), // Space for bottom nav
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTopGreeting(context),
              _buildHeroCard(context),
              _buildStatsRow(),
              _buildAiSuggestions(context),
              _buildTrendingYouTube(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopGreeting(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _getGreeting(),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryGreen,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Muniba ki kitchen mein kya hai aaj?', // Hardcoded user for demo
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.saffronGold, width: 2),
              image: const DecorationImage(
                image: NetworkImage('https://i.pravatar.cc/150?img=5'), // Dummy avatar
                fit: BoxFit.cover,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroCard(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primaryGreen, Color(0xFF2D8653)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryGreen.withValues(alpha: 0.3),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '🍛 Kya pakayein aaj?',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Apne ingredients batao, AI bata degi',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () => context.go('/cook'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.saffronGold,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                    ),
                    child: const Text('Shuru karein →', style: TextStyle(fontWeight: FontWeight.w600)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 80,
            height: 80,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.1),
                  ),
                ),
                const Text('🍛', style: TextStyle(fontSize: 56)),
                const Positioned(top: 0, right: 0, child: Text('✨', style: TextStyle(fontSize: 16))),
                const Positioned(bottom: 10, left: 0, child: Text('✨', style: TextStyle(fontSize: 12))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: const [
          StatCard(icon: '🍳', value: '12', label: 'Pakaya'),
          StatCard(icon: '🌶', value: 'Tez', label: 'Pasand'),
          StatCard(icon: '⭐', value: '4.8', label: 'Rating'),
        ],
      ),
    );
  }

  Widget _buildAiSuggestions(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'AI Suggestions ✨',
          actionText: 'Sab dekhein →',
          onActionTap: () => context.go('/search'),
        ),
        SizedBox(
          height: 180,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            clipBehavior: Clip.none,
            children: [
              DishCard(
                isMini: true,
                dishName: 'Chicken Karahi',
                feasibility: 0.9,
                cookTime: '45 min',
                spiceLevel: 'High',
                onPlanTap: () => context.go('/home/dish/1'),
              ),
              DishCard(
                isMini: true,
                dishName: 'Sindhi Biryani',
                feasibility: 0.6,
                cookTime: '60 min',
                spiceLevel: 'Medium',
                onPlanTap: () => context.go('/home/dish/2'),
              ),
              DishCard(
                isMini: true,
                dishName: 'Aloo Keema',
                feasibility: 0.3,
                cookTime: '30 min',
                spiceLevel: 'Low',
                onPlanTap: () => context.go('/home/dish/3'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTrendingYouTube(BuildContext context) {
    void showVideoSnackbar() {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Video player coming soon!')),
      );
    }
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'YouTube se trending 📺',
          actionText: 'Sab dekhein →',
          onActionTap: () => context.go('/search'),
        ),
        SizedBox(
          height: 180,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            clipBehavior: Clip.none,
            children: [
              YouTubeCard(
                thumbnailUrl: 'https://i.ytimg.com/vi/V3n8P6X0R94/hqdefault.jpg',
                title: 'Restaurant Style Chicken Karahi Recipe',
                channelName: 'Food Fusion',
                duration: '8:45',
                views: '2.1M views',
                onTap: showVideoSnackbar,
              ),
              YouTubeCard(
                thumbnailUrl: 'https://i.ytimg.com/vi/XjB2l4N-V6w/hqdefault.jpg',
                title: 'Authentic Beef Biryani Banane ka Tarika',
                channelName: 'Kun Foods',
                duration: '12:30',
                views: '1.5M views',
                onTap: showVideoSnackbar,
              ),
              YouTubeCard(
                thumbnailUrl: 'https://i.ytimg.com/vi/K5X68R5_C1w/hqdefault.jpg',
                title: 'Quick & Easy Daal Mash Recipe',
                channelName: 'Baba Food RRC',
                duration: '6:15',
                views: '800K views',
                onTap: showVideoSnackbar,
              ),
            ],
          ),
        ),
      ],
    );
  }
}