import 'dart:typed_data';

class GameOptions {
  static const List<String> genres = [
    'Ação',
    'Aventura',
    'RPG',
    'Corrida',
    'Estratégia',
    'Esportes',
    'Terror',
  ];

  static const List<String> platforms = [
    'PC',
    'PlayStation',
    'Xbox',
    'Nintendo Switch',
    'Mobile',
    'Multiplataforma',
  ];
}

class Game {
  String id;
  String title;
  String genre;
  String developer;
  String rating;
  String ageRating;
  String releaseDate;
  String platform;
  String imageLabel;
  String? imageUrl;
  Uint8List? imageBytes;

  Game({
    required this.id,
    required this.title,
    required this.genre,
    required this.developer,
    required this.rating,
    required this.ageRating,
    required this.releaseDate,
    required this.platform,
    this.imageLabel = 'Capa do Jogo',
    this.imageUrl,
    this.imageBytes,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'genre': genre,
      'developer': developer,
      'rating': rating,
      'ageRating': ageRating,
      'releaseDate': releaseDate,
      'platform': platform,
      'imageLabel': imageLabel,
      if (imageUrl != null) 'imageUrl': imageUrl,
    };
  }

  factory Game.fromMap(String id, Map<String, dynamic> map) {
    return Game(
      id: id,
      title: (map['title'] ?? '').toString(),
      genre: (map['genre'] ?? '').toString(),
      developer: (map['developer'] ?? '').toString(),
      rating: (map['rating'] ?? '').toString(),
      ageRating: (map['ageRating'] ?? '').toString(),
      releaseDate: (map['releaseDate'] ?? '').toString(),
      platform: (map['platform'] ?? '').toString(),
      imageLabel: (map['imageLabel'] ?? 'Capa do Jogo').toString(),
      imageUrl: map['imageUrl'] as String?,
    );
  }
}