# Module 6: User Profile & Settings

## Overview

The User Profile module manages user accounts, authentication, preferences, and application settings. It serves as the central hub for personalization, connecting the user's devices, cooking history, dietary preferences, and social presence across the DEMIAND ecosystem.

---

## 1. Feature Requirements

### 1.1 Functional Requirements

| ID | Feature | Description | Priority |
|----|---------|-------------|----------|
| UP-001 | User registration | Email/phone signup | Must Have |
| UP-002 | Authentication | Login/logout | Must Have |
| UP-003 | Profile management | Edit name, avatar, bio | Must Have |
| UP-004 | Paired devices | View/manage devices | Must Have |
| UP-005 | Favorite recipes | Access saved recipes | Must Have |
| UP-006 | Cooking history | View past sessions | Must Have |
| UP-007 | Notification settings | Configure alerts | Must Have |
| UP-008 | Dietary preferences | Set restrictions | Should Have |
| UP-009 | App theme | Light/dark mode | Should Have |
| UP-010 | Language selection | App language | Should Have |
| UP-011 | Privacy settings | Data controls | Should Have |
| UP-012 | Social connections | Demigram followers/following | Should Have |
| UP-013 | Meal plans | Saved meal plans | Should Have |
| UP-014 | Support & help | FAQ, contact | Must Have |
| UP-015 | Account deletion | GDPR compliance | Must Have |
| UP-016 | Social auth | Google/Apple/VK login | Nice to Have |
| UP-017 | Family sharing | Share with family members | Future |

### 1.2 Non-Functional Requirements

| ID | Requirement | Metric |
|----|-------------|--------|
| UP-NFR-001 | Profile load time | < 1 second |
| UP-NFR-002 | Settings sync | Real-time across devices |
| UP-NFR-003 | Offline access | Cached profile data |
| UP-NFR-004 | Session security | JWT with refresh tokens |

---

## 2. Data Models

### 2.1 User Entity

```dart
/// Core user entity
class User {
  final String id;
  final String email;
  final String? phone;
  final String? username;             // For Demigram
  final String? displayName;
  final String? avatarUrl;
  final String? bio;

  // Verification status
  final bool emailVerified;
  final bool phoneVerified;
  final AccountStatus status;

  // Demigram profile
  final DemigramPermissions demigram;

  // Timestamps
  final DateTime createdAt;
  final DateTime? lastLoginAt;
  final DateTime? updatedAt;

  const User({
    required this.id,
    required this.email,
    this.phone,
    this.username,
    this.displayName,
    this.avatarUrl,
    this.bio,
    this.emailVerified = false,
    this.phoneVerified = false,
    this.status = AccountStatus.active,
    required this.demigram,
    required this.createdAt,
    this.lastLoginAt,
    this.updatedAt,
  });
}

enum AccountStatus {
  active,
  suspended,
  deleted,
  pendingVerification,
}

/// Demigram-specific permissions
class DemigramPermissions {
  final bool canPost;                 // Posting privileges
  final bool isVerified;              // Verified badge
  final bool isOfficial;              // DEMIAND team
  final VerificationBadge? badge;
  final DateTime? invitedAt;

  const DemigramPermissions({
    this.canPost = false,
    this.isVerified = false,
    this.isOfficial = false,
    this.badge,
    this.invitedAt,
  });
}
```

### 2.2 User Preferences

