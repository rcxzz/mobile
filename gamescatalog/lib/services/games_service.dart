import 'dart:convert';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/game.dart';

class GamesService {
  GamesService({
    FirebaseAuth? auth,
    FirebaseFirestore? db,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _db = db ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  String get _uid {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('Usuário não autenticado.');
    }
    return user.uid;
  }

  dynamic get _jogosCol {
    return _db.collection('usuarios').doc(_uid).collection('jogos');
  }

  Stream<List<Game>> streamJogos() {
    return (_jogosCol.snapshots() as Stream<dynamic>).map<List<Game>>((snapshot) {
      final docs = (snapshot as QuerySnapshot).docs;
      return docs.map<Game>((doc) {
        final rawData = doc.data();
        final data = rawData is Map<String, dynamic>
            ? rawData
            : <String, dynamic>{};
        return Game.fromMap(doc.id, data);
      }).toList();
    });
  }

  Future<Game> criarJogo({
    required Game game,
    Uint8List? imageBytes,
  }) async {
    final bytes = imageBytes ?? game.imageBytes;
    final String? base64Image = bytes != null ? base64Encode(bytes) : null;

    final payload = <String, dynamic>{
      ...game.toMap(),
      if (base64Image != null) 'imageBase64': base64Image,
      'criadoEm': FieldValue.serverTimestamp(),
    };

    final docRef = await _jogosCol.add(payload);

    return Game(
      id: docRef.id,
      title: game.title,
      genre: game.genre,
      developer: game.developer,
      rating: game.rating,
      ageRating: game.ageRating,
      releaseDate: game.releaseDate,
      platform: game.platform,
      imageLabel: game.imageLabel,
      imageUrl: game.imageUrl,
      imageBytes: bytes,
    );
  }

  Future<Game> editarJogo({
    required Game game,
    Uint8List? imageBytes,
  }) async {
    final bytes = imageBytes ?? game.imageBytes;
    final String? base64Image = imageBytes != null ? base64Encode(imageBytes) : null;

    final jogoAtualizado = Game(
      id: game.id,
      title: game.title,
      genre: game.genre,
      developer: game.developer,
      rating: game.rating,
      ageRating: game.ageRating,
      releaseDate: game.releaseDate,
      platform: game.platform,
      imageLabel: game.imageLabel,
      imageUrl: game.imageUrl,
      imageBytes: bytes,
    );

    final payload = <String, dynamic>{
      ...jogoAtualizado.toMap(),
      if (base64Image != null) 'imageBase64': base64Image,
      'atualizadoEm': FieldValue.serverTimestamp(),
    };

    await _jogosCol.doc(game.id).update(payload);

    return jogoAtualizado;
  }

  Future<void> excluirJogo(String jogoId) async {
    await _jogosCol.doc(jogoId).delete();
  }
}