import 'package:bloc_test/bloc_test.dart';
import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/auth/domain/entities/auth_user.dart';
import 'package:demiand_ai/features/profile/domain/entities/user_preferences.dart';
import 'package:demiand_ai/features/profile/domain/repositories/profile_repository.dart';
import 'package:demiand_ai/features/profile/domain/usecases/get_preferences_usecase.dart';
import 'package:demiand_ai/features/profile/domain/usecases/get_profile_usecase.dart';
import 'package:demiand_ai/features/profile/domain/usecases/get_user_stats_usecase.dart';
import 'package:demiand_ai/features/profile/domain/usecases/update_avatar_usecase.dart';
import 'package:demiand_ai/features/profile/domain/usecases/update_preferences_usecase.dart';
import 'package:demiand_ai/features/profile/domain/usecases/update_profile_usecase.dart';
import 'package:demiand_ai/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:demiand_ai/features/profile/presentation/cubit/profile_state.dart';
import 'package:demiand_ai/shared/domain/usecases/usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockGetProfileUseCase extends Mock implements GetProfileUseCase {}

class MockUpdateProfileUseCase extends Mock implements UpdateProfileUseCase {}

class MockGetPreferencesUseCase extends Mock implements GetPreferencesUseCase {}

class MockUpdatePreferencesUseCase extends Mock
    implements UpdatePreferencesUseCase {}

class MockGetUserStatsUseCase extends Mock implements GetUserStatsUseCase {}

class MockUpdateAvatarUseCase extends Mock implements UpdateAvatarUseCase {}

class MockDeleteAvatarUseCase extends Mock implements DeleteAvatarUseCase {}

