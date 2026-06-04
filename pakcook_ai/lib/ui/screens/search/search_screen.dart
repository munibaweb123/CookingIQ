import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../providers/language_provider.dart';
import '../../../providers/search_provider.dart';
import '../../widgets/youtube_card.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearch(String query) {
    if (query.trim().isNotEmpty) {
      ref.read(searchProvider.notifier).search(query.trim());
    }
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

  @override
  Widget build(BuildContext context) {
    final language = ref.watch(languageProvider);
    final searchState = ref.watch(searchProvider);

    return Scaffold(
      backgroundColor: AppColors.mintBg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppStrings.get('nav_search', language),
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryGreen,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _searchController,
                onSubmitted: _onSearch,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Biryani, Karahi, etc...',
                  prefixIcon: const Icon(Icons.search, color: AppColors.primaryGreen),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: searchState.when(
                  data: (data) {
                    if (data == null) {
                      return _buildCategories();
                    }
                    if (data.youtubeResults.isEmpty) {
                      return const Center(child: Text("No videos found."));
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "YouTube Videos",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          height: 190,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: data.youtubeResults.length,
                            itemBuilder: (context, index) {
                              final video = data.youtubeResults[index];
                              return YouTubeCard(
                                thumbnailUrl: video.thumbnailUrl,
                                title: video.title,
                                channelName: video.channelName,
                                duration: _formatDuration(video.duration),
                                views: _formatViews(video.viewCount),
                                onTap: () => _launchUrl(video.videoUrl),
                              );
                            },
                          ),
                        ),
                      ],
                    );
                  },
                  loading: () => const Center(
                    child: CircularProgressIndicator(color: AppColors.primaryGreen),
                  ),
                  error: (error, stack) => Center(
                    child: Text(
                      "Error: $error",
                      style: const TextStyle(color: AppColors.chiliRed),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategories() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Popular Categories',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: GridView.count(
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.5,
            children: [
              _buildCategoryCard('Chicken', '🍗', AppColors.primaryGreen),
              _buildCategoryCard('Beef/Mutton', '🥩', AppColors.chiliRed),
              _buildCategoryCard('Vegetarian', '🥬', Colors.green),
              _buildCategoryCard('Desserts', '🍨', AppColors.saffronGold),
              _buildCategoryCard('Snacks', '🍟', Colors.orange),
              _buildCategoryCard('Drinks', '🍹', Colors.blue),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryCard(String title, String emoji, Color color) {
    return GestureDetector(
      onTap: () {
        _searchController.text = title;
        _onSearch(title);
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              right: -10,
              bottom: -10,
              child: Text(
                emoji,
                style: TextStyle(fontSize: 60, color: Colors.black.withValues(alpha: 0.5)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
