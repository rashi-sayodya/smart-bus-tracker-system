import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class TransitSessionManager {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? get activeUser => _auth.currentUser;
  Stream<User?> get sessionStream => _auth.authStateChanges();

  Future<UserCredential> registerAccount({
    required String fullName,
    required String emailAddress,
    required String passwordSecret,
    required String accountRole,
  }) async {
    try {
      UserCredential credential = await _auth.createUserWithEmailAndPassword(
        email: emailAddress.trim(),
        password: passwordSecret,
      );

      await _firestore.collection('users').doc(credential.user!.uid).set({
        'name': fullName.trim(),
        'email': emailAddress.trim(),
        'role': accountRole,
        'createdAt': FieldValue.serverTimestamp(),
      });

      await credential.user!.updateDisplayName(fullName.trim());
      return credential;
    } on FirebaseAuthException catch (e) {
      throw _parseAuthError(e);
    }
  }

  Future<UserCredential> authenticateUser({
    required String emailAddress,
    required String passwordSecret,
  }) async {
    try {
      return await _auth.signInWithEmailAndPassword(
        email: emailAddress.trim(),
        password: passwordSecret,
      );
    } on FirebaseAuthException catch (e) {
      throw _parseAuthError(e);
    }
  }

  Future<String?> fetchRoleForUid(String uid) async {
    try {
      DocumentSnapshot doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        return (doc.data() as Map<String, dynamic>)['role'] as String?;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> fetchProfileForUid(String uid) async {
    try {
      DocumentSnapshot doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        return doc.data() as Map<String, dynamic>;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<void> terminateSession() async {
    await _auth.signOut();
  }

  String _parseAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'weak-password':
        return 'Password must be at least 6 characters.';
      case 'email-already-in-use':
        return 'An account is already registered with this email.';
      case 'invalid-email':
        return 'The email format is invalid.';
      case 'user-not-found':
        return 'No account registered with this email.';
      case 'wrong-password':
        return 'Incorrect password.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'too-many-requests':
        return 'Too many login attempts. Try again later.';
      case 'invalid-credential':
        return 'Invalid email or password.';
      default:
        return e.message ?? 'Authentication failed.';
    }
  }
}
