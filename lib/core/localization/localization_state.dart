part of 'localization_bloc.dart';

/// State for localization
class LocalizationState extends Equatable {
  /// Creates a LocalizationState
  const LocalizationState(this.locale);

  /// The current locale
  final Locale locale;

  @override
  List<Object?> get props => [locale];
}
