import 'package:bloc_test/bloc_test.dart';
import 'package:demiand_ai/features/auth/presentation/cubit/login_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LoginCubit', () {
    late LoginCubit cubit;

    setUp(() {
      cubit = LoginCubit();
    });

    tearDown(() {
      cubit.close();
    });

    test('initial state is correct', () {
      expect(cubit.state, const LoginState());
      expect(cubit.state.email, '');
      expect(cubit.state.password, '');
      expect(cubit.state.emailError, isNull);
      expect(cubit.state.passwordError, isNull);
      expect(cubit.state.obscurePassword, true);
      expect(cubit.state.isValid, false);
    });

    group('emailChanged', () {
      blocTest<LoginCubit, LoginState>(
        'emits state with updated email when valid email is entered',
        build: () => LoginCubit(),
        act: (cubit) => cubit.emailChanged('test@example.com'),
        expect: () => [
          const LoginState(email: 'test@example.com'),
        ],
      );

      blocTest<LoginCubit, LoginState>(
        'emits state with error when email is empty',
        build: () => LoginCubit(),
        act: (cubit) => cubit.emailChanged(''),
        expect: () => [
          const LoginState(email: '', emailError: 'Email is required'),
        ],
      );

      blocTest<LoginCubit, LoginState>(
        'emits state with error when email is invalid',
        build: () => LoginCubit(),
        act: (cubit) => cubit.emailChanged('invalid-email'),
        expect: () => [
          const LoginState(
              email: 'invalid-email', emailError: 'Please enter a valid email'),
        ],
      );

      blocTest<LoginCubit, LoginState>(
        'clears error when valid email is entered after invalid',
        build: () => LoginCubit(),
        act: (cubit) {
          cubit.emailChanged('invalid');
          cubit.emailChanged('valid@example.com');
        },
        expect: () => [
          const LoginState(
              email: 'invalid', emailError: 'Please enter a valid email'),
          const LoginState(email: 'valid@example.com'),
        ],
      );
    });

    group('passwordChanged', () {
      blocTest<LoginCubit, LoginState>(
        'emits state with updated password when valid password is entered',
        build: () => LoginCubit(),
        act: (cubit) => cubit.passwordChanged('password123'),
        expect: () => [
          const LoginState(password: 'password123'),
        ],
      );

      blocTest<LoginCubit, LoginState>(
        'emits state with error when password is empty',
        build: () => LoginCubit(),
        act: (cubit) => cubit.passwordChanged(''),
        expect: () => [
          const LoginState(password: '', passwordError: 'Password is required'),
        ],
      );

      blocTest<LoginCubit, LoginState>(
        'emits state with error when password is too short',
        build: () => LoginCubit(),
        act: (cubit) => cubit.passwordChanged('12345'),
        expect: () => [
          const LoginState(
            password: '12345',
            passwordError: 'Password must be at least 6 characters',
          ),
        ],
      );

      blocTest<LoginCubit, LoginState>(
        'clears error when valid password is entered after invalid',
        build: () => LoginCubit(),
        act: (cubit) {
          cubit.passwordChanged('123');
          cubit.passwordChanged('password123');
        },
        expect: () => [
          const LoginState(
            password: '123',
            passwordError: 'Password must be at least 6 characters',
          ),
          const LoginState(password: 'password123'),
        ],
      );
    });

    group('togglePasswordVisibility', () {
      blocTest<LoginCubit, LoginState>(
        'toggles obscurePassword from true to false',
        build: () => LoginCubit(),
        act: (cubit) => cubit.togglePasswordVisibility(),
        expect: () => [
          const LoginState(obscurePassword: false),
        ],
      );

      blocTest<LoginCubit, LoginState>(
        'toggles obscurePassword from false to true',
        build: () => LoginCubit(),
        seed: () => const LoginState(obscurePassword: false),
        act: (cubit) => cubit.togglePasswordVisibility(),
        expect: () => [
          const LoginState(obscurePassword: true),
        ],
      );
    });

    group('validate', () {
      test('returns false and emits errors when both fields are empty', () {
        final result = cubit.validate();

        expect(result, false);
        expect(cubit.state.emailError, 'Email is required');
        expect(cubit.state.passwordError, 'Password is required');
      });

      test('returns false and emits errors when email is invalid', () {
        cubit.emailChanged('invalid-email');
        cubit.passwordChanged('password123');

        final result = cubit.validate();

        expect(result, false);
        expect(cubit.state.emailError, 'Please enter a valid email');
        expect(cubit.state.passwordError, isNull);
      });

      test('returns false and emits errors when password is too short', () {
        cubit.emailChanged('test@example.com');
        cubit.passwordChanged('123');

        final result = cubit.validate();

        expect(result, false);
        expect(cubit.state.emailError, isNull);
        expect(cubit.state.passwordError, 'Password must be at least 6 characters');
      });

      test('returns true when both fields are valid', () {
        cubit.emailChanged('test@example.com');
        cubit.passwordChanged('password123');

        final result = cubit.validate();

        expect(result, true);
        expect(cubit.state.emailError, isNull);
        expect(cubit.state.passwordError, isNull);
      });
    });

    group('reset', () {
      blocTest<LoginCubit, LoginState>(
        'resets state to initial values',
        build: () => LoginCubit(),
        seed: () => const LoginState(
          email: 'test@example.com',
          password: 'password123',
          emailError: 'Error',
          passwordError: 'Error',
          obscurePassword: false,
        ),
        act: (cubit) => cubit.reset(),
        expect: () => [
          const LoginState(),
        ],
      );
    });

    group('isValid', () {
      test('returns false when email is empty', () {
        cubit.passwordChanged('password123');
        expect(cubit.state.isValid, false);
      });

      test('returns false when password is empty', () {
        cubit.emailChanged('test@example.com');
        expect(cubit.state.isValid, false);
      });

      test('returns false when there are validation errors', () {
        cubit.emailChanged('invalid-email');
        cubit.passwordChanged('password123');
        expect(cubit.state.isValid, false);
      });

      test('returns true when both fields are valid and no errors', () {
        cubit.emailChanged('test@example.com');
        cubit.passwordChanged('password123');
        expect(cubit.state.isValid, true);
      });
    });
  });

  group('LoginState', () {
    test('supports value equality', () {
      const state1 = LoginState(email: 'test@test.com', password: '123456');
      const state2 = LoginState(email: 'test@test.com', password: '123456');
      expect(state1, state2);
    });

    test('copyWith returns same state when no changes', () {
      const state = LoginState(email: 'test@test.com', password: '123456');
      expect(state.copyWith(), state);
    });

    test('copyWith updates specified fields', () {
      const state = LoginState();
      final newState = state.copyWith(
        email: 'new@test.com',
        password: 'newpass',
        obscurePassword: false,
      );

      expect(newState.email, 'new@test.com');
      expect(newState.password, 'newpass');
      expect(newState.obscurePassword, false);
    });

    test('copyWith clearEmailError removes email error', () {
      const state = LoginState(emailError: 'Error');
      final newState = state.copyWith(clearEmailError: true);
      expect(newState.emailError, isNull);
    });

    test('copyWith clearPasswordError removes password error', () {
      const state = LoginState(passwordError: 'Error');
      final newState = state.copyWith(clearPasswordError: true);
      expect(newState.passwordError, isNull);
    });
  });
}
