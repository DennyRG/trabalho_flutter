class SystemRequirements {
  final String? os;
  final String? processor;
  final String? memory;
  final String? graphics;
  final String? storage;

  const SystemRequirements({
    this.os,
    this.processor,
    this.memory,
    this.graphics,
    this.storage,
  });

  factory SystemRequirements.fromJson(Map<String, dynamic> json) {
    return SystemRequirements(
      os: _clean(json['os']),
      processor: _clean(json['processor']),
      memory: _clean(json['memory']),
      graphics: _clean(json['graphics']),
      storage: _clean(json['storage']),
    );
  }

  bool get isEmpty =>
      os == null &&
          processor == null &&
          memory == null &&
          graphics == null &&
          storage == null;
}

String? _clean(dynamic value) {
  final text = value?.toString().trim();
  if (text == null || text.isEmpty) return null;
  return text;
}

class GameDetailModel {
  final int id;
  final String title;
  final String thumbnail;
  final String status;
  final String shortDescription;
  final String description;
  final String gameUrl;
  final String genre;
  final String platform;
  final String publisher;
  final String developer;
  final String releaseDate;
  final SystemRequirements? minimumSystemRequirements;
  final List<String> screenshots;

  const GameDetailModel({
    required this.id,
    required this.title,
    required this.thumbnail,
    required this.status,
    required this.shortDescription,
    required this.description,
    required this.gameUrl,
    required this.genre,
    required this.platform,
    required this.publisher,
    required this.developer,
    required this.releaseDate,
    required this.minimumSystemRequirements,
    required this.screenshots,
  });

  factory GameDetailModel.fromJson(Map<String, dynamic> json) {
    final req = json['minimum_system_requirements'];
    final shots = json['screenshots'];

    return GameDetailModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: (json['title'] ?? '').toString(),
      thumbnail: (json['thumbnail'] ?? '').toString(),
      status: (json['status'] ?? '').toString(),
      shortDescription: (json['short_description'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      gameUrl: (json['game_url'] ?? '').toString(),
      genre: (json['genre'] ?? '').toString(),
      platform: (json['platform'] ?? '').toString(),
      publisher: (json['publisher'] ?? '').toString(),
      developer: (json['developer'] ?? '').toString(),
      releaseDate: (json['release_date'] ?? '').toString(),
      minimumSystemRequirements:
      req is Map<String, dynamic> ? SystemRequirements.fromJson(req) : null,
      screenshots: shots is List
          ? shots
          .map((s) => s is Map ? (s['image'] ?? '').toString() : '')
          .where((url) => url.isNotEmpty)
          .toList()
          : <String>[],
    );
  }

  String get formattedReleaseDate {
    final parts = releaseDate.split('-');
    if (parts.length == 3) return '${parts[2]}/${parts[1]}/${parts[0]}';
    return releaseDate.isEmpty ? 'Não informado' : releaseDate;
  }
}