import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  AuthService({
    FirebaseAuth? auth,
    FirebaseFirestore? db,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _db = db ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  User? get currentUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<UserCredential> cadastrar({
    required String username,
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    final cleanUsername = username.trim();
    final cleanName = name.trim();
    final cleanEmail = email.trim();
    final cleanPhone = phone.trim();

    final cred = await _auth.createUserWithEmailAndPassword(
      email: cleanEmail,
      password: password,
    );

    final uid = cred.user!.uid;
    await _db.collection('usuarios').doc(uid).set({
      'username': cleanUsername,
      'name': cleanName,
      'email': cleanEmail,
      'phone': cleanPhone,
      'criadoEm': FieldValue.serverTimestamp(),
    });

    return cred;
  }

  Future<UserCredential> entrar({
    required String email,
    required String senha,
  }) async {
    return _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: senha,
    );
  }

  Future<void> sair() async {
    await _auth.signOut();
  }

  static String mensagemErro(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
      case 'invalid-credential':
        return 'E-mail ou senha inválidos.';
      case 'wrong-password':
        return 'Senha incorreta.';
      case 'email-already-in-use':
        return 'Este e-mail já está em uso.';
      case 'weak-password':
        return 'A senha deve ter pelo menos 6 caracteres.';
      default:
        return e.message ?? 'Erro de autenticação.';
    }
  }
}