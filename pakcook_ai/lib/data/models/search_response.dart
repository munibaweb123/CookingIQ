class SearchResponse {
  final List<RecipeResult> recipes;
  final List<YoutubeResult> videos;
  final AIOverview? aiOverview;

  SearchResponse({
    required this.recipes,
    required this.videos,
    this.aiOverview,
  });

  factory SearchResponse.fromJson(Map<String, dynamic> json) {
    return SearchResponse(
      recipes: (json['recipes'] as List? ?? [])
          .map((e) => RecipeResult.fromJson(e))
          .toList(),
      videos: (json['videos'] as List? ?? [])
          .map((e) => YoutubeResult.fromJson(e))
          .toList(),
      aiOverview: json['ai_overview'] != null
          ? AIOverview.fromJson(json['ai_overview'])
          : null,
    );
  }
}

class AIOverview {
  final String summary;

  AIOverview({required this.summary});

  factory AIOverview.fromJson(Map<String, dynamic> json) {
    return AIOverview(
      summary: json['summary'] ?? '',
    );
  }
}

class RecipeResult {
  final String title;
  final String link;
  final String snippet;
  final String source;
  final String displayLink;
  final String? timeText;

  RecipeResult({
    required this.title,
    required this.link,
    required this.snippet,
    required this.source,
    required this.displayLink,
    this.timeText,
  });

  factory RecipeResult.fromJson(Map<String, dynamic> json) {
    return RecipeResult(
      title: json['title'] ?? '',
      link: json['link'] ?? '',
      snippet: json['snippet'] ?? '',
      source: json['source'] ?? '',
      displayLink: json['displayLink'] ?? '',
      timeText: json['time_text'],
    );
  }
}

class YoutubeResult {
  final String title;
  final String videoId;
  final String url;
  final String thumbnailUrl;
  final String channelTitle;
  final String? durationText;

  YoutubeResult({
    required this.title,
    required this.videoId,
    required this.url,
    required this.thumbnailUrl,
    required this.channelTitle,
    this.durationText,
  });

  factory YoutubeResult.fromJson(Map<String, dynamic> json) {
    return YoutubeResult(
      title: json['title'] ?? '',
      videoId: json['video_id'] ?? '',
      url: json['url'] ?? '',
      thumbnailUrl: json['thumbnail_url'] ?? '',
      channelTitle: json['channel_title'] ?? '',
      durationText: json['duration_text'],
    );
  }
}