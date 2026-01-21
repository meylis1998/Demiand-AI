import 'package:bloc_test/bloc_test.dart';
import 'package:demiand_ai/features/auth/presentation/cubit/register_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('RegisterCubit', () {
    late RegisterCubit cubit;

    setUp(() {
      cubit = RegisterCubit();
    });

    tearDown(() {
      cubit.close();
    });

    test('initial state is correct', () {
      expect(cubit.state, const RegisterState());
      expect(cubit.state.name, '');
      expect(cubit.state.email, '');
      expect(cubit.state.password, '');
      expect(cubit.state.confirmPassword, '');
      expect(cubit.state.phoneNumber, '');
      expect(cubit.state.termsAccepted, false);
      expect(cubit.state.obscurePassword, true);
      expect(cubit.state.obscureConfirmPassword, true);
      expect(cubit.state.isValid, false);
    });

    group('nameChanged', () {
      blocTest<RegisterCubit, RegisterState>(
        'emits state with updated name when valid name is entered',
        build: () => RegisterCubit(),
        act: (cubit) => cubit.nameChanged('John Doe'),
        expect: () => [
          const RegisterState(name: 'John Doe'),
        ],
      );

      blocTest<RegisterCubit, RegisterState>(
        'emits state with error when name is empty',
        build: () => RegisterCubit(),
        act: (cubit) => cubit.nameChanged(''),
        expect: () => [
          const RegisterState(name: '', nameError: 'Name is required'),
        ],
      );

      blocTest<RegisterCubit, RegisterState>(
        'emits state with error when name is too short',
        build: () => RegisterCubit(),
        act: (cubit) => cubit.nameChanged('A'),
        expect: () => [
          const RegisterState(
            name: 'A',
            nameError: 'Name must be at least 2 characters',
          ),
        ],
      );
    });

    group('emailChanged', () {
      blocTest<RegisterCubit, RegisterState>(
        'emits state with updated email when valid email is entered',
        build: () => RegisterCubit(),
        act: (cubit) => cubit.emailChanged('test@example.com'),
        expect: () => [
          const RegisterState(email: 'test@example.com'),
        ],
      );

      blocTest<RegisterCubit, RegisterState>(
        'emits state with error when email is invalid',
        build: () => RegisterCubit(),
        act: (cubit) => cubit.emailChanged('invalid-email'),
        expect: () => [
          const RegisterState(
            email: 'invalid-email',
            emailError: 'Please enter a valid email',
          ),
        ],
      );
    });

    group('passwordChanged', () {
      blocTest<RegisterCubit, RegisterState>(
        'emits state with updated password when valid password is entered',
        build: () => RegisterCubit(),
        act: (cubit) => cubit.passwordChanged('Password123'),
        expect: () => [
          const RegisterState(
            password: 'Password123',
            confirmPasswordError: 'Please confirm your password',
          ),
        ],
      );

      blocTest<RegisterCubit, RegisterState>(
        'emits state with error when password is too short',
        build: () => RegisterCubit(),
        act: (cubit) => cubit.passwordChanged('Pass1'),
        expect: () => [
          const RegisterState(
            password: 'Pass1',
            passwordError: 'Password must be at least 8 characters',
            confirmPasswordError: 'Please confirm your password',
          ),
        ],
      );

      blocTest<RegisterCubit, RegisterState>(
        'emits state with error when password has no uppercase',
        build: () => RegisterCubit(),
        act: (cubit) => cubit.passwordChanged('password123'),
        expect: () => [
          const RegisterState(
            password: 'password123',
            passwordError: 'Password must contain an uppercase letter',
            confirmPasswordError: 'Please confirm your password',
          ),
        ],
      );

      blocTest<RegisterCubit, RegisterState>(
        'emits state with error when password has no lowercase',
        build: () => RegisterCubit(),
        act: (cubit) => cubit.passwordChanged('PASSWORD123'),
        expect: () => [
          const RegisterState(
            password: 'PASSWORD123',
            passwordError: 'Password must contain a lowercase letter',
            confirmPasswordError: 'Please confirm your password',
          ),
        ],
      );

      blocTest<RegisterCubit, RegisterState>(
        'emits state with error when password has no digit',
        build: () => RegisterCubit(),
        act: (cubit) => cubit.passwordChanged('Passwordabc'),
        expect: () => [
          const RegisterState(
            password: 'Passwordabc',
            passwordError: 'Password must contain a number',
            confirmPasswordError: 'Please confirm your password',
          ),
        ],
      );

      blocTest<RegisterCubit, RegisterState>(
        'updates confirm password error when password changes',
        build: () => RegisterCubit(),
        seed: () => const RegisterState(
          password: 'OldPassword1',
          confirmPassword: 'OldPassword1',
        ),
        act: (cubit) => cubit.passwordChanged('NewPassword1'),
        expect: () => [
          const RegisterState(
            password: 'NewPassword1',
            confirmPassword: 'OldPassword1',
            confirmPasswordError: 'Passwords do not match',
          ),
        ],
      );
    });

    group('confirmPasswordChanged', () {
      blocTest<RegisterCubit, RegisterState>(
        'emits state with updated confirm password when matching',
        build: () => RegisterCubit(),
        seed: () => const RegisterState(password: 'Password123'),
        act: (cubit) => cubit.confirmPasswordChanged('Password123'),
        expect: () => [
          const RegisterState(
            password: 'Password123',
            confirmPassword: 'Password123',
          ),
        ],
      );

      blocTest<RegisterCubit, RegisterState>(
        'emits state with error when confirm password is empty',
        build: () => RegisterCubit(),
        seed: () => const RegisterState(password: 'Password123'),
        act: (cubit) => cubit.confirmPasswordChanged(''),
        expect: () => [
          const RegisterState(
            password: 'Password123',
            confirmPassword: '',
            confirmPasswordError: 'Please confirm your password',
          ),
        ],
      );

      blocTest<RegisterCubit, RegisterState>(
        'emits state with error when passwords do not match',
        build: () => RegisterCubit(),
        seed: () => const RegisterState(password: 'Password123'),
        act: (cubit) => cubit.confirmPasswordChanged('DifferentPassword1'),
        expect: () => [
          const RegisterState(
            password: 'Password123',
            confirmPassword: 'DifferentPassword1',
            confirmPasswordError: 'Passwords do not match',
          ),
        ],
      );
    });

    group('phoneNumberChanged', () {
      blocTest<RegisterCubit, RegisterState>(
        'emits state with updated phone number when valid',
        build: () => RegisterCubit(),
        act: (cubit) => cubit.phoneNumberChanged('+1234567890'),
        expect: () => [
          const RegisterState(phoneNumber: '+1234567890'),
        ],
      );

      blocTest<RegisterCubit, RegisterState>(
        'emits state without error when phone is empty (optional)',
        build: () => RegisterCubit(),
        act: (cubit) => cubit.phoneNumberChanged(''),
        expect: () => [
          const RegisterState(phoneNumber: ''),
        ],
      );

      blocTest<RegisterCubit, RegisterState>(
        'emits state with error when phone is invalid',
        build: () => RegisterCubit(),
        act: (cubit) => cubit.phoneNumberChanged('123'),
        expect: () => [
          const RegisterState(
            phoneNumber: '123',
            phoneError: 'Please enter a valid phone number',
          ),
        ],
      );
    });

    group('togglePasswordVisibility', () {
      blocTest<RegisterCubit, RegisterState>(
        'toggles obscurePassword from true to false',
        build: () => RegisterCubit(),
        act: (cubit) => cubit.togglePasswordVisibility(),
        expect: () => [
          const RegisterState(obscurePassword: false),
        ],
      );
    });

    group('toggleConfirmPasswordVisibility', () {
      blocTest<RegisterCubit, RegisterState>(
        'toggles obscureConfirmPassword from true to false',
        build: () => RegisterCubit(),
        act: (cubit) => cubit.toggleConfirmPasswordVisibility(),
        expect: () => [
          const RegisterState(obscureConfirmPassword: false),
        ],
      );
    });

    group('toggleTermsAccepted', () {
      blocTest<RegisterCubit, RegisterState>(
        'toggles termsAccepted from false to true',
        build: () => RegisterCubit(),
        act: (cubit) => cubit.toggleTermsAccepted(),
        expect: () => [
          const RegisterState(termsAccepted: true),
        ],
      );

      blocTest<RegisterCubit, RegisterState>(
        'toggles termsAccepted from true to false',
        build: () => RegisterCubit(),
        seed: () => const RegisterState(termsAccepted: true),
        act: (cubit) => cubit.toggleTermsAccepted(),
        expect: () => [
          const RegisterState(termsAccepted: false),
        ],
      );
    });

    group('validate', () {
      test('returns false when all fields are empty', () {
        final result = cubit.validate();

        expect(result, false);
        expect(cubit.state.nameError, 'Name is required');
        expect(cubit.state.emailError, 'Email is required');
        expect(cubit.state.passwordError, 'Password is required');
        expect(cubit.state.confirmPasswordError, 'Please confirm your password');
        expect(cubit.state.termsError, 'You must accept the terms');
      });

      test('returns false when terms are not accepted', () {
        cubit.nameChanged('John Doe');
        cubit.emailChanged('test@example.com');
        cubit.passwordChanged('Password123');
        cubit.confirmPasswordChanged('Password123');

        final result = cubit.validate();

        expect(result, false);
        expect(cubit.state.termsError, 'You must accept the terms');
      });

      test('returns true when all fields are valid and terms accepted', () {
        cubit.nameChanged('John Doe');
        cubit.emailChanged('test@example.com');
        cubit.passwordChanged('Password123');
        cubit.confirmPasswordChanged('Password123');
        cubit.toggleTermsAccepted();

        final result = cubit.validate();

        expect(result, true);
        expect(cubit.state.nameError, isNull);
        expect(cubit.state.emailError, isNull);
        expect(cubit.state.passwordError, isNull);
        expect(cubit.state.confirmPasswordError, isNull);
        expect(cubit.state.termsError, isNull);
      });

      test('returns true with valid phone number', () {
        cubit.nameChanged('John Doe');
        cubit.emailChanged('test@example.com');
        cubit.passwordChanged('Password123');
        cubit.confirmPasswordChanged('Password123');
        cubit.phoneNumberChanged('+1234567890');
        cubit.toggleTermsAccepted();

        final result = cubit.validate();

        expect(result, true);
        expect(cubit.state.phoneError, isNull);
      });
    });

    group('reset', () {
      blocTest<RegisterCubit, RegisterState>(
        'resets state to initial values',
        build: () => RegisterCubit(),
        seed: () => const RegisterState(
          name: 'John',
          email: 'test@example.com',
          password: 'Password123',
          confirmPassword: 'Password123',
          phoneNumber: '+1234567890',
          termsAccepted: true,
          obscurePassword: false,
        ),
        act: (cubit) => cubit.reset(),
        expect: () => [
          const RegisterState(),
        ],
      );
    });

    group('isValid', () {
      test('returns false when any required field is empty', () {
        cubit.nameChanged('John Doe');
        cubit.emailChanged('test@example.com');
        cubit.passwordChanged('Password123');
        // Missing confirmPassword
        cubit.toggleTermsAccepted();
        expect(cubit.state.isValid, false);
      });

      test('returns false when terms not accepted', () {
        cubit.nameChanged('John Doe');
        cubit.emailChanged('test@example.com');
        cubit.passwordChanged('Password123');
        cubit.confirmPasswordChanged('Password123');
        // Terms not accepted
        expect(cubit.state.isValid, false);
      });

      test('returns true when all required fields valid and terms accepted', () {
        cubit.nameChanged('John Doe');
        cubit.emailChanged('test@example.com');
        cubit.passwordChanged('Password123');
        cubit.confirmPasswordChanged('Password123');
        cubit.toggleTermsAccepted();
        expect(cubit.state.isValid, true);
      });
    });
  });

  group('RegisterState', () {
    test('supports value equality', () {
      const state1 = RegisterState(name: 'John', email: 'test@test.com');
      const state2 = RegisterState(name: 'John', email: 'test@test.com');
      expect(state1, state2);
    });

    test('copyWith returns same state when no changes', () {
      const state = RegisterState(name: 'John', email: 'test@test.com');
      expect(state.copyWith(), state);
    });

    test('copyWith updates specified fields', () {
      const state = RegisterState();
      final newState = state.copyWith(
        name: 'Jane',
        email: 'jane@test.com',
        termsAccepted: true,
      );

      expect(newState.name, 'Jane');
      expect(newState.email, 'jane@test.com');
      expect(newState.termsAccepted, true);
    });

    test('copyWith clears errors correctly', () {
      const state = RegisterState(
        nameError: 'Error',
        emailError: 'Error',
        passwordError: 'Error',
        confirmPasswordError: 'Error',
        phoneError: 'Error',
        termsError: 'Error',
      );
      final newState = state.copyWith(
        clearNameError: true,
        clearEmailError: true,
        clearPasswordError: true,
        clearConfirmPasswordError: true,
        clearPhoneError: true,
        clearTermsError: true,
      );

      expect(newState.nameError, isNull);
      expect(newState.emailError, isNull);
      expect(newState.passwordError, isNull);
      expect(newState.confirmPasswordError, isNull);
      expect(newState.phoneError, isNull);
      expect(newState.termsError, isNull);
    });
  });
}
