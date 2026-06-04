class SearchResponse {
  final String query;
  final List<GoogleResult> googleResults;
  final List<YouTubeResult> youtubeResults;
  final AISummary? aiSummary;
  final List<String> reasoningTrace;

  SearchResponse({
    required this.query,
    required this.googleResults,
    required this.youtubeResults,
    this.aiSummary,
    required this.reasoningTrace,
  });

  factory SearchResponse.fromJson(Map<String, dynamic> json) {
    return SearchResponse(
      query: json['query'] ?? '',
      googleResults: (json['google_results'] as List? ?? [])
          .map((e) => GoogleResult.fromJson(e))
          .toList(),
      youtubeResults: (json['youtube_results'] as List? ?? [])
          .map((e) => YouTubeResult.fromJson(e))
          .toList(),
      aiSummary: json['ai_summary'] != null
          ? AISummary.fromJson(json['ai_summary'])
          : null,
      reasoningTrace: (json['reasoning_trace'] as List? ?? [])
          .map((e) => e.toString())
          .toList(),
    );
  }
}

class GoogleResult {
  final String title;
  final String url;
  final String snippet;
  final String sourceDomain;
  final String estimatedCookTime;

  GoogleResult({
    required this.title,
    required this.url,
    required this.snippet,
    required this.sourceDomain,
    required this.estimatedCookTime,
  });

  factory GoogleResult.fromJson(Map<String, dynamic> json) {
    return GoogleResult(
      title: json['title'] ?? '',
      url: json['url'] ?? '',
      snippet: json['snippet'] ?? '',
      sourceDomain: json['source_domain'] ?? '',
      estimatedCookTime: json['estimated_cook_time'] ?? 'Not specified',
    );
  }
}

class YouTubeResult {
  final String videoId;
  final String title;
  final String channelName;
  final String thumbnailUrl;
  final String videoUrl;
  final String duration;
  final String viewCount;
  final String publishedAt;

  YouTubeResult({
    required this.videoId,
    required this.title,
    required this.channelName,
    required this.thumbnailUrl,
    required this.videoUrl,
    required this.duration,
    required this.viewCount,
    required this.publishedAt,
  });

  factory YouTubeResult.fromJson(Map<String, dynamic> json) {
    return YouTubeResult(
      videoId: json['video_id'] ?? '',
      title: json['title'] ?? '',
      channelName: json['channel_name'] ?? '',
      thumbnailUrl: json['thumbnail_url'] ?? '',
      videoUrl: json['video_url'] ?? '',
      duration: json['duration'] ?? '',
      viewCount: json['view_count'] ?? '',
      publishedAt: json['published_at'] ?? '',
    );
  }
}

class AISummary {
  final String source;
  final String sourceUrl;
  final List<String> keySteps;
  final String estimatedTime;
  final String difficulty;

  AISummary({
    required this.source,
    required this.sourceUrl,
    required this.keySteps,
    required this.estimatedTime,
    required this.difficulty,
  });

  factory AISummary.fromJson(Map<String, dynamic> json) {
    return AISummary(
      source: json['source'] ?? '',
      sourceUrl: json['source_url'] ?? '',
      keySteps: (json['key_steps'] as List? ?? [])
          .map((e) => e.toString())
          .toList(),
      estimatedTime: json['estimated_time'] ?? '',
      difficulty: json['difficulty'] ?? '',
    );
  }
}