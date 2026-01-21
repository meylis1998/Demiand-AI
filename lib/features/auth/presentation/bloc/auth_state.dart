import 'package:demiand_ai/features/auth/domain/entities/auth_user.dart';
import 'package:equatable/equatable.dart';

/// Enum representing auth status
enum AuthStatus {
  /// Initial state, auth status unknown
  unknown,

  /// Currently checking auth status
  loading,

  /// User is authenticated
  authenticated,

  /// User is not authenticated
  unauthenticated,
}

/// Auth state
class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.unknown,
    this.user,
    this.errorMessage,
    this.isLoading = false,
  });

  /// Creates initial state
  const AuthState.initial()
      : status = AuthStatus.unknown,
        user = null,
        errorMessage = null,
        isLoading = false;

  /// Creates loading state
  const AuthState.loading()
      : status = AuthStatus.loading,
        user = null,
        errorMessage = null,
        isLoading = true;

  /// Creates authenticated state
  const AuthState.authenticated(AuthUser this.user)
      : status = AuthStatus.authenticated,
        errorMessage = null,
        isLoading = false;

  /// Creates unauthenticated state
  const AuthState.unauthenticated({this.errorMessage})
      : status = AuthStatus.unauthenticated,
        user = null,
        isLoading = false;

  /// Current auth status
  final AuthStatus status;

  /// Current authenticated user
  final AuthUser? user;

  /// Error message if any
  final String? errorMessage;

  /// Whether an operation is in progress
  final bool isLoading;

  /// Whether user is authenticated
  bool get isAuthenticated => status == AuthStatus.authenticated && user != null;

  /// Creates a copy with updated fields
  AuthState copyWith({
    AuthStatus? status,
    AuthUser? user,
    String? errorMessage,
    bool? isLoading,
    bool clearError = false,
    bool clearUser = false,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: clearUser ? null : (user ?? this.user),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  List<Object?> get props => [status, user, errorMessage, isLoading];
}
