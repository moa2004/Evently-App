import 'package:equatable/equatable.dart';

import '../constants/app_assets.dart';
import '../localization/app_localizations.dart';

enum EventCategoryType {
  birthday,
  sport,
  meeting,
  exhibition,
  holiday,
  workshop,
  bookClub,
}

class EventCategory extends Equatable {
  const EventCategory({
    required this.type,
    required this.titleKey,
    required this.assetPath,
  });

  final EventCategoryType type;
  final String titleKey;
  final String assetPath;

  String localizedTitle(AppLocalizations localization) {
    return localization.translate(titleKey);
  }

  static List<EventCategory> all() => EventCategoryType.values.map((type) => fromType(type)).toList();

  static EventCategory fromName(String name) {
    final normalized = name.toLowerCase();
    final type = EventCategoryType.values.firstWhere(
      (element) => element.name.toLowerCase() == normalized,
      orElse: () => EventCategoryType.meeting,
    );
    return fromType(type);
  }

  static EventCategory fromType(EventCategoryType type) {
    switch (type) {
      case EventCategoryType.birthday:
        return const EventCategory(
          type: EventCategoryType.birthday,
          titleKey: 'birthday',
          assetPath: AppAssets.categoryBirthday,
        );
      case EventCategoryType.sport:
        return const EventCategory(
          type: EventCategoryType.sport,
          titleKey: 'sport',
          assetPath: AppAssets.categorySport,
        );
      case EventCategoryType.meeting:
        return const EventCategory(
          type: EventCategoryType.meeting,
          titleKey: 'meeting',
          assetPath: AppAssets.categoryMeeting,
        );
      case EventCategoryType.exhibition:
        return const EventCategory(
          type: EventCategoryType.exhibition,
          titleKey: 'exhibition',
          assetPath: AppAssets.categoryExhibition,
        );
      case EventCategoryType.holiday:
        return const EventCategory(
          type: EventCategoryType.holiday,
          titleKey: 'holiday',
          assetPath: AppAssets.categoryHoliday,
        );
      case EventCategoryType.workshop:
        return const EventCategory(
          type: EventCategoryType.workshop,
          titleKey: 'workshop',
          assetPath: AppAssets.categoryWorkshop,
        );
      case EventCategoryType.bookClub:
        return const EventCategory(
          type: EventCategoryType.bookClub,
          titleKey: 'bookClub',
          assetPath: AppAssets.categoryBookClub,
        );
    }
  }

  @override
  List<Object?> get props => [type];
}
