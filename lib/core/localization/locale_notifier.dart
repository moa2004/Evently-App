import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleNotifier extends ChangeNotifier {
  LocaleNotifier() {
    _loadLocale();
  }

  static const _storageKey = 'locale';
  Locale _locale = const Locale('en');

  Locale get locale => _locale;

  Future<void> setLocale(Locale locale) async {
    _locale = locale;
    notifyListeners();
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_storageKey, locale.languageCode);
  }

  Future<void> toggle() async {
    await setLocale(_locale.languageCode == 'en' ? const Locale('ar') : const Locale('en'));
  }

  Future<void> _loadLocale() async {
    final preferences = await SharedPreferences.getInstance();
    final stored = preferences.getString(_storageKey);
    if (stored != null && stored.isNotEmpty) {
      _locale = Locale(stored);
      notifyListeners();
    }
  }
}