```dart
/// User preferences and settings
class UserPreferences {
  final String userId;

  // Dietary preferences
  final DietaryPreferences dietary;

  // Notification settings
  final NotificationPreferences notifications;

  // App settings
  final AppSettings app;

  // Privacy settings
  final PrivacySettings privacy;

  // Device preferences
  final DevicePreferences devices;

  const UserPreferences({
    required this.userId,
    this.dietary = const DietaryPreferences(),
    this.notifications = const NotificationPreferences(),
    this.app = const AppSettings(),
    this.privacy = const PrivacySettings(),
    this.devices = const DevicePreferences(),
  });
}

/// Dietary preferences for AI and recipe recommendations
class DietaryPreferences {
  final int? dailyCaloriesTarget;
  final int? mealsPerDay;
  final List<String> allergies;
  final List<String> intolerances;
  final List<String> dislikedIngredients;
  final List<String> preferredIngredients;
  final DietType? dietType;
  final List<RecipeCategory> preferredCategories;
  final CookingComplexityPreference complexityPreference;

  const DietaryPreferences({
    this.dailyCaloriesTarget,
    this.mealsPerDay = 3,
    this.allergies = const [],
    this.intolerances = const [],
    this.dislikedIngredients = const [],
    this.preferredIngredients = const [],
    this.dietType,
    this.preferredCategories = const [],
    this.complexityPreference = CookingComplexityPreference.mixed,
  });
}

enum DietType {
  standard('Обычное питание'),
  vegetarian('Вегетарианство'),
  vegan('Веганство'),
  keto('Кето'),
  lowCarb('Низкоуглеводная'),
  highProtein('Высокобелковая'),
  glutenFree('Без глютена'),
  dairyFree('Без молочных');

  final String displayName;
  const DietType(this.displayName);
}

/// Notification preferences
class NotificationPreferences {
  // Cooking notifications
  final bool cookingComplete;
  final bool cookingReminders;
  final bool deviceErrors;

  // Social notifications
  final bool socialLikes;
  final bool socialComments;
  final bool socialFollows;
  final bool socialMentions;

  // Content notifications
  final bool newRecipes;
  final bool weeklyDigest;
  final bool promotions;

  // Price alerts
  final bool priceAlerts;

  // Delivery method
  final bool pushEnabled;
  final bool emailEnabled;

  const NotificationPreferences({
    this.cookingComplete = true,
    this.cookingReminders = true,
    this.deviceErrors = true,
    this.socialLikes = true,
    this.socialComments = true,
    this.socialFollows = true,
    this.socialMentions = true,
    this.newRecipes = false,
    this.weeklyDigest = true,
    this.promotions = false,
    this.priceAlerts = true,
    this.pushEnabled = true,
    this.emailEnabled = false,
  });
}

/// App appearance and behavior settings
class AppSettings {
  final AppThemeMode theme;
  final AppLanguage language;
  final TemperatureUnit temperatureUnit;
  final MeasurementSystem measurementSystem;
  final bool hapticFeedback;
  final bool soundEffects;
  final bool autoPlayVideos;
  final bool dataSaverMode;

  const AppSettings({
    this.theme = AppThemeMode.system,
    this.language = AppLanguage.russian,
    this.temperatureUnit = TemperatureUnit.celsius,
    this.measurementSystem = MeasurementSystem.metric,
    this.hapticFeedback = true,
    this.soundEffects = true,
    this.autoPlayVideos = true,
    this.dataSaverMode = false,
  });
}

enum AppThemeMode {
  light('Светлая'),
  dark('Тёмная'),
  system('Системная');

  final String displayName;
  const AppThemeMode(this.displayName);
}

enum AppLanguage {
  russian('Русский', 'ru'),
  english('English', 'en');

  final String displayName;
  final String code;
  const AppLanguage(this.displayName, this.code);
}

enum MeasurementSystem {
  metric('Метрическая'),
  imperial('Имперская');

  final String displayName;
  const MeasurementSystem(this.displayName);
}

/// Privacy settings
class PrivacySettings {
  final ProfileVisibility profileVisibility;
  final bool showActivityStatus;
  final bool allowTagging;
  final bool shareUsageData;
  final bool personalizedAds;
  final List<String> blockedUserIds;

  const PrivacySettings({
    this.profileVisibility = ProfileVisibility.public,
    this.showActivityStatus = true,
    this.allowTagging = true,
    this.shareUsageData = false,
    this.personalizedAds = false,
    this.blockedUserIds = const [],
  });
}

enum ProfileVisibility {
  public('Публичный'),
  followers('Только подписчики'),
  private('Приватный');

  final String displayName;
  const ProfileVisibility(this.displayName);
}

/// Device-related preferences
class DevicePreferences {
  final String? defaultDeviceId;
  final bool autoConnectOnOpen;
  final bool notifyOnDeviceOffline;
  final Map<String, DeviceQuickSettings> deviceSettings;

  const DevicePreferences({
    this.defaultDeviceId,
    this.autoConnectOnOpen = true,
    this.notifyOnDeviceOffline = true,
    this.deviceSettings = const {},
  });
}

class DeviceQuickSettings {
  final int defaultTemperature;
  final int defaultTime;
  final CookingProgram defaultProgram;
  final bool keepWarmEnabled;

  const DeviceQuickSettings({
    this.defaultTemperature = 180,
    this.defaultTime = 900,
    this.defaultProgram = CookingProgram.custom,
    this.keepWarmEnabled = true,
  });
}
```

### 2.3 Authentication Models

