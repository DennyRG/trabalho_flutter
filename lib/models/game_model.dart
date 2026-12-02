class GameModel {
  final int id;
  final String title;
  final String thumbnail;
  final String shortDescription;
  final String gameUrl;
  final String genre;
  final String platform;
  final String publisher;
  final String developer;
  final String releaseDate;

  const GameModel({
    required this.id,
    required this.title,
    required this.thumbnail,
    required this.shortDescription,
    required this.gameUrl,
    required this.genre,
    required this.platform,
    required this.publisher,
    required this.developer,
    required this.releaseDate,
  });

  factory GameModel.fromJson(Map<String, dynamic> json) {
    return GameModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: (json['title'] ?? '').toString(),
      thumbnail: (json['thumbnail'] ?? '').toString(),
      shortDescription: (json['short_description'] ?? '').toString(),
      gameUrl: (json['game_url'] ?? '').toString(),
      genre: (json['genre'] ?? '').toString(),
      platform: (json['platform'] ?? '').toString(),
      publisher: (json['publisher'] ?? '').toString(),
      developer: (json['developer'] ?? '').toString(),
      releaseDate: (json['release_date'] ?? '').toString(),
    );
  }
}