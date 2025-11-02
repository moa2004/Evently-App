import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class AppUser extends Equatable {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.avatarUrl,
    required this.favoriteEventIds,
    required this.languageCode,
    required this.themeMode,
    required this.fcmTokens,
    this.createdAt,
  });

  final String id;
  final String name;
  final String email;
  final String avatarUrl;
  final List<String> favoriteEventIds;
  final String languageCode;
  final String themeMode;
  final List<String> fcmTokens;
  final DateTime? createdAt;

  AppUser copyWith({
    String? id,
    String? name,
    String? email,
    String? avatarUrl,
    List<String>? favoriteEventIds,
    String? languageCode,
    String? themeMode,
    List<String>? fcmTokens,
    DateTime? createdAt,
  }) {
    return AppUser(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      favoriteEventIds: favoriteEventIds ?? this.favoriteEventIds,
      languageCode: languageCode ?? this.languageCode,
      themeMode: themeMode ?? this.themeMode,
      fcmTokens: fcmTokens ?? this.fcmTokens,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap({bool includeTimestamps = false}) {
    final data = <String, dynamic>{
      'name': name,
      'email': email,
      'avatarUrl': avatarUrl,
      'favoriteEventIds': favoriteEventIds,
      'languageCode': languageCode,
      'themeMode': themeMode,
      'fcmTokens': fcmTokens,
    };

    if (includeTimestamps) {
      data['createdAt'] = FieldValue.serverTimestamp();
    } else if (createdAt != null) {
      data['createdAt'] = Timestamp.fromDate(createdAt!);
    }

    return data;
  }

  factory AppUser.fromMap(String id, Map<String, dynamic> map) {
    final createdAt = map['createdAt'];
    DateTime? createdAtDate;
    if (createdAt is Timestamp) {
      createdAtDate = createdAt.toDate();
    } else if (createdAt is DateTime) {
      createdAtDate = createdAt;
    } else if (createdAt is String) {
      createdAtDate = DateTime.tryParse(createdAt);
    }

    return AppUser(
      id: id,
      name: (map['name'] as String?)?.trim() ?? 'Evently User',
      email: (map['email'] as String?) ?? '',
      avatarUrl: (map['avatarUrl'] as String?) ?? '',
      favoriteEventIds: List<String>.from(map['favoriteEventIds'] as List<dynamic>? ?? const []),
      languageCode: (map['languageCode'] as String?) ?? 'en',
      themeMode: (map['themeMode'] as String?) ?? 'light',
      fcmTokens: List<String>.from(map['fcmTokens'] as List<dynamic>? ?? const []),
      createdAt: createdAtDate,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        email,
        avatarUrl,
        favoriteEventIds,
        languageCode,
        themeMode,
        fcmTokens,
        createdAt,
      ];
}
