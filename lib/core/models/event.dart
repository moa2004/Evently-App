import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import 'event_category.dart';

class Event extends Equatable {
  const Event({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.dateTime,
    required this.city,
    required this.location,
    required this.imagePath,
    this.createdBy = '',
    this.createdAt,
    this.favoritesCount = 0,
    this.isFavorite = false,
  });

  final String id;
  final String title;
  final String description;
  final EventCategory category;
  final DateTime dateTime;
  final String city;
  final LatLng location;
  final String imagePath;
  final String createdBy;
  final DateTime? createdAt;
  final int favoritesCount;
  final bool isFavorite;

  Event copyWith({
    String? id,
    String? title,
    String? description,
    EventCategory? category,
    DateTime? dateTime,
    String? city,
    LatLng? location,
    String? imagePath,
    String? createdBy,
    DateTime? createdAt,
    int? favoritesCount,
    bool? isFavorite,
  }) {
    return Event(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      dateTime: dateTime ?? this.dateTime,
      city: city ?? this.city,
      location: location ?? this.location,
      imagePath: imagePath ?? this.imagePath,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      favoritesCount: favoritesCount ?? this.favoritesCount,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  factory Event.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc, {
    Set<String> favoriteIds = const {},
  }) {
    final data = doc.data() ?? <String, dynamic>{};
    final categoryName = (data['category'] as String?) ?? EventCategoryType.meeting.name;
    final timestamp = data['dateTime'];
    DateTime dateTime = DateTime.now();
    if (timestamp is Timestamp) {
      dateTime = timestamp.toDate();
    } else if (timestamp is int) {
      dateTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
    } else if (timestamp is String) {
      dateTime = DateTime.tryParse(timestamp) ?? DateTime.now();
    }

    final location = data['location'];
    final geoPoint = location is GeoPoint ? location : const GeoPoint(30.0444, 31.2357);

    final createdTimestamp = data['createdAt'];
    DateTime? createdAt;
    if (createdTimestamp is Timestamp) {
      createdAt = createdTimestamp.toDate();
    } else if (createdTimestamp is int) {
      createdAt = DateTime.fromMillisecondsSinceEpoch(createdTimestamp);
    } else if (createdTimestamp is String) {
      createdAt = DateTime.tryParse(createdTimestamp);
    }

    final event = Event(
      id: doc.id,
      title: (data['title'] as String?) ?? 'Untitled Event',
      description: (data['description'] as String?) ?? '',
      category: EventCategory.fromName(categoryName),
      dateTime: dateTime,
      city: (data['city'] as String?) ?? '',
      location: LatLng(geoPoint.latitude, geoPoint.longitude),
      imagePath: (data['imagePath'] as String?) ?? '',
      createdBy: (data['createdBy'] as String?) ?? '',
      createdAt: createdAt,
      favoritesCount: (data['favoritesCount'] as num?)?.toInt() ?? 0,
      isFavorite: favoriteIds.contains(doc.id),
    );
    return event;
  }

  Map<String, dynamic> toFirestore({
    bool includeServerTimestamp = false,
  }) {
    return {
      'title': title,
      'description': description,
      'category': category.type.name,
      'dateTime': Timestamp.fromDate(dateTime),
      'city': city,
      'location': GeoPoint(location.latitude, location.longitude),
      'imagePath': imagePath,
      'createdBy': createdBy,
      'favoritesCount': favoritesCount,
      if (includeServerTimestamp)
        'createdAt': FieldValue.serverTimestamp()
      else if (createdAt != null)
        'createdAt': Timestamp.fromDate(createdAt!),
    };
  }

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        category,
        dateTime,
        city,
        location,
        imagePath,
        createdBy,
        createdAt,
        favoritesCount,
        isFavorite,
      ];
}
