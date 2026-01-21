import 'package:demiand_ai/core/error/failures.dart';
import 'package:demiand_ai/features/auth/domain/entities/auth_user.dart';
import 'package:demiand_ai/features/profile/domain/entities/user_preferences.dart';
import 'package:demiand_ai/features/profile/domain/repositories/profile_repository.dart';
import 'package:demiand_ai/features/profile/domain/usecases/change_password_usecase.dart';
import 'package:demiand_ai/features/profile/domain/usecases/get_preferences_usecase.dart';
import 'package:demiand_ai/features/profile/domain/usecases/get_profile_usecase.dart';
import 'package:demiand_ai/features/profile/domain/usecases/update_profile_usecase.dart';
import 'package:demiand_ai/shared/domain/usecases/usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockProfileRepository extends Mock implements ProfileRepository {}

void main() {
  late MockProfileRepository mockRepository;
  late GetProfileUseCase getProfileUseCase;
  late UpdateProfileUseCase updateProfileUseCase;
  late GetPreferencesUseCase getPreferencesUseCase;
  late ChangePasswordUseCase changePasswordUseCase;

  setUp(() {
    mockRepository = MockProfileRepository();
    getProfileUseCase = GetProfileUseCase(mockRepository);
    updateProfileUseCase = UpdateProfileUseCase(mockRepository);
    getPreferencesUseCase = GetPreferencesUseCase(mockRepository);
    changePasswordUseCase = ChangePasswordUseCase(mockRepository);
  });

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
    defaultServings: 4,
  );

  group('GetProfileUseCase', () {
    test('should return AuthUser when profile fetch is successful', () async {
      // arrange
      when(() => mockRepository.getProfile())
          .thenAnswer((_) async => Right(tUser));

      // act
      final result = await getProfileUseCase(const NoParams());

      // assert
      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not fail'),
        (user) {
          expect(user.email, 'test@example.com');
          expect(user.name, 'Test User');
        },
      );
      verify(() => mockRepository.getProfile()).called(1);
    });

    test('should return ServerFailure when server error occurs', () async {
      // arrange
      const failure = ServerFailure('Failed to fetch profile');
      when(() => mockRepository.getProfile())
          .thenAnswer((_) async => const Left(failure));

      // act
      final result = await getProfileUseCase(const NoParams());

      // assert
      expect(result, const Left(failure));
    });

    test('should return CacheFailure when cache error occurs', () async {
      // arrange
      const failure = CacheFailure('Cache error');
      when(() => mockRepository.getProfile())
          .thenAnswer((_) async => const Left(failure));

      // act
      final result = await getProfileUseCase(const NoParams());

      // assert
      expect(result, const Left(failure));
    });
  });

  group('UpdateProfileUseCase', () {
    test('should update profile name successfully', () async {
      // arrange
      final updatedUser = AuthUser(
        id: '1',
        email: 'test@example.com',
        name: 'New Name',
        isEmailVerified: true,
        createdAt: DateTime(2024, 1, 1),
      );
      when(() => mockRepository.updateProfile(
            name: 'New Name',
            phoneNumber: null,
            avatarUrl: null,
          )).thenAnswer((_) async => Right(updatedUser));

      // act
      final result = await updateProfileUseCase(
        const UpdateProfileParams(name: 'New Name'),
      );

      // assert
      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not fail'),
        (user) => expect(user.name, 'New Name'),
      );
    });

    test('should update phone number successfully', () async {
      // arrange
      final updatedUser = AuthUser(
        id: '1',
        email: 'test@example.com',
        name: 'Test User',
        phoneNumber: '+9876543210',
        isEmailVerified: true,
        createdAt: DateTime(2024, 1, 1),
      );
      when(() => mockRepository.updateProfile(
            name: null,
            phoneNumber: '+9876543210',
            avatarUrl: null,
          )).thenAnswer((_) async => Right(updatedUser));

      // act
      final result = await updateProfileUseCase(
        const UpdateProfileParams(phoneNumber: '+9876543210'),
      );

      // assert
      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not fail'),
        (user) => expect(user.phoneNumber, '+9876543210'),
      );
    });

    test('should return ValidationFailure when name is invalid', () async {
      // arrange
      const failure = ValidationFailure('Name is too short');
      when(() => mockRepository.updateProfile(
            name: 'A',
            phoneNumber: null,
            avatarUrl: null,
          )).thenAnswer((_) async => const Left(failure));

      // act
      final result = await updateProfileUseCase(
        const UpdateProfileParams(name: 'A'),
      );

      // assert
      expect(result, const Left(failure));
    });

    test('should return ServerFailure when update fails', () async {
      // arrange
      const failure = ServerFailure('Failed to update profile');
      when(() => mockRepository.updateProfile(
            name: 'New Name',
            phoneNumber: null,
            avatarUrl: null,
          )).thenAnswer((_) async => const Left(failure));

      // act
      final result = await updateProfileUseCase(
        const UpdateProfileParams(name: 'New Name'),
      );

      // assert
      expect(result, const Left(failure));
    });
  });

  group('GetPreferencesUseCase', () {
    test('should return UserPreferences when successful', () async {
      // arrange
      when(() => mockRepository.getPreferences())
          .thenAnswer((_) async => const Right(tPreferences));

      // act
      final result = await getPreferencesUseCase(const NoParams());

      // assert
      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not fail'),
        (preferences) {
          expect(preferences.isDarkMode, true);
          expect(preferences.language, 'en');
          expect(preferences.measurementUnit, MeasurementUnit.metric);
        },
      );
    });

    test('should return default preferences when none exist', () async {
      // arrange
      const defaultPrefs = UserPreferences.defaults();
      when(() => mockRepository.getPreferences())
          .thenAnswer((_) async => const Right(defaultPrefs));

      // act
      final result = await getPreferencesUseCase(const NoParams());

      // assert
      expect(result.isRight(), true);
      result.fold(
        (failure) => fail('Should not fail'),
        (preferences) {
          expect(preferences.isDarkMode, false);
          expect(preferences.notificationsEnabled, true);
        },
      );
    });

    test('should return CacheFailure when cache error occurs', () async {
      // arrange
      const failure = CacheFailure('Failed to load preferences');
      when(() => mockRepository.getPreferences())
          .thenAnswer((_) async => const Left(failure));

      // act
      final result = await getPreferencesUseCase(const NoParams());

      // assert
      expect(result, const Left(failure));
    });
  });

  group('ChangePasswordUseCase', () {
    const tParams = ChangePasswordParams(
      currentPassword: 'oldPass123',
      newPassword: 'newPass456',
    );

    test('should change password successfully', () async {
      // arrange
      when(() => mockRepository.changePassword(
            currentPassword: 'oldPass123',
            newPassword: 'newPass456',
          )).thenAnswer((_) async => const Right(null));

      // act
      final result = await changePasswordUseCase(tParams);

      // assert
      expect(result.isRight(), true);
      verify(() => mockRepository.changePassword(
            currentPassword: 'oldPass123',
            newPassword: 'newPass456',
          )).called(1);
    });

    test('should return ValidationFailure when current password is wrong',
        () async {
      // arrange
      const failure = ValidationFailure('Current password is incorrect');
      when(() => mockRepository.changePassword(
            currentPassword: 'wrongPass',
            newPassword: 'newPass456',
          )).thenAnswer((_) async => const Left(failure));

      // act
      final result = await changePasswordUseCase(const ChangePasswordParams(
        currentPassword: 'wrongPass',
        newPassword: 'newPass456',
      ));

      // assert
      expect(result, const Left(failure));
    });

    test('should return ValidationFailure when new password is too weak',
        () async {
      // arrange
      const failure = ValidationFailure('Password is too weak');
      when(() => mockRepository.changePassword(
            currentPassword: 'oldPass123',
            newPassword: '123',
          )).thenAnswer((_) async => const Left(failure));

      // act
      final result = await changePasswordUseCase(const ChangePasswordParams(
        currentPassword: 'oldPass123',
        newPassword: '123',
      ));

      // assert
      expect(result, const Left(failure));
    });

    test('should return ServerFailure when server error occurs', () async {
      // arrange
      const failure = ServerFailure('Failed to change password');
      when(() => mockRepository.changePassword(
            currentPassword: 'oldPass123',
            newPassword: 'newPass456',
          )).thenAnswer((_) async => const Left(failure));

      // act
      final result = await changePasswordUseCase(tParams);

      // assert
      expect(result, const Left(failure));
    });
  });

  group('UserPreferences', () {
    test('should create default preferences', () {
      // act
      const preferences = UserPreferences.defaults();

      // assert
      expect(preferences.isDarkMode, false);
      expect(preferences.notificationsEnabled, true);
      expect(preferences.language, 'en');
      expect(preferences.measurementUnit, MeasurementUnit.metric);
      expect(preferences.temperatureUnit, TemperatureUnit.celsius);
      expect(preferences.defaultServings, 4);
    });

    test('should copy with updated fields', () {
      // arrange
      const original = UserPreferences.defaults();

      // act
      final updated = original.copyWith(
        isDarkMode: true,
        language: 'tr',
        measurementUnit: MeasurementUnit.imperial,
      );

      // assert
      expect(updated.isDarkMode, true);
      expect(updated.language, 'tr');
      expect(updated.measurementUnit, MeasurementUnit.imperial);
      expect(updated.notificationsEnabled, true); // unchanged
    });

    test('should handle dietary restrictions', () {
      // arrange
      const preferences = UserPreferences(
        dietaryRestrictions: [
          DietaryRestriction.vegetarian,
          DietaryRestriction.glutenFree,
        ],
      );

      // assert
      expect(preferences.dietaryRestrictions.length, 2);
      expect(preferences.dietaryRestrictions,
          contains(DietaryRestriction.vegetarian));
    });

    test('should handle allergens', () {
      // arrange
      const preferences = UserPreferences(
        allergens: [Allergen.peanuts, Allergen.dairy],
      );

      // assert
      expect(preferences.allergens.length, 2);
      expect(preferences.allergens, contains(Allergen.peanuts));
    });

    test('should be equatable', () {
      // arrange
      const pref1 = UserPreferences(isDarkMode: true, language: 'en');
      const pref2 = UserPreferences(isDarkMode: true, language: 'en');
      const pref3 = UserPreferences(isDarkMode: false, language: 'en');

      // assert
      expect(pref1, pref2);
      expect(pref1, isNot(pref3));
    });
  });

  group('UserStats', () {
    test('should create UserStats correctly', () {
      // arrange
      final stats = UserStats(
        recipesCooked: 50,
        favoriteRecipes: 10,
        postsCreated: 5,
        devicesPaired: 3,
        aiConversations: 20,
        memberSince: DateTime(2024, 1, 1),
        cookingStreak: 7,
        totalCookingTime: const Duration(hours: 100),
      );

      // assert
      expect(stats.recipesCooked, 50);
      expect(stats.favoriteRecipes, 10);
      expect(stats.cookingStreak, 7);
      expect(stats.totalCookingTime.inHours, 100);
    });

    test('should have default values for optional fields', () {
      // arrange
      final stats = UserStats(
        recipesCooked: 0,
        favoriteRecipes: 0,
        postsCreated: 0,
        devicesPaired: 0,
        aiConversations: 0,
        memberSince: DateTime(2024, 1, 1),
      );

      // assert
      expect(stats.cookingStreak, 0);
      expect(stats.totalCookingTime, Duration.zero);
    });
  });
}
