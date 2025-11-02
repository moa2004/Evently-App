import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/app_user.dart';
import 'notification_service.dart';

class UserService extends ChangeNotifier {
  UserService({
    required FirebaseAuth auth,
    required FirebaseFirestore firestore,
    required NotificationService notificationService,
  }) : _auth = auth,
       _firestore = firestore,
       _notificationService = notificationService {
    _authSub = _auth.userChanges().listen(_handleAuthChanged);
  }

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final NotificationService _notificationService;

  StreamSubscription<User?>? _authSub;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _userSub;

  AppUser? _currentUser;

  AppUser? get currentUser => _currentUser;

  bool get isAuthenticated => _currentUser != null;

  Future<void> _handleAuthChanged(User? firebaseUser) async {
    await _userSub?.cancel();
    if (firebaseUser == null) {
      _currentUser = null;
      notifyListeners();
      return;
    }

    if (_currentUser?.id != firebaseUser.uid) {
      _currentUser = AppUser(
        id: firebaseUser.uid,
        name: firebaseUser.displayName ?? firebaseUser.email ?? 'Evently User',
        email: firebaseUser.email ?? '',
        avatarUrl: firebaseUser.photoURL ?? '',
        favoriteEventIds: const [],
        languageCode: 'en',
        themeMode: 'light',
        fcmTokens: const [],
        createdAt: firebaseUser.metadata.creationTime,
      );
      notifyListeners();
    }

    final docRef = _firestore.collection('users').doc(firebaseUser.uid);
    _userSub = docRef.snapshots().listen((snapshot) async {
      if (!snapshot.exists) {
        final appUser = AppUser(
          id: firebaseUser.uid,
          name: firebaseUser.displayName ?? 'Evently User',
          email: firebaseUser.email ?? '',
          avatarUrl: firebaseUser.photoURL ?? '',
          favoriteEventIds: const [],
          languageCode: 'en',
          themeMode: 'light',
          fcmTokens: const [],
          createdAt: DateTime.now(),
        );
        await docRef.set(appUser.toMap(includeTimestamps: true));
        _currentUser = appUser;
      } else {
        _currentUser = AppUser.fromMap(snapshot.id, snapshot.data()!);
      }
      await _notificationService.syncToken(
        userId: firebaseUser.uid,
        existingTokens: _currentUser?.fcmTokens ?? const [],
      );
      notifyListeners();
    });
  }

  Future<void> updateProfile({String? name, String? avatarUrl}) async {
    final uid = _auth.currentUser?.uid;
    final firebaseUser = _auth.currentUser;
    if (uid == null) return;
    final updates = <String, dynamic>{};
    if (name != null) updates['name'] = name;
    if (avatarUrl != null) updates['avatarUrl'] = avatarUrl;
    if (updates.isEmpty) return;
    await _firestore
        .collection('users')
        .doc(uid)
        .set(updates, SetOptions(merge: true));
    if (firebaseUser != null) {
      try {
        if (name != null) {
          await firebaseUser.updateDisplayName(name);
        }
        if (avatarUrl != null) {
          await firebaseUser.updatePhotoURL(avatarUrl);
        }
        await firebaseUser.reload();
      } on FirebaseAuthException catch (error) {
        debugPrint('Failed to update auth profile: ${error.message}');
      }
    }
    final current = _currentUser;
    if (current != null) {
      _currentUser = current.copyWith(
        name: name ?? current.name,
        avatarUrl: avatarUrl ?? current.avatarUrl,
      );
      notifyListeners();
    }
  }

  Future<void> updatePreferences({
    String? languageCode,
    String? themeMode,
  }) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;
    final updates = <String, dynamic>{};
    if (languageCode != null) updates['languageCode'] = languageCode;
    if (themeMode != null) updates['themeMode'] = themeMode;
    if (updates.isEmpty) return;
    await _firestore
        .collection('users')
        .doc(uid)
        .set(updates, SetOptions(merge: true));
  }

  Future<void> toggleFavorite(String eventId) async {
    final uid = _auth.currentUser?.uid;
    final user = _currentUser;
    if (uid == null || user == null) {
      throw StateError('User is not authenticated');
    }

    final docRef = _firestore.collection('users').doc(uid);
    if (user.favoriteEventIds.contains(eventId)) {
      await docRef.update({
        'favoriteEventIds': FieldValue.arrayRemove([eventId]),
      });
    } else {
      await docRef.update({
        'favoriteEventIds': FieldValue.arrayUnion([eventId]),
      });
    }
  }

  Future<void> removeToken(String token) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;
    await _firestore.collection('users').doc(uid).update({
      'fcmTokens': FieldValue.arrayRemove([token]),
    });
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _userSub?.cancel();
    super.dispose();
  }
}
