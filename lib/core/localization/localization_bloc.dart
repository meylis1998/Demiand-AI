import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'localization_event.dart';
part 'localization_state.dart';

/// BLoC for managing application locale
class LocalizationBloc extends Bloc<LocalizationEvent, LocalizationState> {
  /// Creates a LocalizationBloc
  LocalizationBloc() : super(const LocalizationState(Locale('en'))) {
    on<ChangeLocaleEvent>(_onChangeLocale);
    on<LoadSavedLocaleEvent>(_onLoadSavedLocale);
  }

  static const _localeKey = 'app_locale';

  Future<void> _onChangeLocale(
    ChangeLocaleEvent event,
    Emitter<LocalizationState> emit,
  ) async {
    emit(LocalizationState(event.locale));

    // Save locale to SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_localeKey, event.locale.languageCode);

    // Initialize date formatting for the locale
    try {
      await initializeDateFormatting(event.locale.languageCode);
    } catch (e) {
      // Fallback to English if locale not supported
      await initializeDateFormatting('en');
    }
  }

  Future<void> _onLoadSavedLocale(
    LoadSavedLocaleEvent event,
    Emitter<LocalizationState> emit,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final savedLocale = prefs.getString(_localeKey);

    if (savedLocale != null) {
      final locale = Locale(savedLocale);
      emit(LocalizationState(locale));

      try {
        await initializeDateFormatting(savedLocale);
      } catch (e) {
        await initializeDateFormatting('en');
      }
    }
  }
}