```dart
/// Authentication state
class AuthState {
  final User? user;
  final AuthStatus status;
  final String? accessToken;
  final String? refreshToken;
  final DateTime? tokenExpiresAt;

  const AuthState({
    this.user,
    this.status = AuthStatus.unauthenticated,
    this.accessToken,
    this.refreshToken,
    this.tokenExpiresAt,
  });

  bool get isAuthenticated => status == AuthStatus.authenticated;
  bool get isTokenExpired =>
      tokenExpiresAt != null && DateTime.now().isAfter(tokenExpiresAt!);
}

enum AuthStatus {
  unknown,
  authenticated,
  unauthenticated,
  loading,
}

/// Login request
class LoginRequest {
  final String email;
  final String password;
  final bool rememberMe;

  const LoginRequest({
    required this.email,
    required this.password,
    this.rememberMe = true,
  });
}

/// Registration request
class RegisterRequest {
  final String email;
  final String password;
  final String? phone;
  final String? displayName;
  final bool acceptTerms;
  final bool acceptMarketing;

  const RegisterRequest({
    required this.email,
    required this.password,
    this.phone,
    this.displayName,
    required this.acceptTerms,
    this.acceptMarketing = false,
  });
}

/// Social login provider
enum SocialAuthProvider {
  google('Google', 'google_logo.png'),
  apple('Apple', 'apple_logo.png'),
  vk('ВКонтакте', 'vk_logo.png');

  final String displayName;
  final String logoAsset;
  const SocialAuthProvider(this.displayName, this.logoAsset);
}

/// Password reset request
class PasswordResetRequest {
  final String email;
  const PasswordResetRequest({required this.email});
}

/// Profile update request
class ProfileUpdateRequest {
  final String? displayName;
  final String? username;
  final String? bio;
  final String? phone;
  final File? avatar;

  const ProfileUpdateRequest({
    this.displayName,
    this.username,
    this.bio,
    this.phone,
    this.avatar,
  });
}
```

### 2.4 Cooking History & Stats

```dart
/// User cooking history entry
class CookingHistoryEntry {
  final String id;
  final String userId;
  final String? deviceId;
  final String? recipeId;
  final Recipe? recipe;

  // Cooking details
  final CookingProgram program;
  final int temperature;
  final int durationSeconds;
  final HeatingMode heatingMode;

  // Timestamps
  final DateTime startedAt;
  final DateTime? completedAt;

  // Result
  final CookingOutcome outcome;
  final String? notes;
  final int? rating;            // 1-5 stars

  const CookingHistoryEntry({
    required this.id,
    required this.userId,
    this.deviceId,
    this.recipeId,
    this.recipe,
    required this.program,
    required this.temperature,
    required this.durationSeconds,
    required this.heatingMode,
    required this.startedAt,
    this.completedAt,
    required this.outcome,
    this.notes,
    this.rating,
  });
}

enum CookingOutcome {
  completed('Завершено'),
  cancelled('Отменено'),
  error('Ошибка');

  final String displayName;
  const CookingOutcome(this.displayName);
}

/// User cooking statistics
class CookingStats {
  final int totalSessions;
  final int totalMinutes;
  final int recipesCooked;
  final int uniqueRecipes;
  final Map<CookingProgram, int> programUsage;
  final Map<RecipeCategory, int> categoryStats;
  final List<DateTime> activityDays;        // For streak calculation
  final int currentStreak;
  final int longestStreak;
  final Recipe? mostCookedRecipe;
  final CookingProgram? favoriteProgram;

  const CookingStats({
    this.totalSessions = 0,
    this.totalMinutes = 0,
    this.recipesCooked = 0,
    this.uniqueRecipes = 0,
    this.programUsage = const {},
    this.categoryStats = const {},
    this.activityDays = const [],
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.mostCookedRecipe,
    this.favoriteProgram,
  });
}
```

---

## 3. API Contracts

### 3.1 Authentication Endpoints

```yaml
# Authentication API

# Register new user
POST /api/v1/auth/register
  Body: RegisterRequest
  Response:
    user: User
    access_token: string
    refresh_token: string
    expires_at: datetime

# Login
POST /api/v1/auth/login
  Body: LoginRequest
  Response:
    user: User
    access_token: string
    refresh_token: string
    expires_at: datetime

# Logout
POST /api/v1/auth/logout
  Headers:
    - Authorization: Bearer {token}
  Response: { success: bool }

# Refresh token
POST /api/v1/auth/refresh
  Body:
    refresh_token: string
  Response:
    access_token: string
    refresh_token: string
    expires_at: datetime

# Social login
POST /api/v1/auth/social/{provider}
  Body:
    token: string (provider token)
    nonce: string? (for Apple)
  Response: same as login

# Request password reset
POST /api/v1/auth/password/reset
  Body:
    email: string
  Response: { success: bool, message: string }

# Confirm password reset
POST /api/v1/auth/password/confirm
  Body:
    token: string
    password: string
  Response: { success: bool }

# Verify email
POST /api/v1/auth/verify-email
  Body:
    token: string
  Response: { success: bool }

# Resend verification email
POST /api/v1/auth/verify-email/resend
  Response: { success: bool }
```

### 3.2 User Profile Endpoints

