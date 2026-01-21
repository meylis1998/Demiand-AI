import 'package:demiand_ai/core/utils/validators.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'login_state.dart';

/// Cubit for managing login form state
class LoginCubit extends Cubit<LoginState> {
  /// Creates a LoginCubit
  LoginCubit() : super(const LoginState());

  /// Updates email field
  void emailChanged(String email) {
    final emailError = _validateEmail(email);
    emit(state.copyWith(
      email: email,
      emailError: emailError,
      clearEmailError: emailError == null,
    ));
  }

  /// Updates password field
  void passwordChanged(String password) {
    final passwordError = _validatePassword(password);
    emit(state.copyWith(
      password: password,
      passwordError: passwordError,
      clearPasswordError: passwordError == null,
    ));
  }

  /// Toggles password visibility
  void togglePasswordVisibility() {
    emit(state.copyWith(obscurePassword: !state.obscurePassword));
  }

  /// Validates all fields and returns true if valid
  bool validate() {
    final emailError = _validateEmail(state.email);
    final passwordError = _validatePassword(state.password);

    emit(state.copyWith(
      emailError: emailError,
      passwordError: passwordError,
      clearEmailError: emailError == null,
      clearPasswordError: passwordError == null,
    ));

    return emailError == null && passwordError == null;
  }

  /// Resets the form
  void reset() {
    emit(const LoginState());
  }

  String? _validateEmail(String email) {
    if (email.isEmpty) {
      return 'Email is required';
    }
    if (!Validators.isValidEmail(email)) {
      return 'Please enter a valid email';
    }
    return null;
  }

  String? _validatePassword(String password) {
    if (password.isEmpty) {
      return 'Password is required';
    }
    if (password.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }
}
