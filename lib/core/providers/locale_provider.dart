import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shoes_app/core/localization/app_translations.dart';

class LocaleProvider extends ChangeNotifier {
  static const String _localeKey = 'selected_locale';
  final SharedPreferences _prefs;
  late Locale _locale;

  Locale get locale => _locale;

  LocaleProvider(this._prefs) {
    final String? languageCode = _prefs.getString(_localeKey);
    if (languageCode != null && ['en', 'ru', 'uz'].contains(languageCode)) {
      _locale = Locale(languageCode);
    } else {
      _locale = const Locale('en');
    }
  }

  Future<void> setLocale(Locale locale) async {
    if (!['en', 'ru', 'uz'].contains(locale.languageCode)) return;
    _locale = locale;
    await _prefs.setString(_localeKey, locale.languageCode);
    notifyListeners();
  }

  String translate(String key) {
    return AppTranslations.translations[_locale.languageCode]?[key] ?? key;
  }
}