```yaml
# User Profile API

# Get current user
GET /api/v1/users/me
  Response: User

# Update profile
PATCH /api/v1/users/me
  Body: ProfileUpdateRequest (multipart for avatar)
  Response: User

# Upload avatar
POST /api/v1/users/me/avatar
  Body:
    - avatar: File (multipart)
  Response: { avatar_url: string }

# Delete avatar
DELETE /api/v1/users/me/avatar
  Response: { success: bool }

# Change password
POST /api/v1/users/me/password
  Body:
    current_password: string
    new_password: string
  Response: { success: bool }

# Change email
POST /api/v1/users/me/email
  Body:
    new_email: string
    password: string
  Response: { success: bool, verification_sent: bool }

# Delete account
DELETE /api/v1/users/me
  Body:
    password: string
    reason: string?
  Response: { success: bool }

# Export user data (GDPR)
POST /api/v1/users/me/export
  Response: { request_id: string, estimated_time: string }

# Get export status
GET /api/v1/users/me/export/{request_id}
  Response: { status: string, download_url: string? }
```

### 3.3 Preferences Endpoints

```yaml
# User Preferences API

# Get all preferences
GET /api/v1/users/me/preferences
  Response: UserPreferences

# Update preferences (partial)
PATCH /api/v1/users/me/preferences
  Body: Partial<UserPreferences>
  Response: UserPreferences

# Get dietary preferences
GET /api/v1/users/me/preferences/dietary
  Response: DietaryPreferences

# Update dietary preferences
PUT /api/v1/users/me/preferences/dietary
  Body: DietaryPreferences
  Response: DietaryPreferences

# Get notification preferences
GET /api/v1/users/me/preferences/notifications
  Response: NotificationPreferences

# Update notification preferences
PUT /api/v1/users/me/preferences/notifications
  Body: NotificationPreferences
  Response: NotificationPreferences

# Get privacy settings
GET /api/v1/users/me/preferences/privacy
  Response: PrivacySettings

# Update privacy settings
PUT /api/v1/users/me/preferences/privacy
  Body: PrivacySettings
  Response: PrivacySettings
```

### 3.4 History & Stats Endpoints

```yaml
# Cooking History API

# Get cooking history
GET /api/v1/users/me/cooking-history
  Query Parameters:
    - page: int
    - limit: int
    - device_id: string?
    - from_date: date?
    - to_date: date?
  Response: PaginatedResponse<CookingHistoryEntry>

# Get cooking stats
GET /api/v1/users/me/cooking-stats
  Query Parameters:
    - period: string (week|month|year|all)
  Response: CookingStats

# Add note/rating to history entry
PATCH /api/v1/users/me/cooking-history/{id}
  Body:
    notes: string?
    rating: int?
  Response: CookingHistoryEntry

# Delete history entry
DELETE /api/v1/users/me/cooking-history/{id}
  Response: { success: bool }
```

---

## 4. State Management (Cubit)

### 4.1 Auth Cubit

```dart
/// Authentication state
@freezed
class AuthState with _$AuthState {
  const AuthState._();

  const factory AuthState({
    User? user,
    @Default(AuthStatus.unknown) AuthStatus status,
    String? accessToken,
    String? refreshToken,
    DateTime? tokenExpiresAt,
  }) = _AuthState;

  bool get isAuthenticated => status == AuthStatus.authenticated;
  bool get isTokenExpired =>
      tokenExpiresAt != null && DateTime.now().isAfter(tokenExpiresAt!);
}

/// Auth cubit
class AuthCubit extends Cubit<AuthState> {
  final AuthRepository _authRepository;
  final SecureStorage _secureStorage;

  AuthCubit({
    required AuthRepository authRepository,
    required SecureStorage secureStorage,
  }) : _authRepository = authRepository,
       _secureStorage = secureStorage,
       super(const AuthState(status: AuthStatus.unknown)) {
    _initializeAuth();
  }

  Future<void> _initializeAuth() async {
    try {
      final tokens = await _secureStorage.getTokens();
      if (tokens != null) {
        final user = await _authRepository.getCurrentUser();
        emit(AuthState(
          user: user,
          status: AuthStatus.authenticated,
          accessToken: tokens.accessToken,
          refreshToken: tokens.refreshToken,
          tokenExpiresAt: tokens.expiresAt,
        ));
      } else {
        emit(const AuthState(status: AuthStatus.unauthenticated));
      }
    } catch (e) {
      emit(const AuthState(status: AuthStatus.unauthenticated));
    }
  }

  Future<void> login(LoginRequest request) async {
    emit(const AuthState(status: AuthStatus.loading));

    try {
      final response = await _authRepository.login(request);
      await _secureStorage.saveTokens(
        accessToken: response.accessToken,
        refreshToken: response.refreshToken,
        expiresAt: response.expiresAt,
      );

      emit(AuthState(
        user: response.user,
        status: AuthStatus.authenticated,
        accessToken: response.accessToken,
        refreshToken: response.refreshToken,
        tokenExpiresAt: response.expiresAt,
      ));
    } catch (e) {
      emit(const AuthState(status: AuthStatus.unauthenticated));
      rethrow;
    }
  }

  Future<void> register(RegisterRequest request) async {
    emit(const AuthState(status: AuthStatus.loading));

    try {
      final response = await _authRepository.register(request);
      await _secureStorage.saveTokens(
        accessToken: response.accessToken,
        refreshToken: response.refreshToken,
        expiresAt: response.expiresAt,
      );

      emit(AuthState(
        user: response.user,
        status: AuthStatus.authenticated,
        accessToken: response.accessToken,
        refreshToken: response.refreshToken,
        tokenExpiresAt: response.expiresAt,
      ));
    } catch (e) {
      emit(const AuthState(status: AuthStatus.unauthenticated));
      rethrow;
    }
  }

  Future<void> loginWithSocial(SocialAuthProvider provider, String token) async {
    emit(const AuthState(status: AuthStatus.loading));

    try {
      final response = await _authRepository.socialLogin(provider, token);
      await _secureStorage.saveTokens(
        accessToken: response.accessToken,
        refreshToken: response.refreshToken,
        expiresAt: response.expiresAt,
      );

      emit(AuthState(
        user: response.user,
        status: AuthStatus.authenticated,
        accessToken: response.accessToken,
        refreshToken: response.refreshToken,
        tokenExpiresAt: response.expiresAt,
      ));
    } catch (e) {
      emit(const AuthState(status: AuthStatus.unauthenticated));
      rethrow;
    }
  }

  Future<void> logout() async {
    try {
      await _authRepository.logout();
    } finally {
      await _secureStorage.clearTokens();
      emit(const AuthState(status: AuthStatus.unauthenticated));
    }
  }

  Future<void> refreshToken() async {
    if (state.refreshToken == null) {
      await logout();
      return;
    }

    try {
      final response = await _authRepository.refreshToken(state.refreshToken!);
      await _secureStorage.saveTokens(
        accessToken: response.accessToken,
        refreshToken: response.refreshToken,
        expiresAt: response.expiresAt,
      );

      emit(state.copyWith(
        accessToken: response.accessToken,
        refreshToken: response.refreshToken,
        tokenExpiresAt: response.expiresAt,
      ));
    } catch (e) {
      await logout();
    }
  }
}
```

