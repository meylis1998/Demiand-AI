part of 'login_cubit.dart';

/// State for login form
class LoginState extends Equatable {
  /// Creates a LoginState
  const LoginState({
    this.email = '',
    this.password = '',
    this.emailError,
    this.passwordError,
    this.obscurePassword = true,
  });

  /// Email field value
  final String email;

  /// Password field value
  final String password;

  /// Email validation error
  final String? emailError;

  /// Password validation error
  final String? passwordError;

  /// Whether password is obscured
  final bool obscurePassword;

  /// Whether form is valid
  bool get isValid =>
      email.isNotEmpty &&
      password.isNotEmpty &&
      emailError == null &&
      passwordError == null;

  /// Creates a copy with updated fields
  LoginState copyWith({
    String? email,
    String? password,
    String? emailError,
    String? passwordError,
    bool? obscurePassword,
    bool clearEmailError = false,
    bool clearPasswordError = false,
  }) {
    return LoginState(
      email: email ?? this.email,
      password: password ?? this.password,
      emailError: clearEmailError ? null : (emailError ?? this.emailError),
      passwordError:
          clearPasswordError ? null : (passwordError ?? this.passwordError),
      obscurePassword: obscurePassword ?? this.obscurePassword,
    );
  }

  @override
  List<Object?> get props => [
        email,
        password,
        emailError,
        passwordError,
        obscurePassword,
      ];
}
