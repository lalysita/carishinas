import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthService extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  User? _user;
  int _avatarIndex = 0;

  bool get isLoggedIn => _user != null;
  String? get userEmail => _user?.email;
  String? get userName => _user?.displayName ?? _user?.email?.split('@')[0];
  int get avatarIndex => _avatarIndex;

  static const List<String> avatars = ['👤', '👨🍳', '👩🍳'];

  AuthService() {
    _auth.authStateChanges().listen((User? user) {
      _user = user;
      notifyListeners();
    });
  }

  Future<bool> login(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      return true;
    } catch (e) {
      debugPrint('Error en login: $e');
      return false;
    }
  }

  Future<bool> register(String email, String password, String name) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email, 
        password: password
      );
      await result.user?.updateDisplayName(name);
      return true;
    } catch (e) {
      debugPrint('Error en registro: $e');
      return false;
    }
  }

  Future<bool> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      return true;
    } catch (e) {
      debugPrint('Error en reset password: $e');
      return false;
    }
  }

  void updateUserName(String newName) async {
    await _user?.updateDisplayName(newName);
    notifyListeners();
  }

  void updateAvatar(int index) {
    _avatarIndex = index;
    notifyListeners();
  }

  void logout() async {
    await _auth.signOut();
    _avatarIndex = 0;
    notifyListeners();
  }
}