### 4.2 User Preferences Cubit

```dart
/// User preferences state
@freezed
class UserPreferencesState with _$UserPreferencesState {
  const factory UserPreferencesState.initial() = UserPreferencesInitial;
  const factory UserPreferencesState.loading() = UserPreferencesLoading;
  const factory UserPreferencesState.loaded(UserPreferences preferences) = UserPreferencesLoaded;
  const factory UserPreferencesState.error(String message) = UserPreferencesError;
}

/// Cooking stats period
enum StatsPeriod { week, month, year, all }

/// Preferences cubit
class UserPreferencesCubit extends Cubit<UserPreferencesState> {
  final UserRepository _repository;

  UserPreferencesCubit(this._repository)
      : super(const UserPreferencesState.initial()) {
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    emit(const UserPreferencesState.loading());
    try {
      final prefs = await _repository.getPreferences();
      emit(UserPreferencesState.loaded(prefs));
    } catch (e) {
      emit(UserPreferencesState.error(e.toString()));
    }
  }

  Future<void> updateDietary(DietaryPreferences dietary) async {
    final currentState = state;
    if (currentState is! UserPreferencesLoaded) return;

    final current = currentState.preferences;

    // Optimistic update
    emit(UserPreferencesState.loaded(current.copyWith(dietary: dietary)));

    try {
      await _repository.updateDietaryPreferences(dietary);
    } catch (e) {
      // Revert on error
      emit(UserPreferencesState.loaded(current));
      rethrow;
    }
  }

  Future<void> updateNotifications(NotificationPreferences notifications) async {
    final currentState = state;
    if (currentState is! UserPreferencesLoaded) return;

    final current = currentState.preferences;

    emit(UserPreferencesState.loaded(current.copyWith(notifications: notifications)));

    try {
      await _repository.updateNotificationPreferences(notifications);
    } catch (e) {
      emit(UserPreferencesState.loaded(current));
      rethrow;
    }
  }

  Future<void> updateAppSettings(AppSettings settings) async {
    final currentState = state;
    if (currentState is! UserPreferencesLoaded) return;

    final current = currentState.preferences;

    emit(UserPreferencesState.loaded(current.copyWith(app: settings)));

    try {
      await _repository.updateAppSettings(settings);
    } catch (e) {
      emit(UserPreferencesState.loaded(current));
      rethrow;
    }
  }

  Future<void> updatePrivacy(PrivacySettings privacy) async {
    final currentState = state;
    if (currentState is! UserPreferencesLoaded) return;

    final current = currentState.preferences;

    emit(UserPreferencesState.loaded(current.copyWith(privacy: privacy)));

    try {
      await _repository.updatePrivacySettings(privacy);
    } catch (e) {
      emit(UserPreferencesState.loaded(current));
      rethrow;
    }
  }
}
```

