import 'package:bloc_test/bloc_test.dart';
import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/auth/domain/entities/auth_token.dart';
import 'package:demiand_ai/features/auth/domain/entities/auth_user.dart';
import 'package:demiand_ai/features/auth/domain/usecases/check_auth_status_usecase.dart';
import 'package:demiand_ai/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:demiand_ai/features/auth/domain/usecases/login_usecase.dart';
import 'package:demiand_ai/features/auth/domain/usecases/logout_usecase.dart';
import 'package:demiand_ai/features/auth/domain/usecases/register_usecase.dart';
import 'package:demiand_ai/features/auth/domain/usecases/reset_password_usecase.dart';
import 'package:demiand_ai/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:demiand_ai/features/auth/presentation/bloc/auth_event.dart';
import 'package:demiand_ai/features/auth/presentation/bloc/auth_state.dart';
import 'package:demiand_ai/shared/domain/usecases/usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockLoginUseCase extends Mock implements LoginUseCase {}

class MockRegisterUseCase extends Mock implements RegisterUseCase {}

class MockLogoutUseCase extends Mock implements LogoutUseCase {}

class MockCheckAuthStatusUseCase extends Mock
    implements CheckAuthStatusUseCase {}

class MockGetCurrentUserUseCase extends Mock implements GetCurrentUserUseCase {}

class MockSendPasswordResetEmailUseCase extends Mock
    implements SendPasswordResetEmailUseCase {}

