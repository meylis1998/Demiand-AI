import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Custom localization class that loads translations from JSON files
class AppLocalizations {
  /// Creates an AppLocalizations instance
  AppLocalizations(this.locale);

  /// The current locale
  final Locale locale;

  Map<String, String>? _localizedStrings;

  /// Gets the AppLocalizations instance from context
  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  /// Loads the JSON translation file for the current locale
  Future<bool> load() async {
    try {
      final jsonString = await rootBundle.loadString(
        'assets/i18n/${locale.languageCode}.json',
      );
      final Map<String, dynamic> jsonMap =
          json.decode(jsonString) as Map<String, dynamic>;
      _localizedStrings = jsonMap.map(
        (key, value) => MapEntry(key, value.toString()),
      );
      return true;
    } catch (e) {
      debugPrint('Error loading locale ${locale.languageCode}: $e');
      return false;
    }
  }

  /// Translates a key to the localized string
  ///
  /// Supports argument interpolation with {argName} syntax
  String translate(String key, {Map<String, dynamic>? args}) {
    var translation = _localizedStrings?[key] ?? key;

    if (args != null) {
      args.forEach((argKey, argValue) {
        translation = translation.replaceAll('{$argKey}', argValue.toString());
      });
    }

    return translation;
  }

  /// Static helper method for translating from context
  static String tr(
    String key,
    BuildContext context, {
    Map<String, dynamic>? args,
  }) {
    return AppLocalizations.of(context).translate(key, args: args);
  }
}

/// Extension on BuildContext for easier access to translations
extension LocalizationExtension on BuildContext {
  /// Gets the AppLocalizations instance
  AppLocalizations get l10n => AppLocalizations.of(this);

  /// Translates a key
  String tr(String key, {Map<String, dynamic>? args}) {
    return AppLocalizations.of(this).translate(key, args: args);
  }
}