---

## 5. UI Components

### 5.1 Screen Structure

```
profile/
├── pages/
│   ├── auth/
│   │   ├── login_page.dart           # Login screen
│   │   ├── register_page.dart        # Registration
│   │   ├── forgot_password_page.dart # Password reset
│   │   └── verify_email_page.dart    # Email verification
│   ├── profile_page.dart             # Main profile
│   ├── edit_profile_page.dart        # Edit profile
│   ├── settings_page.dart            # Settings hub
│   ├── settings/
│   │   ├── dietary_settings_page.dart
│   │   ├── notification_settings_page.dart
│   │   ├── privacy_settings_page.dart
│   │   ├── app_settings_page.dart
│   │   └── device_settings_page.dart
│   ├── cooking_history_page.dart     # History list
│   ├── cooking_stats_page.dart       # Statistics
│   ├── my_devices_page.dart          # Paired devices
│   ├── help_page.dart                # FAQ & support
│   └── about_page.dart               # App info
├── widgets/
│   ├── auth/
│   │   ├── auth_text_field.dart      # Styled input
│   │   ├── password_field.dart       # With visibility toggle
│   │   ├── social_login_buttons.dart # Google/Apple/VK
│   │   └── terms_checkbox.dart       # Accept terms
│   ├── profile/
│   │   ├── profile_header.dart       # Avatar, name, stats
│   │   ├── avatar_picker.dart        # Change avatar
│   │   ├── stats_card.dart           # Cooking statistics
│   │   └── menu_tile.dart            # Settings menu item
│   ├── settings/
│   │   ├── settings_section.dart     # Section header
│   │   ├── settings_toggle.dart      # On/off switch
│   │   ├── settings_dropdown.dart    # Selection
│   │   ├── settings_slider.dart      # Range value
│   │   └── allergy_selector.dart     # Multi-select chips
│   └── history/
│       ├── history_tile.dart         # Single entry
│       ├── history_filter.dart       # Filter options
│       └── activity_calendar.dart    # GitHub-style calendar
└── blocs/
    ├── auth_cubit.dart
    ├── profile_cubit.dart
    └── preferences_cubit.dart
```

### 5.2 Key Widget Specifications

#### Profile Header Widget
```dart
/// User profile header with avatar and stats
class ProfileHeader extends StatelessWidget {
  // Structure:
  // ┌─────────────────────────────────────────┐
  // │                                         │
  // │          ┌──────────────┐              │
  // │          │              │              │
  // │          │   [Avatar]   │              │
  // │          │     80px     │              │
  // │          │              │              │
  // │          └──────────────┘              │
  // │                                         │
  // │           Иван Петров                   │
  // │           @ivan_cooks ✓                 │
  // │                                         │
  // │   ┌──────┬────────┬────────┬──────┐   │
  // │   │  42  │   156  │   89   │  12  │   │
  // │   │рецеп.│готовок │подписч.│подпис│   │
  // │   └──────┴────────┴────────┴──────┘   │
  // │                                         │
  // │   🍳 DEMIAND TISON · 3 месяца          │
  // │                                         │
  // │     [Редактировать профиль]            │
  // │                                         │
  // └─────────────────────────────────────────┘

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, authState) {
        final user = authState.user;
        if (user == null) return SizedBox.shrink();

        return BlocBuilder<CookingStatsCubit, CookingStatsState>(
          builder: (context, statsState) {

    return Column(
      children: [
        // Avatar
        GestureDetector(
          onTap: () => _showAvatarOptions(context),
          child: Stack(
            children: [
              CircleAvatar(
                radius: 40,
                backgroundImage: user.avatarUrl != null
                    ? NetworkImage(user.avatarUrl!)
                    : null,
                child: user.avatarUrl == null
                    ? Icon(Icons.person, size: 40)
                    : null,
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: CircleAvatar(
                  radius: 14,
                  backgroundColor: Theme.of(context).primaryColor,
                  child: Icon(Icons.camera_alt, size: 14, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 12),

        // Name & username
        Text(
          user.displayName ?? 'Пользователь',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        if (user.username != null)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '@${user.username}',
                style: TextStyle(color: Colors.grey),
              ),
              if (user.demigram.isVerified)
                Padding(
                  padding: EdgeInsets.only(left: 4),
                  child: Icon(Icons.verified, size: 16, color: Colors.blue),
                ),
            ],
          ),
        SizedBox(height: 16),

        // Stats row
        if (statsState is CookingStatsLoaded)
          _buildStatsRow(context, statsState.stats)
        else if (statsState is CookingStatsLoading)
          CircularProgressIndicator()
        else
          SizedBox.shrink(),
        SizedBox(height: 16),

        // Edit button
        OutlinedButton(
          onPressed: () => Navigator.pushNamed(context, '/edit-profile'),
          child: Text('Редактировать профиль'),
        ),
      ],
    );
          },
        );
      },
    );
  }

  Widget _buildStatsRow(BuildContext context, CookingStats stats) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _StatItem(value: stats.uniqueRecipes, label: 'рецептов'),
        _StatItem(value: stats.totalSessions, label: 'готовок'),
        _StatItem(value: 156, label: 'подписч.'),
        _StatItem(value: 89, label: 'подписки'),
      ],
    );
  }
}

class _StatItem extends StatelessWidget {
  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          _formatNumber(value),
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        Text(
          label,
          style: TextStyle(color: Colors.grey, fontSize: 12),
        ),
      ],
    );
  }

  String _formatNumber(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }
}
```