void main() {
  late MockGetProfileUseCase mockGetProfileUseCase;
  late MockUpdateProfileUseCase mockUpdateProfileUseCase;
  late MockGetPreferencesUseCase mockGetPreferencesUseCase;
  late MockUpdatePreferencesUseCase mockUpdatePreferencesUseCase;
  late MockGetUserStatsUseCase mockGetUserStatsUseCase;
  late MockUpdateAvatarUseCase mockUpdateAvatarUseCase;
  late MockDeleteAvatarUseCase mockDeleteAvatarUseCase;

  setUp(() {
    mockGetProfileUseCase = MockGetProfileUseCase();
    mockUpdateProfileUseCase = MockUpdateProfileUseCase();
    mockGetPreferencesUseCase = MockGetPreferencesUseCase();
    mockUpdatePreferencesUseCase = MockUpdatePreferencesUseCase();
    mockGetUserStatsUseCase = MockGetUserStatsUseCase();
    mockUpdateAvatarUseCase = MockUpdateAvatarUseCase();
    mockDeleteAvatarUseCase = MockDeleteAvatarUseCase();
  });

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(const UpdateProfileParams(name: 'Test'));
    registerFallbackValue(const UserPreferences.defaults());
  });

  ProfileCubit buildCubit() {
    return ProfileCubit(
      getProfileUseCase: mockGetProfileUseCase,
      updateProfileUseCase: mockUpdateProfileUseCase,
      getPreferencesUseCase: mockGetPreferencesUseCase,
      updatePreferencesUseCase: mockUpdatePreferencesUseCase,
      getUserStatsUseCase: mockGetUserStatsUseCase,
      updateAvatarUseCase: mockUpdateAvatarUseCase,
      deleteAvatarUseCase: mockDeleteAvatarUseCase,
    );
  }

  final tUser = AuthUser(
    id: '1',
    email: 'test@example.com',
    name: 'Test User',
    phoneNumber: '+1234567890',
    isEmailVerified: true,
    createdAt: DateTime(2024, 1, 1),
  );

  const tPreferences = UserPreferences(
    isDarkMode: true,
    notificationsEnabled: true,
    language: 'en',
    measurementUnit: MeasurementUnit.metric,
    temperatureUnit: TemperatureUnit.celsius,
  );

  final tStats = UserStats(
    recipesCooked: 50,
    favoriteRecipes: 10,
    postsCreated: 5,
    devicesPaired: 3,
    aiConversations: 20,
    memberSince: DateTime(2024, 1, 1),
    cookingStreak: 7,
  );

  group('ProfileCubit', () {
    test('initial state is correct', () {
      expect(buildCubit().state, const ProfileState.initial());
    });

    group('loadProfile', () {
      blocTest<ProfileCubit, ProfileState>(
        'emits [loading, loaded] when loadProfile succeeds',
        build: () {
          when(() => mockGetProfileUseCase(any()))
              .thenAnswer((_) async => Right(tUser));
          return buildCubit();
        },
        act: (cubit) => cubit.loadProfile(),
        expect: () => [
          const ProfileState(status: ProfileStatus.loading),
          ProfileState(status: ProfileStatus.loaded, user: tUser),
        ],
        verify: (_) {
          verify(() => mockGetProfileUseCase(any())).called(1);
        },
      );

      blocTest<ProfileCubit, ProfileState>(
        'emits [loading, error] when loadProfile fails',
        build: () {
          when(() => mockGetProfileUseCase(any())).thenAnswer(
              (_) async => const Left(ServerFailure('Failed to load profile')));
          return buildCubit();
        },
        act: (cubit) => cubit.loadProfile(),
        expect: () => [
          const ProfileState(status: ProfileStatus.loading),
          const ProfileState(
            status: ProfileStatus.error,
            errorMessage: 'Failed to load profile',
          ),
        ],
      );
    });

    group('loadPreferences', () {
      blocTest<ProfileCubit, ProfileState>(
        'emits state with preferences when successful',
        build: () {
          when(() => mockGetPreferencesUseCase(any()))
              .thenAnswer((_) async => const Right(tPreferences));
          return buildCubit();
        },
        act: (cubit) => cubit.loadPreferences(),
        expect: () => [
          const ProfileState(preferences: tPreferences),
        ],
      );

      blocTest<ProfileCubit, ProfileState>(
        'does not emit error state when loadPreferences fails',
        build: () {
          when(() => mockGetPreferencesUseCase(any())).thenAnswer(
              (_) async => const Left(CacheFailure('Cache error')));
          return buildCubit();
        },
        act: (cubit) => cubit.loadPreferences(),
        expect: () => [],
      );
    });

    group('loadStats', () {
      blocTest<ProfileCubit, ProfileState>(
        'emits state with stats when successful',
        build: () {
          when(() => mockGetUserStatsUseCase(any()))
              .thenAnswer((_) async => Right(tStats));
          return buildCubit();
        },
        act: (cubit) => cubit.loadStats(),
        expect: () => [
          ProfileState(stats: tStats),
        ],
      );
    });

    group('loadAll', () {
      blocTest<ProfileCubit, ProfileState>(
        'emits [loading, user, loaded with all data] when successful',
        build: () {
          when(() => mockGetProfileUseCase(any()))
              .thenAnswer((_) async => Right(tUser));
          when(() => mockGetPreferencesUseCase(any()))
              .thenAnswer((_) async => const Right(tPreferences));
          when(() => mockGetUserStatsUseCase(any()))
              .thenAnswer((_) async => Right(tStats));
          return buildCubit();
        },
        act: (cubit) => cubit.loadAll(),
        expect: () => [
          const ProfileState(status: ProfileStatus.loading),
          // After profile loads, emits state with user (status remains loading)
          ProfileState(status: ProfileStatus.loading, user: tUser),
          // Finally emits loaded state with all data
          ProfileState(
            status: ProfileStatus.loaded,
            user: tUser,
            preferences: tPreferences,
            stats: tStats,
          ),
        ],
      );

      blocTest<ProfileCubit, ProfileState>(
        'emits [loading, error] when profile load fails',
        build: () {
          when(() => mockGetProfileUseCase(any())).thenAnswer(
              (_) async => const Left(ServerFailure('Profile load failed')));
          return buildCubit();
        },
        act: (cubit) => cubit.loadAll(),
        expect: () => [
          const ProfileState(status: ProfileStatus.loading),
          const ProfileState(
            status: ProfileStatus.error,
            errorMessage: 'Profile load failed',
          ),
        ],
      );
    });

    group('updateProfile', () {
      blocTest<ProfileCubit, ProfileState>(
        'emits [updating, updateSuccess] when update succeeds',
        build: () {
          final updatedUser = tUser.copyWith(name: 'New Name');
          when(() => mockUpdateProfileUseCase(any()))
              .thenAnswer((_) async => Right(updatedUser));
          return buildCubit();
        },
        seed: () => ProfileState(status: ProfileStatus.loaded, user: tUser),
        act: (cubit) => cubit.updateProfile(name: 'New Name'),
        expect: () {
          final updatedUser = tUser.copyWith(name: 'New Name');
          return [
            ProfileState(status: ProfileStatus.updating, user: tUser),
            ProfileState(status: ProfileStatus.updateSuccess, user: updatedUser),
          ];
        },
      );

      blocTest<ProfileCubit, ProfileState>(
        'emits [updating, error] when update fails',
        build: () {
          when(() => mockUpdateProfileUseCase(any())).thenAnswer(
              (_) async => const Left(ValidationFailure('Name too short')));
          return buildCubit();
        },
        seed: () => ProfileState(status: ProfileStatus.loaded, user: tUser),
        act: (cubit) => cubit.updateProfile(name: 'A'),
        expect: () => [
          ProfileState(status: ProfileStatus.updating, user: tUser),
          ProfileState(
            status: ProfileStatus.error,
            user: tUser,
            errorMessage: 'Name too short',
          ),
        ],
      );
    });

    group('updatePreferences', () {
      blocTest<ProfileCubit, ProfileState>(
        'emits [updating, updateSuccess] when preferences update succeeds',
        build: () {
          const newPrefs = UserPreferences(isDarkMode: false, language: 'tr');
          when(() => mockUpdatePreferencesUseCase(any()))
              .thenAnswer((_) async => const Right(newPrefs));
          return buildCubit();
        },
        seed: () => const ProfileState(
          status: ProfileStatus.loaded,
          preferences: tPreferences,
        ),
        act: (cubit) => cubit.updatePreferences(
          const UserPreferences(isDarkMode: false, language: 'tr'),
        ),
        expect: () => [
          const ProfileState(
            status: ProfileStatus.updating,
            preferences: tPreferences,
          ),
          const ProfileState(
            status: ProfileStatus.updateSuccess,
            preferences: UserPreferences(isDarkMode: false, language: 'tr'),
          ),
        ],
      );
    });

    group('updateAvatar', () {
      blocTest<ProfileCubit, ProfileState>(
        'emits [updating, updateSuccess] when avatar update succeeds',
        build: () {
          when(() => mockUpdateAvatarUseCase(any()))
              .thenAnswer((_) async => const Right('https://example.com/avatar.jpg'));
          return buildCubit();
        },
        seed: () => ProfileState(status: ProfileStatus.loaded, user: tUser),
        act: (cubit) => cubit.updateAvatar('/path/to/image.jpg'),
        expect: () {
          final updatedUser =
              tUser.copyWith(avatarUrl: 'https://example.com/avatar.jpg');
          return [
            ProfileState(status: ProfileStatus.updating, user: tUser),
            ProfileState(status: ProfileStatus.updateSuccess, user: updatedUser),
          ];
        },
      );

      blocTest<ProfileCubit, ProfileState>(
        'emits [updating, error] when avatar update fails',
        build: () {
          when(() => mockUpdateAvatarUseCase(any())).thenAnswer(
              (_) async => const Left(ServerFailure('Upload failed')));
          return buildCubit();
        },
        seed: () => ProfileState(status: ProfileStatus.loaded, user: tUser),
        act: (cubit) => cubit.updateAvatar('/path/to/image.jpg'),
        expect: () => [
          ProfileState(status: ProfileStatus.updating, user: tUser),
          ProfileState(
            status: ProfileStatus.error,
            user: tUser,
            errorMessage: 'Upload failed',
          ),
        ],
      );
    });

    group('deleteAvatar', () {
      blocTest<ProfileCubit, ProfileState>(
        'emits [updating, updateSuccess] when avatar delete succeeds',
        build: () {
          when(() => mockDeleteAvatarUseCase(any()))
              .thenAnswer((_) async => const Right(null));
          return buildCubit();
        },
        seed: () {
          final userWithAvatar =
              tUser.copyWith(avatarUrl: 'https://example.com/avatar.jpg');
          return ProfileState(status: ProfileStatus.loaded, user: userWithAvatar);
        },
        act: (cubit) => cubit.deleteAvatar(),
        expect: () {
          final userWithAvatar =
              tUser.copyWith(avatarUrl: 'https://example.com/avatar.jpg');
          final userWithoutAvatar = userWithAvatar.copyWith(clearAvatarUrl: true);
          return [
            ProfileState(status: ProfileStatus.updating, user: userWithAvatar),
            ProfileState(
                status: ProfileStatus.updateSuccess, user: userWithoutAvatar),
          ];
        },
      );
    });

    group('toggleDarkMode', () {
      blocTest<ProfileCubit, ProfileState>(
        'toggles dark mode and updates preferences',
        build: () {
          const newPrefs = UserPreferences(isDarkMode: false);
          when(() => mockUpdatePreferencesUseCase(any()))
              .thenAnswer((_) async => const Right(newPrefs));
          return buildCubit();
        },
        seed: () => const ProfileState(
          status: ProfileStatus.loaded,
          preferences: tPreferences,
        ),
        act: (cubit) => cubit.toggleDarkMode(),
        expect: () => [
          const ProfileState(
            status: ProfileStatus.updating,
            preferences: tPreferences,
          ),
          const ProfileState(
            status: ProfileStatus.updateSuccess,
            preferences: UserPreferences(isDarkMode: false),
          ),
        ],
      );
    });

    group('clearError', () {
      blocTest<ProfileCubit, ProfileState>(
        'clears error message',
        build: () => buildCubit(),
        seed: () => const ProfileState(
          status: ProfileStatus.error,
          errorMessage: 'Some error',
        ),
        act: (cubit) => cubit.clearError(),
        expect: () => [
          const ProfileState(status: ProfileStatus.error),
        ],
      );
    });
  });

  group('ProfileState', () {
    test('initial state has correct properties', () {
      const state = ProfileState.initial();
      expect(state.status, ProfileStatus.initial);
      expect(state.user, isNull);
      expect(state.preferences, isNull);
      expect(state.stats, isNull);
      expect(state.errorMessage, isNull);
    });

    test('isLoading returns true when loading or updating', () {
      const loadingState = ProfileState(status: ProfileStatus.loading);
      expect(loadingState.isLoading, true);

      const updatingState = ProfileState(status: ProfileStatus.updating);
      expect(updatingState.isLoading, true);

      const loadedState = ProfileState(status: ProfileStatus.loaded);
      expect(loadedState.isLoading, false);
    });

    test('hasError returns true when error with message', () {
      const errorState = ProfileState(
        status: ProfileStatus.error,
        errorMessage: 'Error',
      );
      expect(errorState.hasError, true);

      const noErrorState = ProfileState(status: ProfileStatus.error);
      expect(noErrorState.hasError, false);
    });

    test('supports value equality', () {
      final state1 = ProfileState(status: ProfileStatus.loaded, user: tUser);
      final state2 = ProfileState(status: ProfileStatus.loaded, user: tUser);
      expect(state1, state2);
    });
  });
}
