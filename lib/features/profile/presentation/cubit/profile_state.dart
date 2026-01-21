import 'package:demiand_ai/features/auth/domain/entities/auth_user.dart';
import 'package:demiand_ai/features/profile/domain/entities/user_preferences.dart';
import 'package:demiand_ai/features/profile/domain/repositories/profile_repository.dart';
import 'package:equatable/equatable.dart';

/// Status of profile operations
enum ProfileStatus {
  /// Initial state
  initial,

  /// Loading data
  loading,

  /// Data loaded successfully
  loaded,

  /// Error occurred
  error,

  /// Updating profile
  updating,

  /// Update successful
  updateSuccess,
}

/// Profile state
class ProfileState extends Equatable {
  /// Creates a ProfileState
  const ProfileState({
    this.status = ProfileStatus.initial,
    this.user,
    this.preferences,
    this.stats,
    this.errorMessage,
  });

  /// Creates initial state
  const ProfileState.initial() : this();

  /// Current status
  final ProfileStatus status;

  /// Current user
  final AuthUser? user;

  /// User preferences
  final UserPreferences? preferences;

  /// User statistics
  final UserStats? stats;

  /// Error message
  final String? errorMessage;

  /// Whether loading
  bool get isLoading =>
      status == ProfileStatus.loading || status == ProfileStatus.updating;

  /// Whether has error
  bool get hasError => status == ProfileStatus.error && errorMessage != null;

  /// Creates a copy with updated fields
  ProfileState copyWith({
    ProfileStatus? status,
    AuthUser? user,
    UserPreferences? preferences,
    UserStats? stats,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ProfileState(
      status: status ?? this.status,
      user: user ?? this.user,
      preferences: preferences ?? this.preferences,
      stats: stats ?? this.stats,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        status,
        user,
        preferences,
        stats,
        errorMessage,
      ];
}
