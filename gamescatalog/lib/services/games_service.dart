import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../models/game.dart';

class GamesService {
  GamesService({
    FirebaseAuth? auth,
    FirebaseFirestore? db,
    FirebaseStorage? storage,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _db = db ?? FirebaseFirestore.instance,
        _storage = storage ?? FirebaseStorage.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;
  final FirebaseStorage _storage;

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
    final docRef = await _jogosCol.add({
      ...game.toMap(),
      'criadoEm': FieldValue.serverTimestamp(),
    });

    String? url = game.imageUrl;
    if (imageBytes != null) {
      url = await enviarImagem(jogoId: docRef.id, bytes: imageBytes);
    }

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
      imageUrl: url,
      imageBytes: imageBytes ?? game.imageBytes,
    );
  }

  Future<Game> editarJogo({
    required Game game,
    Uint8List? imageBytes,
  }) async {
    String? url = game.imageUrl;
    if (imageBytes != null) {
      url = await enviarImagem(jogoId: game.id, bytes: imageBytes);
    }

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
      imageUrl: url,
      imageBytes: imageBytes ?? game.imageBytes,
    );

    await _jogosCol.doc(game.id).update({
      ...jogoAtualizado.toMap(),
      'atualizadoEm': FieldValue.serverTimestamp(),
    });

    return jogoAtualizado;
  }

  Future<void> excluirJogo(String jogoId) async {
    await _jogosCol.doc(jogoId).delete();
  }

  Future<String> enviarImagem({
    required String jogoId,
    required Uint8List bytes,
  }) async {
    final uid = _uid;
    final ref = _storage.ref('jogos/$uid/$jogoId.jpg');
    await ref.putData(bytes);
    final url = await ref.getDownloadURL();

    final jogoRef = _jogosCol.doc(jogoId);
    await jogoRef.set({'imagemUrl': url}, SetOptions(merge: true));

    return url;
  }
}