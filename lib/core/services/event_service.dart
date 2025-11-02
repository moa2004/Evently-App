import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../models/event.dart';
import '../models/event_category.dart';
import '../utils/location_utils.dart';
import 'user_service.dart';

class EventService extends ChangeNotifier {
  EventService({
    required FirebaseFirestore firestore,
    required UserService userService,
  }) : _firestore = firestore,
       _userService = userService {
    _userService.addListener(_handleUserChanged);
    _eventsSub = _firestore
        .collection('events')
        .orderBy('dateTime')
        .snapshots()
        .listen(_handleSnapshot);
  }

  final FirebaseFirestore _firestore;
  UserService _userService;

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _eventsSub;

  List<Event> _events = const [];
  final Map<String, String> _cityCache = {};
  final Set<String> _cityLookupsInProgress = {};

  List<Event> get events => List.unmodifiable(_events);

  List<Event> get favorites =>
      _events.where((event) => event.isFavorite).toList();

  Event? findById(String id) {
    try {
      return _events.firstWhere((event) => event.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> createEvent({
    required String title,
    required String description,
    required EventCategoryType category,
    required DateTime dateTime,
    required String city,
    required LatLng location,
    required String imagePath,
  }) async {
    final userId = _userService.currentUser?.id;
    if (userId == null) {
      throw StateError('User must be authenticated to create events.');
    }

    await _firestore.collection('events').add({
      'title': title,
      'description': description,
      'category': category.name,
      'dateTime': Timestamp.fromDate(dateTime),
      'city': city,
      'location': GeoPoint(location.latitude, location.longitude),
      'imagePath': imagePath,
      'createdBy': userId,
      'createdAt': FieldValue.serverTimestamp(),
      'favoritesCount': 0,
    });
  }

  Future<void> updateEvent(Event event) async {
    await _firestore.collection('events').doc(event.id).update({
      'title': event.title,
      'description': event.description,
      'category': event.category.type.name,
      'dateTime': Timestamp.fromDate(event.dateTime),
      'city': event.city,
      'location': GeoPoint(event.location.latitude, event.location.longitude),
      'imagePath': event.imagePath,
    });
  }

  Future<void> removeEvent(String id) async {
    await _firestore.collection('events').doc(id).delete();
  }

  Future<void> toggleFavorite(String eventId) async {
    await _userService.toggleFavorite(eventId);
  }

  void updateUserService(UserService userService) {
    if (identical(_userService, userService)) return;
    _userService.removeListener(_handleUserChanged);
    _userService = userService;
    _userService.addListener(_handleUserChanged);
    _handleUserChanged();
  }

  void _handleSnapshot(QuerySnapshot<Map<String, dynamic>> snapshot) {
    final favoriteIds =
        _userService.currentUser?.favoriteEventIds.toSet() ?? const <String>{};
    _events = snapshot.docs
        .map((doc) => Event.fromFirestore(doc, favoriteIds: favoriteIds))
        .toList();
    notifyListeners();
    _resolveEventCities(_events);
  }

  void _handleUserChanged() {
    final favoriteIds =
        _userService.currentUser?.favoriteEventIds.toSet() ?? const <String>{};
    _events = _events
        .map(
          (event) => event.copyWith(isFavorite: favoriteIds.contains(event.id)),
        )
        .toList();
    notifyListeners();
  }

  void _resolveEventCities(List<Event> events) {
    for (final event in events) {
      if (!_shouldResolveCity(event)) continue;
      if (_cityCache.containsKey(event.id) ||
          _cityLookupsInProgress.contains(event.id)) {
        continue;
      }
      _cityLookupsInProgress.add(event.id);
      _lookupCity(event);
    }
  }

  bool _shouldResolveCity(Event event) {
    final city = event.city.trim();
    if (city.isEmpty || LocationUtils.looksLikeCoordinate(city)) {
      return true;
    }
    return false;
  }

  Future<void> _lookupCity(Event event) async {
    final resolvedName = await LocationUtils.resolveReadableLocation(
      event.location,
    );
    if (resolvedName == null || resolvedName.trim().isEmpty) {
      _cityLookupsInProgress.remove(event.id);
      return;
    }
    _cityCache[event.id] = resolvedName;
    final index = _events.indexWhere((element) => element.id == event.id);
    if (index != -1) {
      final updated = List<Event>.from(_events);
      updated[index] = updated[index].copyWith(city: resolvedName);
      _events = updated;
      notifyListeners();
    }
    _cityLookupsInProgress.remove(event.id);
  }

  @override
  void dispose() {
    _eventsSub?.cancel();
    _userService.removeListener(_handleUserChanged);
    super.dispose();
  }
}
