part of 'register_cubit.dart';

/// State for registration form
class RegisterState extends Equatable {
  /// Creates a RegisterState
  const RegisterState({
    this.name = '',
    this.email = '',
    this.password = '',
    this.confirmPassword = '',
    this.phoneNumber = '',
    this.nameError,
    this.emailError,
    this.passwordError,
    this.confirmPasswordError,
    this.phoneError,
    this.termsError,
    this.obscurePassword = true,
    this.obscureConfirmPassword = true,
    this.termsAccepted = false,
  });

  /// Name field value
  final String name;

  /// Email field value
  final String email;

  /// Password field value
  final String password;

  /// Confirm password field value
  final String confirmPassword;

  /// Phone number field value
  final String phoneNumber;

  /// Name validation error
  final String? nameError;

  /// Email validation error
  final String? emailError;

  /// Password validation error
  final String? passwordError;

  /// Confirm password validation error
  final String? confirmPasswordError;

  /// Phone number validation error
  final String? phoneError;

  /// Terms acceptance error
  final String? termsError;

  /// Whether password is obscured
  final bool obscurePassword;

  /// Whether confirm password is obscured
  final bool obscureConfirmPassword;

  /// Whether terms are accepted
  final bool termsAccepted;

  /// Whether form is valid
  bool get isValid =>
      name.isNotEmpty &&
      email.isNotEmpty &&
      password.isNotEmpty &&
      confirmPassword.isNotEmpty &&
      termsAccepted &&
      nameError == null &&
      emailError == null &&
      passwordError == null &&
      confirmPasswordError == null &&
      phoneError == null;

  /// Creates a copy with updated fields
  RegisterState copyWith({
    String? name,
    String? email,
    String? password,
    String? confirmPassword,
    String? phoneNumber,
    String? nameError,
    String? emailError,
    String? passwordError,
    String? confirmPasswordError,
    String? phoneError,
    String? termsError,
    bool? obscurePassword,
    bool? obscureConfirmPassword,
    bool? termsAccepted,
    bool clearNameError = false,
    bool clearEmailError = false,
    bool clearPasswordError = false,
    bool clearConfirmPasswordError = false,
    bool clearPhoneError = false,
    bool clearTermsError = false,
  }) {
    return RegisterState(
      name: name ?? this.name,
      email: email ?? this.email,
      password: password ?? this.password,
      confirmPassword: confirmPassword ?? this.confirmPassword,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      nameError: clearNameError ? null : (nameError ?? this.nameError),
      emailError: clearEmailError ? null : (emailError ?? this.emailError),
      passwordError:
          clearPasswordError ? null : (passwordError ?? this.passwordError),
      confirmPasswordError: clearConfirmPasswordError
          ? null
          : (confirmPasswordError ?? this.confirmPasswordError),
      phoneError: clearPhoneError ? null : (phoneError ?? this.phoneError),
      termsError: clearTermsError ? null : (termsError ?? this.termsError),
      obscurePassword: obscurePassword ?? this.obscurePassword,
      obscureConfirmPassword:
          obscureConfirmPassword ?? this.obscureConfirmPassword,
      termsAccepted: termsAccepted ?? this.termsAccepted,
    );
  }

  @override
  List<Object?> get props => [
        name,
        email,
        password,
        confirmPassword,
        phoneNumber,
        nameError,
        emailError,
        passwordError,
        confirmPasswordError,
        phoneError,
        termsError,
        obscurePassword,
        obscureConfirmPassword,
        termsAccepted,
      ];
}
