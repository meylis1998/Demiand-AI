import 'dart:async';

import 'package:demiand_ai/features/auth/domain/entities/auth_token.dart';
import 'package:demiand_ai/features/auth/domain/usecases/check_auth_status_usecase.dart';
import 'package:demiand_ai/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:demiand_ai/features/auth/domain/usecases/login_usecase.dart';
import 'package:demiand_ai/features/auth/domain/usecases/logout_usecase.dart';
import 'package:demiand_ai/features/auth/domain/usecases/register_usecase.dart';
import 'package:demiand_ai/features/auth/domain/usecases/reset_password_usecase.dart';
import 'package:demiand_ai/features/auth/presentation/bloc/auth_event.dart';
import 'package:demiand_ai/features/auth/presentation/bloc/auth_state.dart';
import 'package:demiand_ai/shared/domain/usecases/usecase.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// BLoC for managing authentication state
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  /// Creates an AuthBloc
  AuthBloc({
    required LoginUseCase loginUseCase,
    required RegisterUseCase registerUseCase,
    required LogoutUseCase logoutUseCase,
    required CheckAuthStatusUseCase checkAuthStatusUseCase,
    required GetCurrentUserUseCase getCurrentUserUseCase,
    required SendPasswordResetEmailUseCase sendPasswordResetEmailUseCase,
  })  : _loginUseCase = loginUseCase,
        _registerUseCase = registerUseCase,
        _logoutUseCase = logoutUseCase,
        _checkAuthStatusUseCase = checkAuthStatusUseCase,
        _getCurrentUserUseCase = getCurrentUserUseCase,
        _sendPasswordResetEmailUseCase = sendPasswordResetEmailUseCase,
        super(const AuthState.initial()) {
    on<AuthCheckRequested>(_onCheckRequested);
    on<AuthLoginRequested>(_onLoginRequested);
    on<AuthRegisterRequested>(_onRegisterRequested);
    on<AuthLogoutRequested>(_onLogoutRequested);
    on<AuthPasswordResetRequested>(_onPasswordResetRequested);
    on<AuthUserRefreshRequested>(_onUserRefreshRequested);
  }

  final LoginUseCase _loginUseCase;
  final RegisterUseCase _registerUseCase;
  final LogoutUseCase _logoutUseCase;
  final CheckAuthStatusUseCase _checkAuthStatusUseCase;
  final GetCurrentUserUseCase _getCurrentUserUseCase;
  final SendPasswordResetEmailUseCase _sendPasswordResetEmailUseCase;

  Future<void> _onCheckRequested(
    AuthCheckRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthState.loading());

    final isAuthenticated = await _checkAuthStatusUseCase();

    if (isAuthenticated) {
      final result = await _getCurrentUserUseCase(const NoParams());
      result.fold(
        (failure) =>
            emit(AuthState.unauthenticated(errorMessage: failure.message)),
        (user) {
          if (user != null) {
            emit(AuthState.authenticated(user));
          } else {
            emit(const AuthState.unauthenticated());
          }
        },
      );
    } else {
      emit(const AuthState.unauthenticated());
    }
  }

  Future<void> _onLoginRequested(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearError: true));

    final credentials = AuthCredentials(
      email: event.email,
      password: event.password,
    );

    final result = await _loginUseCase(credentials);

    result.fold(
      (failure) =>
          emit(AuthState.unauthenticated(errorMessage: failure.message)),
      (user) => emit(AuthState.authenticated(user)),
    );
  }

  Future<void> _onRegisterRequested(
    AuthRegisterRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearError: true));

    final registrationData = RegistrationData(
      email: event.email,
      password: event.password,
      name: event.name,
      phoneNumber: event.phoneNumber,
    );

    final result = await _registerUseCase(registrationData);

    result.fold(
      (failure) =>
          emit(AuthState.unauthenticated(errorMessage: failure.message)),
      (user) => emit(AuthState.authenticated(user)),
    );
  }

  Future<void> _onLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(isLoading: true));

    final result = await _logoutUseCase(const NoParams());

    result.fold(
      (failure) => emit(state.copyWith(
        isLoading: false,
        errorMessage: failure.message,
      )),
      (_) => emit(const AuthState.unauthenticated()),
    );
  }

  Future<void> _onPasswordResetRequested(
    AuthPasswordResetRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearError: true));

    final result = await _sendPasswordResetEmailUseCase(event.email);

    result.fold(
      (failure) => emit(state.copyWith(
        isLoading: false,
        errorMessage: failure.message,
      )),
      (_) => emit(state.copyWith(isLoading: false)),
    );
  }

  Future<void> _onUserRefreshRequested(
    AuthUserRefreshRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (!state.isAuthenticated) return;

    final result = await _getCurrentUserUseCase(const NoParams());

    result.fold(
      (failure) {
        // Don't change auth state on refresh failure
      },
      (user) {
        if (user != null) {
          emit(AuthState.authenticated(user));
        }
      },
    );
  }
}