void main() {
  late MockLoginUseCase mockLoginUseCase;
  late MockRegisterUseCase mockRegisterUseCase;
  late MockLogoutUseCase mockLogoutUseCase;
  late MockCheckAuthStatusUseCase mockCheckAuthStatusUseCase;
  late MockGetCurrentUserUseCase mockGetCurrentUserUseCase;
  late MockSendPasswordResetEmailUseCase mockSendPasswordResetEmailUseCase;

  setUp(() {
    mockLoginUseCase = MockLoginUseCase();
    mockRegisterUseCase = MockRegisterUseCase();
    mockLogoutUseCase = MockLogoutUseCase();
    mockCheckAuthStatusUseCase = MockCheckAuthStatusUseCase();
    mockGetCurrentUserUseCase = MockGetCurrentUserUseCase();
    mockSendPasswordResetEmailUseCase = MockSendPasswordResetEmailUseCase();
  });

  setUpAll(() {
    registerFallbackValue(const AuthCredentials(
      email: 'test@example.com',
      password: 'password123',
    ));
    registerFallbackValue(const RegistrationData(
      email: 'test@example.com',
      password: 'password123',
      name: 'Test User',
    ));
    registerFallbackValue(const NoParams());
  });

  AuthBloc buildBloc() {
    return AuthBloc(
      loginUseCase: mockLoginUseCase,
      registerUseCase: mockRegisterUseCase,
      logoutUseCase: mockLogoutUseCase,
      checkAuthStatusUseCase: mockCheckAuthStatusUseCase,
      getCurrentUserUseCase: mockGetCurrentUserUseCase,
      sendPasswordResetEmailUseCase: mockSendPasswordResetEmailUseCase,
    );
  }

  final tUser = AuthUser(
    id: '1',
    email: 'test@example.com',
    name: 'Test User',
    isEmailVerified: true,
    createdAt: DateTime(2024, 1, 1),
  );

  group('AuthBloc', () {
    test('initial state is AuthState.initial', () {
      expect(buildBloc().state, const AuthState.initial());
    });

    group('AuthCheckRequested', () {
      blocTest<AuthBloc, AuthState>(
        'emits [loading, authenticated] when user is authenticated',
        build: () {
          when(() => mockCheckAuthStatusUseCase()).thenAnswer((_) async => true);
          when(() => mockGetCurrentUserUseCase(any()))
              .thenAnswer((_) async => Right(tUser));
          return buildBloc();
        },
        act: (bloc) => bloc.add(const AuthCheckRequested()),
        expect: () => [
          const AuthState.loading(),
          AuthState.authenticated(tUser),
        ],
        verify: (_) {
          verify(() => mockCheckAuthStatusUseCase()).called(1);
          verify(() => mockGetCurrentUserUseCase(any())).called(1);
        },
      );

      blocTest<AuthBloc, AuthState>(
        'emits [loading, unauthenticated] when user is not authenticated',
        build: () {
          when(() => mockCheckAuthStatusUseCase())
              .thenAnswer((_) async => false);
          return buildBloc();
        },
        act: (bloc) => bloc.add(const AuthCheckRequested()),
        expect: () => [
          const AuthState.loading(),
          const AuthState.unauthenticated(),
        ],
        verify: (_) {
          verify(() => mockCheckAuthStatusUseCase()).called(1);
          verifyNever(() => mockGetCurrentUserUseCase(any()));
        },
      );

      blocTest<AuthBloc, AuthState>(
        'emits [loading, unauthenticated] when getCurrentUser returns null',
        build: () {
          when(() => mockCheckAuthStatusUseCase()).thenAnswer((_) async => true);
          when(() => mockGetCurrentUserUseCase(any()))
              .thenAnswer((_) async => const Right(null));
          return buildBloc();
        },
        act: (bloc) => bloc.add(const AuthCheckRequested()),
        expect: () => [
          const AuthState.loading(),
          const AuthState.unauthenticated(),
        ],
      );

      blocTest<AuthBloc, AuthState>(
        'emits [loading, unauthenticated with error] when getCurrentUser fails',
        build: () {
          when(() => mockCheckAuthStatusUseCase()).thenAnswer((_) async => true);
          when(() => mockGetCurrentUserUseCase(any())).thenAnswer(
              (_) async => const Left(ServerFailure('Failed to get user')));
          return buildBloc();
        },
        act: (bloc) => bloc.add(const AuthCheckRequested()),
        expect: () => [
          const AuthState.loading(),
          const AuthState.unauthenticated(errorMessage: 'Failed to get user'),
        ],
      );
    });

    group('AuthLoginRequested', () {
      const tEmail = 'test@example.com';
      const tPassword = 'password123';

      blocTest<AuthBloc, AuthState>(
        'emits [loading state, authenticated] when login succeeds',
        build: () {
          when(() => mockLoginUseCase(any()))
              .thenAnswer((_) async => Right(tUser));
          return buildBloc();
        },
        act: (bloc) => bloc.add(const AuthLoginRequested(
          email: tEmail,
          password: tPassword,
        )),
        expect: () => [
          const AuthState(
            status: AuthStatus.unknown,
            isLoading: true,
          ),
          AuthState.authenticated(tUser),
        ],
        verify: (_) {
          verify(() => mockLoginUseCase(any())).called(1);
        },
      );

      blocTest<AuthBloc, AuthState>(
        'emits [loading state, unauthenticated with error] when login fails',
        build: () {
          when(() => mockLoginUseCase(any())).thenAnswer(
              (_) async => const Left(AuthFailure('Invalid credentials')));
          return buildBloc();
        },
        act: (bloc) => bloc.add(const AuthLoginRequested(
          email: tEmail,
          password: tPassword,
        )),
        expect: () => [
          const AuthState(
            status: AuthStatus.unknown,
            isLoading: true,
          ),
          const AuthState.unauthenticated(errorMessage: 'Invalid credentials'),
        ],
      );

      blocTest<AuthBloc, AuthState>(
        'emits [loading state, unauthenticated with error] when network fails',
        build: () {
          when(() => mockLoginUseCase(any())).thenAnswer(
              (_) async => const Left(NetworkFailure('No internet connection')));
          return buildBloc();
        },
        act: (bloc) => bloc.add(const AuthLoginRequested(
          email: tEmail,
          password: tPassword,
        )),
        expect: () => [
          const AuthState(
            status: AuthStatus.unknown,
            isLoading: true,
          ),
          const AuthState.unauthenticated(
              errorMessage: 'No internet connection'),
        ],
      );
    });

    group('AuthRegisterRequested', () {
      const tEmail = 'test@example.com';
      const tPassword = 'password123';
      const tName = 'Test User';
      const tPhone = '+1234567890';

      blocTest<AuthBloc, AuthState>(
        'emits [loading state, authenticated] when registration succeeds',
        build: () {
          when(() => mockRegisterUseCase(any()))
              .thenAnswer((_) async => Right(tUser));
          return buildBloc();
        },
        act: (bloc) => bloc.add(const AuthRegisterRequested(
          email: tEmail,
          password: tPassword,
          name: tName,
          phoneNumber: tPhone,
        )),
        expect: () => [
          const AuthState(
            status: AuthStatus.unknown,
            isLoading: true,
          ),
          AuthState.authenticated(tUser),
        ],
        verify: (_) {
          verify(() => mockRegisterUseCase(any())).called(1);
        },
      );

      blocTest<AuthBloc, AuthState>(
        'emits [loading state, unauthenticated with error] when registration fails',
        build: () {
          when(() => mockRegisterUseCase(any())).thenAnswer((_) async =>
              const Left(ValidationFailure('Email already in use')));
          return buildBloc();
        },
        act: (bloc) => bloc.add(const AuthRegisterRequested(
          email: tEmail,
          password: tPassword,
          name: tName,
        )),
        expect: () => [
          const AuthState(
            status: AuthStatus.unknown,
            isLoading: true,
          ),
          const AuthState.unauthenticated(errorMessage: 'Email already in use'),
        ],
      );

      blocTest<AuthBloc, AuthState>(
        'emits [loading state, unauthenticated with error] when password is weak',
        build: () {
          when(() => mockRegisterUseCase(any())).thenAnswer((_) async =>
              const Left(ValidationFailure('Password is too weak')));
          return buildBloc();
        },
        act: (bloc) => bloc.add(const AuthRegisterRequested(
          email: tEmail,
          password: '123',
          name: tName,
        )),
        expect: () => [
          const AuthState(
            status: AuthStatus.unknown,
            isLoading: true,
          ),
          const AuthState.unauthenticated(errorMessage: 'Password is too weak'),
        ],
      );
    });

    group('AuthLogoutRequested', () {
      blocTest<AuthBloc, AuthState>(
        'emits [loading, unauthenticated] when logout succeeds',
        build: () {
          when(() => mockLogoutUseCase(any()))
              .thenAnswer((_) async => const Right(null));
          return buildBloc();
        },
        seed: () => AuthState.authenticated(tUser),
        act: (bloc) => bloc.add(const AuthLogoutRequested()),
        expect: () => [
          AuthState(
            status: AuthStatus.authenticated,
            user: tUser,
            isLoading: true,
          ),
          const AuthState.unauthenticated(),
        ],
        verify: (_) {
          verify(() => mockLogoutUseCase(any())).called(1);
        },
      );

      blocTest<AuthBloc, AuthState>(
        'emits [loading, error state] when logout fails but keeps user',
        build: () {
          when(() => mockLogoutUseCase(any())).thenAnswer(
              (_) async => const Left(ServerFailure('Logout failed')));
          return buildBloc();
        },
        seed: () => AuthState.authenticated(tUser),
        act: (bloc) => bloc.add(const AuthLogoutRequested()),
        expect: () => [
          AuthState(
            status: AuthStatus.authenticated,
            user: tUser,
            isLoading: true,
          ),
          AuthState(
            status: AuthStatus.authenticated,
            user: tUser,
            isLoading: false,
            errorMessage: 'Logout failed',
          ),
        ],
      );
    });

    group('AuthPasswordResetRequested', () {
      const tEmail = 'test@example.com';

      blocTest<AuthBloc, AuthState>(
        'emits [loading state, success state] when password reset succeeds',
        build: () {
          when(() => mockSendPasswordResetEmailUseCase(any()))
              .thenAnswer((_) async => const Right(null));
          return buildBloc();
        },
        act: (bloc) =>
            bloc.add(const AuthPasswordResetRequested(email: tEmail)),
        expect: () => [
          const AuthState(
            status: AuthStatus.unknown,
            isLoading: true,
          ),
          const AuthState(
            status: AuthStatus.unknown,
            isLoading: false,
          ),
        ],
        verify: (_) {
          verify(() => mockSendPasswordResetEmailUseCase(tEmail)).called(1);
        },
      );

      blocTest<AuthBloc, AuthState>(
        'emits [loading state, error state] when password reset fails',
        build: () {
          when(() => mockSendPasswordResetEmailUseCase(any())).thenAnswer(
              (_) async => const Left(NotFoundFailure('User not found')));
          return buildBloc();
        },
        act: (bloc) =>
            bloc.add(const AuthPasswordResetRequested(email: tEmail)),
        expect: () => [
          const AuthState(
            status: AuthStatus.unknown,
            isLoading: true,
          ),
          const AuthState(
            status: AuthStatus.unknown,
            isLoading: false,
            errorMessage: 'User not found',
          ),
        ],
      );

      blocTest<AuthBloc, AuthState>(
        'emits [loading state, error state] when network fails',
        build: () {
          when(() => mockSendPasswordResetEmailUseCase(any())).thenAnswer(
              (_) async =>
                  const Left(NetworkFailure('No internet connection')));
          return buildBloc();
        },
        act: (bloc) =>
            bloc.add(const AuthPasswordResetRequested(email: tEmail)),
        expect: () => [
          const AuthState(
            status: AuthStatus.unknown,
            isLoading: true,
          ),
          const AuthState(
            status: AuthStatus.unknown,
            isLoading: false,
            errorMessage: 'No internet connection',
          ),
        ],
      );
    });

    group('AuthUserRefreshRequested', () {
      final updatedUser = AuthUser(
        id: '1',
        email: 'test@example.com',
        name: 'Updated Name',
        isEmailVerified: true,
        createdAt: DateTime(2024, 1, 1),
      );

      blocTest<AuthBloc, AuthState>(
        'emits [authenticated with updated user] when refresh succeeds',
        build: () {
          when(() => mockGetCurrentUserUseCase(any()))
              .thenAnswer((_) async => Right(updatedUser));
          return buildBloc();
        },
        seed: () => AuthState.authenticated(tUser),
        act: (bloc) => bloc.add(const AuthUserRefreshRequested()),
        expect: () => [
          AuthState.authenticated(updatedUser),
        ],
        verify: (_) {
          verify(() => mockGetCurrentUserUseCase(any())).called(1);
        },
      );

      blocTest<AuthBloc, AuthState>(
        'emits nothing when refresh fails (keeps current state)',
        build: () {
          when(() => mockGetCurrentUserUseCase(any())).thenAnswer(
              (_) async => const Left(ServerFailure('Refresh failed')));
          return buildBloc();
        },
        seed: () => AuthState.authenticated(tUser),
        act: (bloc) => bloc.add(const AuthUserRefreshRequested()),
        expect: () => [],
      );

      blocTest<AuthBloc, AuthState>(
        'does nothing when user is not authenticated',
        build: () {
          return buildBloc();
        },
        seed: () => const AuthState.unauthenticated(),
        act: (bloc) => bloc.add(const AuthUserRefreshRequested()),
        expect: () => [],
        verify: (_) {
          verifyNever(() => mockGetCurrentUserUseCase(any()));
        },
      );

      blocTest<AuthBloc, AuthState>(
        'emits nothing when getCurrentUser returns null',
        build: () {
          when(() => mockGetCurrentUserUseCase(any()))
              .thenAnswer((_) async => const Right(null));
          return buildBloc();
        },
        seed: () => AuthState.authenticated(tUser),
        act: (bloc) => bloc.add(const AuthUserRefreshRequested()),
        expect: () => [],
      );
    });
  });

  group('AuthEvent', () {
    test('AuthCheckRequested supports value equality', () {
      expect(const AuthCheckRequested(), const AuthCheckRequested());
    });

    test('AuthLoginRequested supports value equality', () {
      expect(
        const AuthLoginRequested(email: 'test@test.com', password: '123'),
        const AuthLoginRequested(email: 'test@test.com', password: '123'),
      );
    });

    test('AuthRegisterRequested supports value equality', () {
      expect(
        const AuthRegisterRequested(
            email: 'test@test.com', password: '123', name: 'Test'),
        const AuthRegisterRequested(
            email: 'test@test.com', password: '123', name: 'Test'),
      );
    });

    test('AuthLogoutRequested supports value equality', () {
      expect(const AuthLogoutRequested(), const AuthLogoutRequested());
    });

    test('AuthPasswordResetRequested supports value equality', () {
      expect(
        const AuthPasswordResetRequested(email: 'test@test.com'),
        const AuthPasswordResetRequested(email: 'test@test.com'),
      );
    });

    test('AuthUserRefreshRequested supports value equality', () {
      expect(
          const AuthUserRefreshRequested(), const AuthUserRefreshRequested());
    });
  });

  group('AuthState', () {
    test('initial state has correct properties', () {
      const state = AuthState.initial();
      expect(state.status, AuthStatus.unknown);
      expect(state.user, isNull);
      expect(state.errorMessage, isNull);
      expect(state.isLoading, false);
      expect(state.isAuthenticated, false);
    });

    test('loading state has correct properties', () {
      const state = AuthState.loading();
      expect(state.status, AuthStatus.loading);
      expect(state.isLoading, true);
    });

    test('authenticated state has correct properties', () {
      final state = AuthState.authenticated(tUser);
      expect(state.status, AuthStatus.authenticated);
      expect(state.user, tUser);
      expect(state.isAuthenticated, true);
      expect(state.isLoading, false);
    });

    test('unauthenticated state has correct properties', () {
      const state = AuthState.unauthenticated(errorMessage: 'Error');
      expect(state.status, AuthStatus.unauthenticated);
      expect(state.user, isNull);
      expect(state.errorMessage, 'Error');
      expect(state.isAuthenticated, false);
    });

    test('copyWith creates new state with updated fields', () {
      final state = AuthState.authenticated(tUser);
      final newState = state.copyWith(isLoading: true, errorMessage: 'Error');

      expect(newState.user, tUser);
      expect(newState.isLoading, true);
      expect(newState.errorMessage, 'Error');
    });

    test('copyWith clearError removes error message', () {
      const state = AuthState(
        status: AuthStatus.unknown,
        errorMessage: 'Error',
      );
      final newState = state.copyWith(clearError: true);

      expect(newState.errorMessage, isNull);
    });

    test('copyWith clearUser removes user', () {
      final state = AuthState.authenticated(tUser);
      final newState = state.copyWith(clearUser: true);

      expect(newState.user, isNull);
    });

    test('supports value equality', () {
      final state1 = AuthState.authenticated(tUser);
      final state2 = AuthState.authenticated(tUser);
      final state3 = const AuthState.unauthenticated();

      expect(state1, state2);
      expect(state1, isNot(state3));
    });
  });
}