#### Settings Menu
```dart
/// Settings page with grouped options
class SettingsPage extends StatelessWidget {
  // Structure:
  // ┌─────────────────────────────────────────┐
  // │  Настройки                              │
  // ├─────────────────────────────────────────┤
  // │  АККАУНТ                                │
  // │  ┌─────────────────────────────────┐    │
  // │  │ 👤 Редактировать профиль     → │    │
  // │  │ 🔒 Изменить пароль           → │    │
  // │  │ 📧 Изменить email            → │    │
  // │  └─────────────────────────────────┘    │
  // │                                         │
  // │  ПРЕДПОЧТЕНИЯ                           │
  // │  ┌─────────────────────────────────┐    │
  // │  │ 🥗 Диетические настройки     → │    │
  // │  │ 🔔 Уведомления               → │    │
  // │  │ 🎨 Тема приложения           → │    │
  // │  │ 🌍 Язык                      → │    │
  // │  └─────────────────────────────────┘    │
  // │                                         │
  // │  УСТРОЙСТВА                             │
  // │  ┌─────────────────────────────────┐    │
  // │  │ 📱 Мои устройства            → │    │
  // │  │ ➕ Добавить устройство       → │    │
  // │  └─────────────────────────────────┘    │
  // │                                         │
  // │  КОНФИДЕНЦИАЛЬНОСТЬ                     │
  // │  ┌─────────────────────────────────┐    │
  // │  │ 🔐 Настройки приватности     → │    │
  // │  │ 📊 Экспорт данных            → │    │
  // │  │ 🗑️ Удалить аккаунт          → │    │
  // │  └─────────────────────────────────┘    │
  // │                                         │
  // │  ПОДДЕРЖКА                              │
  // │  ┌─────────────────────────────────┐    │
  // │  │ ❓ Помощь и FAQ              → │    │
  // │  │ 📝 Связаться с нами          → │    │
  // │  │ ℹ️ О приложении              → │    │
  // │  └─────────────────────────────────┘    │
  // │                                         │
  // │         [Выйти из аккаунта]            │
  // │                                         │
  // │              Версия 2.11.0              │
  // └─────────────────────────────────────────┘

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Настройки')),
      body: ListView(
        children: [
          SettingsSection(
            title: 'АККАУНТ',
            children: [
              SettingsTile(
                icon: Icons.person,
                title: 'Редактировать профиль',
                onTap: () => Navigator.pushNamed(context, '/edit-profile'),
              ),
              SettingsTile(
                icon: Icons.lock,
                title: 'Изменить пароль',
                onTap: () => Navigator.pushNamed(context, '/change-password'),
              ),
              SettingsTile(
                icon: Icons.email,
                title: 'Изменить email',
                onTap: () => Navigator.pushNamed(context, '/change-email'),
              ),
            ],
          ),
          SettingsSection(
            title: 'ПРЕДПОЧТЕНИЯ',
            children: [
              SettingsTile(
                icon: Icons.restaurant,
                title: 'Диетические настройки',
                onTap: () => Navigator.pushNamed(context, '/dietary-settings'),
              ),
              SettingsTile(
                icon: Icons.notifications,
                title: 'Уведомления',
                onTap: () => Navigator.pushNamed(context, '/notification-settings'),
              ),
              SettingsTile(
                icon: Icons.palette,
                title: 'Тема приложения',
                trailing: _buildThemeDropdown(context),
              ),
              SettingsTile(
                icon: Icons.language,
                title: 'Язык',
                trailing: Text('Русский'),
                onTap: () => Navigator.pushNamed(context, '/language-settings'),
              ),
            ],
          ),
          // ... more sections

          SizedBox(height: 24),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: OutlinedButton(
              onPressed: () => _confirmLogout(context),
              style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
              child: Text('Выйти из аккаунта'),
            ),
          ),
          SizedBox(height: 24),
          Center(
            child: Text(
              'Версия 2.11.0',
              style: TextStyle(color: Colors.grey),
            ),
          ),
          SizedBox(height: 24),
        ],
      ),
    );
  }
}
```

---

## 6. Security Considerations

