import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../constants/firebase_constants.dart';
import '../models/app_user.dart';

class AuthService extends ChangeNotifier {
  AuthService({
    required FirebaseAuth firebaseAuth,
    required FirebaseFirestore firestore,
    GoogleSignIn? googleSignIn,
  }) : _auth = firebaseAuth,
       _firestore = firestore,
       _googleSignIn =
           googleSignIn ??
           GoogleSignIn(
             clientId: !kIsWeb ? firebaseAuth.app.options.iosClientId : null,
             serverClientId: FirebaseConstants.googleWebClientId,
           ) {
    _authSub = _auth.userChanges().listen((user) {
      _currentUser = user;
      notifyListeners();
    });
  }

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final GoogleSignIn _googleSignIn;

  StreamSubscription<User?>? _authSub;
  User? _currentUser;

  User? get firebaseUser => _currentUser;

  bool get isAuthenticated => _currentUser != null;

  String? get userId => _currentUser?.uid;

  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password.trim(),
    );
  }

  Future<void> registerWithEmail({
    required String name,
    required String email,
    required String password,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password.trim(),
    );
    await _ensureUserDocument(credential.user, fallbackName: name.trim());
  }

  Future<void> signInWithGoogle() async {
    if (kIsWeb) {
      final provider = GoogleAuthProvider()
        ..setCustomParameters({'prompt': 'select_account'});
      try {
        final credential = await _auth.signInWithPopup(provider);
        await _ensureUserDocument(
          credential.user,
          fallbackName: credential.user?.displayName ?? 'Evently User',
        );
        return;
      } on FirebaseAuthException catch (error) {
        if (error.code == 'popup-closed-by-user' ||
            error.code == 'popup-blocked') {
          await _auth.signInWithRedirect(provider);
          final redirectResult = await _auth.getRedirectResult();
          if (redirectResult.user != null) {
            await _ensureUserDocument(
              redirectResult.user,
              fallbackName: redirectResult.user?.displayName ?? 'Evently User',
            );
            return;
          }
        }
        rethrow;
      }
    }

    GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
    if (googleUser == null) {
      return;
    }

    final googleAuth = await googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    final userCredential = await _auth.signInWithCredential(credential);
    await _ensureUserDocument(
      userCredential.user,
      fallbackName: googleUser.displayName ?? 'Evently User',
    );
  }

  Future<void> sendPasswordReset(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> signOut() async {
    await _auth.signOut();
    if (!kIsWeb) {
      try {
        await _googleSignIn.signOut();
        await _googleSignIn.disconnect();
      } catch (error) {
        debugPrint('Google sign-out error: $error');
      }
    }
    _currentUser = null;
    notifyListeners();
  }

  Future<void> deleteAccount() async {
    final user = _auth.currentUser;
    if (user == null) return;
    await _firestore.collection('users').doc(user.uid).delete();
    await user.delete();
  }

  Future<void> _ensureUserDocument(
    User? user, {
    required String fallbackName,
  }) async {
    if (user == null) return;
    final docRef = _firestore.collection('users').doc(user.uid);
    final snapshot = await docRef.get();
    if (snapshot.exists) {
      return;
    }

    final appUser = AppUser(
      id: user.uid,
      name: user.displayName?.trim().isNotEmpty == true
          ? user.displayName!.trim()
          : fallbackName,
      email: user.email ?? '',
      avatarUrl: user.photoURL ?? '',
      favoriteEventIds: const [],
      languageCode: 'en',
      themeMode: 'light',
      fcmTokens: const [],
      createdAt: DateTime.now(),
    );
    await docRef.set(appUser.toMap(includeTimestamps: true));
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }
}
