import 'package:demiand_ai/core/utils/validators.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'register_state.dart';

/// Cubit for managing registration form state
class RegisterCubit extends Cubit<RegisterState> {
  /// Creates a RegisterCubit
  RegisterCubit() : super(const RegisterState());

  /// Updates name field
  void nameChanged(String name) {
    final nameError = _validateName(name);
    emit(state.copyWith(
      name: name,
      nameError: nameError,
      clearNameError: nameError == null,
    ));
  }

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
    final confirmPasswordError = _validateConfirmPassword(
      state.confirmPassword,
      password,
    );
    emit(state.copyWith(
      password: password,
      passwordError: passwordError,
      confirmPasswordError: confirmPasswordError,
      clearPasswordError: passwordError == null,
      clearConfirmPasswordError: confirmPasswordError == null,
    ));
  }

  /// Updates confirm password field
  void confirmPasswordChanged(String confirmPassword) {
    final confirmPasswordError = _validateConfirmPassword(
      confirmPassword,
      state.password,
    );
    emit(state.copyWith(
      confirmPassword: confirmPassword,
      confirmPasswordError: confirmPasswordError,
      clearConfirmPasswordError: confirmPasswordError == null,
    ));
  }

  /// Updates phone number field
  void phoneNumberChanged(String phoneNumber) {
    final phoneError = _validatePhoneNumber(phoneNumber);
    emit(state.copyWith(
      phoneNumber: phoneNumber,
      phoneError: phoneError,
      clearPhoneError: phoneError == null,
    ));
  }

  /// Toggles password visibility
  void togglePasswordVisibility() {
    emit(state.copyWith(obscurePassword: !state.obscurePassword));
  }

  /// Toggles confirm password visibility
  void toggleConfirmPasswordVisibility() {
    emit(state.copyWith(obscureConfirmPassword: !state.obscureConfirmPassword));
  }

  /// Toggles terms acceptance
  void toggleTermsAccepted() {
    emit(state.copyWith(termsAccepted: !state.termsAccepted));
  }

  /// Validates all fields and returns true if valid
  bool validate() {
    final nameError = _validateName(state.name);
    final emailError = _validateEmail(state.email);
    final passwordError = _validatePassword(state.password);
    final confirmPasswordError = _validateConfirmPassword(
      state.confirmPassword,
      state.password,
    );
    final phoneError = _validatePhoneNumber(state.phoneNumber);
    final termsError = state.termsAccepted ? null : 'You must accept the terms';

    emit(state.copyWith(
      nameError: nameError,
      emailError: emailError,
      passwordError: passwordError,
      confirmPasswordError: confirmPasswordError,
      phoneError: phoneError,
      termsError: termsError,
      clearNameError: nameError == null,
      clearEmailError: emailError == null,
      clearPasswordError: passwordError == null,
      clearConfirmPasswordError: confirmPasswordError == null,
      clearPhoneError: phoneError == null,
      clearTermsError: termsError == null,
    ));

    return nameError == null &&
        emailError == null &&
        passwordError == null &&
        confirmPasswordError == null &&
        phoneError == null &&
        termsError == null;
  }

  /// Resets the form
  void reset() {
    emit(const RegisterState());
  }

  String? _validateName(String name) {
    if (name.isEmpty) {
      return 'Name is required';
    }
    if (name.length < 2) {
      return 'Name must be at least 2 characters';
    }
    return null;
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
    if (password.length < 8) {
      return 'Password must be at least 8 characters';
    }
    if (!Validators.hasUppercase(password)) {
      return 'Password must contain an uppercase letter';
    }
    if (!Validators.hasLowercase(password)) {
      return 'Password must contain a lowercase letter';
    }
    if (!Validators.hasDigit(password)) {
      return 'Password must contain a number';
    }
    return null;
  }

  String? _validateConfirmPassword(String confirmPassword, String password) {
    if (confirmPassword.isEmpty) {
      return 'Please confirm your password';
    }
    if (confirmPassword != password) {
      return 'Passwords do not match';
    }
    return null;
  }

  String? _validatePhoneNumber(String phoneNumber) {
    if (phoneNumber.isEmpty) {
      return null; // Phone is optional
    }
    if (!Validators.isValidPhoneNumber(phoneNumber)) {
      return 'Please enter a valid phone number';
    }
    return null;
  }
}
