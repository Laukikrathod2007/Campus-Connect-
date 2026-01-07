import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // 🔐 Auth state stream (used by AuthGate)
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // 👤 Current user
  User? get currentUser => _auth.currentUser;

  // -------------------------
  // SIGN UP
  // -------------------------
  Future<User?> signUp(String email, String password) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final user = cred.user;
      if (user != null) {
        await _createUserProfileIfNeeded(user);
      }
      return user;
    } on FirebaseAuthException catch (e) {
      throw e.message ?? 'Signup failed';
    }
  }

  // -------------------------
  // SIGN IN
  // -------------------------
  Future<User?> signIn(String email, String password) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final user = cred.user;
      if (user != null) {
        await _createUserProfileIfNeeded(user);
      }
      return user;
    } on FirebaseAuthException catch (e) {
      throw e.message ?? 'Login failed';
    }
  }

  // -------------------------
  // SIGN OUT
  // -------------------------
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // -------------------------
  // USER PROFILE (Firestore)
  // -------------------------
  Future<void> _createUserProfileIfNeeded(User user) async {
    final ref = _db.collection('users').doc(user.uid);
    final snap = await ref.get();

    if (!snap.exists) {
      await ref.set({
        'uid': user.uid,
        'name': user.email?.split('@').first ?? 'User',
        'email': user.email,
        'role': 'student', // default
        'profilePic': '',
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }

  // Fetch user profile
  Future<Map<String, dynamic>?> getUserProfile(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    return doc.data();
  }
}
