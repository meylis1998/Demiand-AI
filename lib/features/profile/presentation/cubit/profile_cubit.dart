import 'package:demiand_ai/features/profile/domain/entities/user_preferences.dart';
import 'package:demiand_ai/features/profile/domain/usecases/get_preferences_usecase.dart';
import 'package:demiand_ai/features/profile/domain/usecases/get_profile_usecase.dart';
import 'package:demiand_ai/features/profile/domain/usecases/get_user_stats_usecase.dart';
import 'package:demiand_ai/features/profile/domain/usecases/update_avatar_usecase.dart';
import 'package:demiand_ai/features/profile/domain/usecases/update_preferences_usecase.dart';
import 'package:demiand_ai/features/profile/domain/usecases/update_profile_usecase.dart';
import 'package:demiand_ai/features/profile/presentation/cubit/profile_state.dart';
import 'package:demiand_ai/shared/domain/usecases/usecase.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Cubit for managing profile state
class ProfileCubit extends Cubit<ProfileState> {
  /// Creates a ProfileCubit
  ProfileCubit({
    required GetProfileUseCase getProfileUseCase,
    required UpdateProfileUseCase updateProfileUseCase,
    required GetPreferencesUseCase getPreferencesUseCase,
    required UpdatePreferencesUseCase updatePreferencesUseCase,
    required GetUserStatsUseCase getUserStatsUseCase,
    required UpdateAvatarUseCase updateAvatarUseCase,
    required DeleteAvatarUseCase deleteAvatarUseCase,
  })  : _getProfileUseCase = getProfileUseCase,
        _updateProfileUseCase = updateProfileUseCase,
        _getPreferencesUseCase = getPreferencesUseCase,
        _updatePreferencesUseCase = updatePreferencesUseCase,
        _getUserStatsUseCase = getUserStatsUseCase,
        _updateAvatarUseCase = updateAvatarUseCase,
        _deleteAvatarUseCase = deleteAvatarUseCase,
        super(const ProfileState.initial());

  final GetProfileUseCase _getProfileUseCase;
  final UpdateProfileUseCase _updateProfileUseCase;
  final GetPreferencesUseCase _getPreferencesUseCase;
  final UpdatePreferencesUseCase _updatePreferencesUseCase;
  final GetUserStatsUseCase _getUserStatsUseCase;
  final UpdateAvatarUseCase _updateAvatarUseCase;
  final DeleteAvatarUseCase _deleteAvatarUseCase;

  /// Loads the profile data
  Future<void> loadProfile() async {
    emit(state.copyWith(status: ProfileStatus.loading, clearError: true));

    final result = await _getProfileUseCase(const NoParams());

    result.fold(
      (failure) => emit(state.copyWith(
        status: ProfileStatus.error,
        errorMessage: failure.message,
      )),
      (user) => emit(state.copyWith(
        status: ProfileStatus.loaded,
        user: user,
      )),
    );
  }

  /// Loads user preferences
  Future<void> loadPreferences() async {
    final result = await _getPreferencesUseCase(const NoParams());

    result.fold(
      (failure) {
        // Don't fail completely, just log
      },
      (preferences) => emit(state.copyWith(preferences: preferences)),
    );
  }

  /// Loads user statistics
  Future<void> loadStats() async {
    final result = await _getUserStatsUseCase(const NoParams());

    result.fold(
      (failure) {
        // Don't fail completely, just log
      },
      (stats) => emit(state.copyWith(stats: stats)),
    );
  }

  /// Loads all profile data
  Future<void> loadAll() async {
    emit(state.copyWith(status: ProfileStatus.loading, clearError: true));

    final profileResult = await _getProfileUseCase(const NoParams());

    await profileResult.fold(
      (failure) async => emit(state.copyWith(
        status: ProfileStatus.error,
        errorMessage: failure.message,
      )),
      (user) async {
        emit(state.copyWith(user: user));

        // Load preferences and stats in parallel
        final preferencesResult = await _getPreferencesUseCase(
          const NoParams(),
        );
        final statsResult = await _getUserStatsUseCase(const NoParams());

        var newState = state.copyWith(status: ProfileStatus.loaded);

        preferencesResult.fold(
          (failure) {},
          (preferences) =>
              newState = newState.copyWith(preferences: preferences),
        );

        statsResult.fold(
          (failure) {},
          (stats) => newState = newState.copyWith(stats: stats),
        );

        emit(newState);
      },
    );
  }

  /// Updates the user profile
  Future<void> updateProfile({
    String? name,
    String? phoneNumber,
  }) async {
    emit(state.copyWith(status: ProfileStatus.updating, clearError: true));

    final result = await _updateProfileUseCase(
      UpdateProfileParams(name: name, phoneNumber: phoneNumber),
    );

    result.fold(
      (failure) => emit(state.copyWith(
        status: ProfileStatus.error,
        errorMessage: failure.message,
      )),
      (user) => emit(state.copyWith(
        status: ProfileStatus.updateSuccess,
        user: user,
      )),
    );
  }

  /// Updates user preferences
  Future<void> updatePreferences(UserPreferences preferences) async {
    emit(state.copyWith(status: ProfileStatus.updating, clearError: true));

    final result = await _updatePreferencesUseCase(preferences);

    result.fold(
      (failure) => emit(state.copyWith(
        status: ProfileStatus.error,
        errorMessage: failure.message,
      )),
      (prefs) => emit(state.copyWith(
        status: ProfileStatus.updateSuccess,
        preferences: prefs,
      )),
    );
  }

  /// Updates the user's avatar
  Future<void> updateAvatar(String imagePath) async {
    emit(state.copyWith(status: ProfileStatus.updating, clearError: true));

    final result = await _updateAvatarUseCase(imagePath);

    result.fold(
      (failure) => emit(state.copyWith(
        status: ProfileStatus.error,
        errorMessage: failure.message,
      )),
      (avatarUrl) {
        final updatedUser = state.user?.copyWith(avatarUrl: avatarUrl);
        emit(state.copyWith(
          status: ProfileStatus.updateSuccess,
          user: updatedUser,
        ));
      },
    );
  }

  /// Deletes the user's avatar
  Future<void> deleteAvatar() async {
    emit(state.copyWith(status: ProfileStatus.updating, clearError: true));

    final result = await _deleteAvatarUseCase(const NoParams());

    result.fold(
      (failure) => emit(state.copyWith(
        status: ProfileStatus.error,
        errorMessage: failure.message,
      )),
      (_) {
        final updatedUser = state.user?.copyWith(clearAvatarUrl: true);
        emit(state.copyWith(
          status: ProfileStatus.updateSuccess,
          user: updatedUser,
        ));
      },
    );
  }

  /// Toggles dark mode
  void toggleDarkMode() {
    final currentPrefs = state.preferences ?? const UserPreferences.defaults();
    final newPrefs = currentPrefs.copyWith(isDarkMode: !currentPrefs.isDarkMode);
    updatePreferences(newPrefs);
  }

  /// Toggles notifications
  void toggleNotifications() {
    final currentPrefs = state.preferences ?? const UserPreferences.defaults();
    final newPrefs = currentPrefs.copyWith(
      notificationsEnabled: !currentPrefs.notificationsEnabled,
    );
    updatePreferences(newPrefs);
  }

  /// Clears any error state
  void clearError() {
    emit(state.copyWith(clearError: true));
  }
}
