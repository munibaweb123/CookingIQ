import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/constants/app_colors.dart';
import '../../widgets/feasibility_bar.dart';
import '../../widgets/ingredient_chip.dart';
import '../../widgets/step_tile.dart';
import '../../widgets/youtube_card.dart';
import '../../../data/services/api_service.dart';
import '../../../data/models/search_response.dart';

class DishDetailScreen extends ConsumerStatefulWidget {
  final String? id;
  const DishDetailScreen({super.key, this.id});

  @override
  ConsumerState<DishDetailScreen> createState() => _DishDetailScreenState();
}

class _DishDetailScreenState extends ConsumerState<DishDetailScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Mock data for the UI
    final dishName = widget.id ?? 'Chicken Karahi';
    const cuisine = 'Punjabi';
    const feasibility = 0.85;
    const missingIngredients = ['Adrak', 'Hari Mirch'];
    const availableIngredients = ['Chicken', 'Tamatar', 'Dahi', 'Zeera', 'Namak', 'Lal Mirch'];
    const cookTime = '45 min';
    const spiceLevel = 'High';
    const yieldAmount = '4 persons';

    return Scaffold(
      backgroundColor: AppColors.mintBg,
      body: CustomScrollView(
        slivers: [
          _buildSliverAppBar(context, dishName),
          SliverToBoxAdapter(
            child: Container(
              decoration: const BoxDecoration(
                color: AppColors.mintBg,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(dishName, cuisine, cookTime, spiceLevel, yieldAmount),
                  _buildFeasibilitySection(feasibility),
                  _buildMissingIngredients(missingIngredients),
                  _buildAvailableIngredients(availableIngredients),
                  const SizedBox(height: 16),
                  _buildTabs(),
                  _buildTabContent(),
                  const SizedBox(height: 100), // Padding for bottom CTA
                ],
              ),
            ),
          ),
        ],
      ),
      bottomSheet: _buildBottomCTA(context),
    );
  }

  Widget _buildSliverAppBar(BuildContext context, String title) {
    return SliverAppBar(
      expandedHeight: 250,
      pinned: true,
      backgroundColor: AppColors.primaryGreen,
      leading: Container(
        margin: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.4),
          shape: BoxShape.circle,
        ),
        child: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
          onPressed: () => context.pop(),
        ),
      ),
      actions: [
        Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.4),
            shape: BoxShape.circle,
          ),
          child: IconButton(
            icon: const Icon(Icons.favorite_border, color: Colors.white, size: 20),
            onPressed: () {},
          ),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold, shadows: [
            Shadow(color: Colors.black45, blurRadius: 4, offset: Offset(0, 2))
          ]),
        ),
        background: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              'https://lh3.googleusercontent.com/aida-public/AB6AXuCon2r2hRRAfyzyhl6K0RIIDyc6HEKeGoToITROHw16E8R8uf96fuo69Igj86GIuprdPLGqsGb7dHFEnELAlj1Cjo-UefI8ChZH5z50zXtt71j0zh5Ak0uFkRG5E-GBu1BUUg3-Au9kWW-KzTLHKAewXY-PoojGaLOevobMgEUxXDX8vvqXsoh1JERnjpwXIdDIKzXHUq8ID4kYI2Us9IJVOmzOJT_4Hf64crdj3M5mnehjz9uYNixUoKXMzdO_wqUQfNgxVx8YWFs', // Karahi image
              fit: BoxFit.cover,
            ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.7),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(String title, String cuisine, String time, String spice, String yieldAmount) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primaryGreen.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  cuisine,
                  style: const TextStyle(color: AppColors.primaryGreen, fontWeight: FontWeight.bold, fontSize: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStatIcon(Icons.schedule, time),
              _buildStatIcon(Icons.local_fire_department, spice, color: AppColors.saffronGold),
              _buildStatIcon(Icons.group, yieldAmount),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatIcon(IconData icon, String label, {Color color = AppColors.textMuted}) {
    return Row(
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
      ],
    );
  }

  Widget _buildFeasibilitySection(double feasibility) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Ingredients Match', style: TextStyle(fontWeight: FontWeight.bold)),
              Text('${(feasibility * 100).toInt()}%', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryGreen)),
            ],
          ),
          const SizedBox(height: 8),
          FeasibilityBar(percentage: feasibility),
        ],
      ),
    );
  }

  Widget _buildMissingIngredients(List<String> missing) {
    if (missing.isEmpty) return const SizedBox.shrink();
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.chiliRed.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.chiliRed.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Missing Ingredients ⚠️', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.chiliRed)),
              TextButton(
                onPressed: () {},
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.chiliRed,
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(0, 0),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text('🛒 Add to cart'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: missing.map((ing) => IngredientChip(label: ing, isAvailable: false)).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildAvailableIngredients(List<String> available) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Available in Pantry ✅', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: available.map((ing) => IngredientChip(
              label: ing, 
              isAvailable: true,
              category: IngredientCategory.vegetable, // default to green for demo
            )).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildTabs() {
    return TabBar(
      controller: _tabController,
      labelColor: AppColors.primaryGreen,
      unselectedLabelColor: AppColors.textMuted,
      indicatorColor: AppColors.primaryGreen,
      tabs: const [
        Tab(text: 'Step-by-step'),
        Tab(text: 'Video'),
      ],
    );
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not launch URL')),
        );
      }
    }
  }

  String _formatDuration(String isoDuration) {
    final match = RegExp(r'PT(?:(\d+)H)?(?:(\d+)M)?(?:(\d+)S)?').firstMatch(isoDuration);
    if (match != null) {
      final h = match.group(1) ?? '0';
      final m = match.group(2) ?? '0';
      final s = match.group(3) ?? '0';
      
      int hours = int.parse(h);
      int minutes = int.parse(m);
      int seconds = int.parse(s);
      
      if (hours > 0) {
        return '$hours:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
      } else {
        return '$minutes:${seconds.toString().padLeft(2, '0')}';
      }
    }
    return isoDuration;
  }

  String _formatViews(String viewCountStr) {
    final views = int.tryParse(viewCountStr);
    if (views == null) return viewCountStr;
    if (views >= 1000000) {
      return '${(views / 1000000).toStringAsFixed(1)}M views';
    } else if (views >= 1000) {
      return '${(views / 1000).toStringAsFixed(1)}K views';
    }
    return '$views views';
  }

  Widget _buildTabContent() {
    return SizedBox(
      height: 400, // Fixed height for demo, ideally should expand
      child: TabBarView(
        controller: _tabController,
        children: [
          // Step-by-step tab
          ListView(
            padding: const EdgeInsets.all(20),
            physics: const NeverScrollableScrollPhysics(),
            children: const [
              StepTile(stepNumber: 1, instruction: 'Garam tel mein chicken ko light brown hone tak fry karein.'),
              StepTile(stepNumber: 2, instruction: 'Tamatar ka paste, lehsan adrak paste shamil karein aur 5 minute bhunain.'),
              StepTile(stepNumber: 3, instruction: 'Tamam masalay daal kar thora sa pani milayein taake masala jale nahi.'),
              StepTile(stepNumber: 4, instruction: 'Dahi daal kar tez aanch par bhunain jab tak tel alag na ho jaye.'),
              StepTile(stepNumber: 5, instruction: 'Kati hui hari mirch aur adrak se garnish karein. Garma garam naan ke sath paish karein.'),
            ],
          ),
          // Video tab
          FutureBuilder<SearchResponse>(
            future: ApiService().searchRecipes('Chicken Karahi'),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator(color: AppColors.primaryGreen));
              }
              if (snapshot.hasError) {
                return Center(
                  child: Text(
                    "Error: ${snapshot.error}",
                    style: const TextStyle(color: AppColors.chiliRed),
                  ),
                );
              }
              
              final videos = snapshot.data?.youtubeResults ?? [];
              if (videos.isEmpty) {
                return const Center(child: Text("No videos found."));
              }
              
              return ListView.builder(
                padding: const EdgeInsets.all(20),
                scrollDirection: Axis.vertical,
                itemCount: videos.length,
                itemBuilder: (context, index) {
                  final video = videos[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16.0),
                    child: YouTubeCard(
                      thumbnailUrl: video.thumbnailUrl,
                      title: video.title,
                      channelName: video.channelName,
                      duration: _formatDuration(video.duration),
                      views: _formatViews(video.viewCount),
                      onTap: () => _launchUrl(video.videoUrl),
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildBottomCTA(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: () => context.go('/cooking-mode'),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryGreen,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(54),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: const Text('Cooking Mode shuru karein 🧑‍🍳', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      ),
    );
  }
}