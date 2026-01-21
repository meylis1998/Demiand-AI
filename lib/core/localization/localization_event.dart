part of 'localization_bloc.dart';

/// Base class for localization events
sealed class LocalizationEvent extends Equatable {
  const LocalizationEvent();

  @override
  List<Object?> get props => [];
}

/// Event to change the application locale
class ChangeLocaleEvent extends LocalizationEvent {
  /// Creates a ChangeLocaleEvent
  const ChangeLocaleEvent(this.locale);

  /// The new locale
  final Locale locale;

  @override
  List<Object?> get props => [locale];
}

/// Event to load the saved locale from storage
class LoadSavedLocaleEvent extends LocalizationEvent {
  /// Creates a LoadSavedLocaleEvent
  const LoadSavedLocaleEvent();
}