### 6.1 Token Management

```dart
/// Secure storage for authentication tokens
class SecureStorage {
  final FlutterSecureStorage _storage;

  SecureStorage() : _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
  );

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
    required DateTime expiresAt,
  }) async {
    await Future.wait([
      _storage.write(key: 'access_token', value: accessToken),
      _storage.write(key: 'refresh_token', value: refreshToken),
      _storage.write(key: 'expires_at', value: expiresAt.toIso8601String()),
    ]);
  }

  Future<AuthTokens?> getTokens() async {
    final results = await Future.wait([
      _storage.read(key: 'access_token'),
      _storage.read(key: 'refresh_token'),
      _storage.read(key: 'expires_at'),
    ]);

    if (results[0] == null || results[1] == null) return null;

    return AuthTokens(
      accessToken: results[0]!,
      refreshToken: results[1]!,
      expiresAt: results[2] != null
          ? DateTime.parse(results[2]!)
          : DateTime.now().add(Duration(hours: 1)),
    );
  }

  Future<void> clearTokens() async {
    await Future.wait([
      _storage.delete(key: 'access_token'),
      _storage.delete(key: 'refresh_token'),
      _storage.delete(key: 'expires_at'),
    ]);
  }
}

class AuthTokens {
  final String accessToken;
  final String refreshToken;
  final DateTime expiresAt;

  AuthTokens({
    required this.accessToken,
    required this.refreshToken,
    required this.expiresAt,
  });
}
```

### 6.2 Biometric Authentication

```dart
/// Biometric authentication service
class BiometricService {
  final LocalAuthentication _localAuth;

  BiometricService() : _localAuth = LocalAuthentication();

  Future<bool> isAvailable() async {
    return await _localAuth.canCheckBiometrics ||
           await _localAuth.isDeviceSupported();
  }

  Future<List<BiometricType>> getAvailableTypes() async {
    return await _localAuth.getAvailableBiometrics();
  }

  Future<bool> authenticate({String reason = 'Подтвердите вход'}) async {
    try {
      return await _localAuth.authenticate(
        localizedReason: reason,
        options: AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: true,
        ),
      );
    } catch (e) {
      return false;
    }
  }
}
```

---

## 7. Localization

```dart
abstract class ProfileStrings {
  // Auth
  static const String login = 'Вход';
  static const String register = 'Регистрация';
  static const String email = 'Email';
  static const String password = 'Пароль';
  static const String confirmPassword = 'Подтвердите пароль';
  static const String forgotPassword = 'Забыли пароль?';
  static const String loginButton = 'Войти';
  static const String registerButton = 'Зарегистрироваться';
  static const String orContinueWith = 'или войти через';
  static const String acceptTerms = 'Я принимаю условия использования';
  static const String noAccount = 'Нет аккаунта?';
  static const String hasAccount = 'Уже есть аккаунт?';

  // Profile
  static const String profile = 'Профиль';
  static const String editProfile = 'Редактировать профиль';
  static const String displayName = 'Имя';
  static const String username = 'Имя пользователя';
  static const String bio = 'О себе';
  static const String changeAvatar = 'Изменить фото';

  // Settings
  static const String settings = 'Настройки';
  static const String account = 'Аккаунт';
  static const String preferences = 'Предпочтения';
  static const String devices = 'Устройства';
  static const String privacy = 'Конфиденциальность';
  static const String support = 'Поддержка';
  static const String changePassword = 'Изменить пароль';
  static const String changeEmail = 'Изменить email';
  static const String dietarySettings = 'Диетические настройки';
  static const String notifications = 'Уведомления';
  static const String theme = 'Тема';
  static const String language = 'Язык';
  static const String privacySettings = 'Настройки приватности';
  static const String exportData = 'Экспорт данных';
  static const String deleteAccount = 'Удалить аккаунт';
  static const String help = 'Помощь и FAQ';
  static const String contactUs = 'Связаться с нами';
  static const String about = 'О приложении';
  static const String logout = 'Выйти из аккаунта';
  static const String version = 'Версия';

  // History
  static const String cookingHistory = 'История готовки';
  static const String cookingStats = 'Статистика';
  static const String totalCookings = 'Всего готовок';
  static const String totalMinutes = 'Минут приготовления';
  static const String favoriteProgram = 'Любимая программа';
  static const String currentStreak = 'Текущая серия';

  // Errors
  static const String invalidEmail = 'Неверный email';
  static const String passwordTooShort = 'Пароль слишком короткий';
  static const String passwordsDontMatch = 'Пароли не совпадают';
  static const String loginFailed = 'Ошибка входа';
  static const String registerFailed = 'Ошибка регистрации';
}
```

---

**Previous Module:** [05_ecommerce_catalog.md](./05_ecommerce_catalog.md)
**Next:** [Architecture Document](../architecture/README.md)
