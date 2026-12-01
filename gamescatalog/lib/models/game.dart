import 'dart:convert';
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
  String? imageBase64;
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
    this.imageBase64,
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
      if (imageBase64 != null) 'imageBase64': imageBase64,
    };
  }

  factory Game.fromMap(String id, Map<String, dynamic> map) {
    final base64Str = (map['imageBase64'] ?? map['imagemBase64']) as String?;
    Uint8List? decodedBytes;

    if (base64Str != null && base64Str.isNotEmpty) {
      try {
        decodedBytes = base64Decode(base64Str);
      } catch (_) {
        decodedBytes = null;
      }
    }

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
      imageUrl: (map['imageUrl'] ?? map['imagemUrl']) as String?,
      imageBase64: base64Str,
      imageBytes: decodedBytes,
    );
  }
}