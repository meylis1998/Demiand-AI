import 'package:flutter/material.dart';

import 'app_localizations.dart';

/// Delegate for loading AppLocalizations
class AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  /// Creates an AppLocalizationsDelegate
  const AppLocalizationsDelegate();

  /// Supported language codes
  static const supportedLanguages = ['en', 'ru'];

  @override
  bool isSupported(Locale locale) =>
      supportedLanguages.contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async {
    final localizations = AppLocalizations(locale);
    await localizations.load();
    return localizations;
  }

  @override
  bool shouldReload(covariant LocalizationsDelegate<AppLocalizations> old) =>
      true;
}
