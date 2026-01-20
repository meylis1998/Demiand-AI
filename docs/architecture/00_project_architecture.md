# SmartChef Clone - Project Architecture

## Overview

This document defines the overall architecture for the SmartChef clone project, a Flutter-based superapp that mimics the DEMIAND ecosystem. The architecture follows Clean Architecture principles with a modular, scalable design that supports feature isolation while enabling cross-module communication.

---

## 1. Project Structure

```
smartchef/
├── lib/
│   ├── main.dart
│   ├── app.dart
│   ├── bootstrap.dart
│   │
│   ├── core/                          # Shared infrastructure
│   │   ├── api/
│   │   │   ├── api_client.dart
│   │   │   ├── api_interceptors.dart
│   │   │   ├── api_endpoints.dart
│   │   │   └── api_exceptions.dart
│   │   │
│   │   ├── cache/
│   │   │   ├── cache_manager.dart
│   │   │   ├── hive_cache.dart
│   │   │   └── cache_policy.dart
│   │   │
│   │   ├── config/
│   │   │   ├── app_config.dart
│   │   │   ├── environment.dart
│   │   │   └── feature_flags.dart
│   │   │
│   │   ├── di/
│   │   │   ├── injection.dart
│   │   │   ├── injection.config.dart
│   │   │   └── module_registrar.dart
│   │   │
│   │   ├── error/
│   │   │   ├── failures.dart
│   │   │   ├── exceptions.dart
│   │   │   └── error_handler.dart
│   │   │
│   │   ├── extensions/
│   │   │   ├── context_extensions.dart
│   │   │   ├── string_extensions.dart
│   │   │   └── datetime_extensions.dart
│   │   │
│   │   ├── network/
│   │   │   ├── network_info.dart
│   │   │   ├── connectivity_service.dart
│   │   │   └── websocket_manager.dart
│   │   │
│   │   ├── router/
│   │   │   ├── app_router.dart
│   │   │   ├── route_guards.dart
│   │   │   └── deep_link_handler.dart
│   │   │
│   │   ├── services/
│   │   │   ├── analytics_service.dart
│   │   │   ├── crash_reporting.dart
│   │   │   ├── notification_service.dart
│   │   │   └── secure_storage.dart
│   │   │
│   │   ├── theme/
│   │   │   ├── app_theme.dart
│   │   │   ├── colors.dart
│   │   │   ├── typography.dart
│   │   │   └── spacing.dart
│   │   │
│   │   └── utils/
│   │       ├── validators.dart
│   │       ├── formatters.dart
│   │       └── debouncer.dart
│   │
│   ├── shared/                        # Shared UI & domain components
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   │   ├── user.dart
│   │   │   │   └── pagination.dart
│   │   │   └── usecases/
│   │   │       └── usecase.dart
│   │   │
│   │   └── presentation/
│   │       ├── widgets/
│   │       │   ├── app_bar.dart
│   │       │   ├── bottom_nav.dart
│   │       │   ├── loading_indicator.dart
│   │       │   ├── error_widget.dart
│   │       │   ├── image_viewer.dart
│   │       │   ├── rating_stars.dart
│   │       │   └── shimmer_placeholder.dart
│   │       │
│   │       └── pages/
│   │           ├── splash_page.dart
│   │           └── error_page.dart
│   │
│   └── features/                      # Feature modules
│       ├── auth/                      # Authentication module
│       │   ├── data/
│       │   ├── domain/
│       │   └── presentation/
│       │
│       ├── recipes/                   # Recipe System (Module 1)
│       │   ├── data/
│       │   ├── domain/
│       │   └── presentation/
│       │
│       ├── ai_assistant/              # AI Assistant (Module 2)
│       │   ├── data/
│       │   ├── domain/
│       │   └── presentation/
│       │
│       ├── demigram/                  # Social Network (Module 3)
│       │   ├── data/
│       │   ├── domain/
│       │   └── presentation/
│       │
│       ├── devices/                   # IoT Control (Module 4)
│       │   ├── data/
│       │   ├── domain/
│       │   └── presentation/
│       │
│       ├── shop/                      # E-Commerce (Module 5)
│       │   ├── data/
│       │   ├── domain/
│       │   └── presentation/
│       │
│       └── profile/                   # User Profile (Module 6)
│           ├── data/
│           ├── domain/
│           └── presentation/
│
├── test/
│   ├── core/
│   ├── shared/
│   ├── features/
│   ├── integration/
│   └── fixtures/
│
├── assets/
│   ├── images/
│   ├── icons/
│   ├── fonts/
│   └── animations/
│
└── l10n/
    ├── app_en.arb
    └── app_ru.arb
```

---

## 2. Clean Architecture Layers

Each feature module follows a strict three-layer architecture:

```
┌─────────────────────────────────────────────────────────────┐
│                    PRESENTATION LAYER                        │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────────────┐ │
│  │    Pages    │  │   Widgets   │  │    BLoC / Cubit     │ │
│  └─────────────┘  └─────────────┘  └─────────────────────┘ │
│                           │                                  │
│                           ▼                                  │
├─────────────────────────────────────────────────────────────┤
│                      DOMAIN LAYER                            │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────────────┐ │
│  │  Entities   │  │  Use Cases  │  │  Repository (abs)   │ │
│  └─────────────┘  └─────────────┘  └─────────────────────┘ │
│                           │                                  │
│                           ▼                                  │
├─────────────────────────────────────────────────────────────┤
│                       DATA LAYER                             │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────────────┐ │
│  │   Models    │  │ Data Sources│  │  Repository (impl)  │ │
│  └─────────────┘  └─────────────┘  └─────────────────────┘ │
└─────────────────────────────────────────────────────────────┘
```

### 2.1 Layer Responsibilities

**Presentation Layer:**
- UI components (Pages, Widgets)
- State management (BLoC/Cubit exclusively)
- User interaction handling
- Navigation triggers

**Domain Layer:**
- Business entities (pure Dart classes)
- Use cases (single responsibility business logic)
- Repository interfaces (contracts)
- Value objects

**Data Layer:**
- Data models (JSON serialization)
- Remote data sources (API calls)
- Local data sources (Cache, Database)
- Repository implementations

### 2.2 Feature Module Template

```dart
// features/recipes/
├── data/
│   ├── datasources/
│   │   ├── recipe_remote_datasource.dart
│   │   └── recipe_local_datasource.dart
│   ├── models/
│   │   ├── recipe_model.dart
│   │   └── recipe_model.g.dart
│   └── repositories/
│       └── recipe_repository_impl.dart
│
├── domain/
│   ├── entities/
│   │   ├── recipe.dart
│   │   └── ingredient.dart
│   ├── repositories/
│   │   └── recipe_repository.dart
│   └── usecases/
│       ├── get_recipes.dart
│       ├── get_recipe_detail.dart
│       ├── search_recipes.dart
│       └── save_favorite_recipe.dart
│
└── presentation/
    ├── bloc/
    │   ├── recipe_list/
    │   │   ├── recipe_list_bloc.dart
    │   │   ├── recipe_list_event.dart
    │   │   └── recipe_list_state.dart
    │   └── recipe_detail/
    │       └── ...
    ├── pages/
    │   ├── recipe_list_page.dart
    │   ├── recipe_detail_page.dart
    │   └── cooking_mode_page.dart
    └── widgets/
        ├── recipe_card.dart
        ├── ingredient_list.dart
        └── nutrition_badge.dart
```

---

## 3. Dependency Injection

Using `get_it` with `injectable` for compile-time DI setup.

### 3.1 Core Injection Configuration

```dart
// lib/core/di/injection.dart
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';

import 'injection.config.dart';

final getIt = GetIt.instance;

@InjectableInit(
  initializerName: 'init',
  preferRelativeImports: true,
  asExtension: true,
)
Future<void> configureDependencies(String environment) async {
  await getIt.init(environment: environment);
}

abstract class Env {
  static const dev = 'dev';
  static const staging = 'staging';
  static const prod = 'prod';
  static const test = 'test';
}
```

### 3.2 Module Registration

```dart
// lib/core/di/modules/network_module.dart
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

@module
abstract class NetworkModule {
  @lazySingleton
  Dio dio(AppConfig config, AuthInterceptor authInterceptor) {
    final dio = Dio(BaseOptions(
      baseUrl: config.apiBaseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));

    dio.interceptors.addAll([
      authInterceptor,
      LogInterceptor(requestBody: true, responseBody: true),
      RetryInterceptor(dio: dio, retries: 3),
    ]);

    return dio;
  }

  @lazySingleton
  ApiClient apiClient(Dio dio) => ApiClient(dio);
}

// lib/core/di/modules/storage_module.dart
@module
abstract class StorageModule {
  @preResolve
  @lazySingleton
  Future<SharedPreferences> sharedPreferences() => SharedPreferences.getInstance();

  @preResolve
  @lazySingleton
  Future<HiveInterface> hive() async {
    await Hive.initFlutter();
    return Hive;
  }

  @lazySingleton
  SecureStorage secureStorage() => const FlutterSecureStorage();
}
```

### 3.3 Feature Module Registration

```dart
// lib/features/recipes/di/recipe_module.dart
import 'package:injectable/injectable.dart';

@module
abstract class RecipeModule {
  @lazySingleton
  RecipeRepository recipeRepository(
    RecipeRemoteDataSource remote,
    RecipeLocalDataSource local,
    NetworkInfo networkInfo,
  ) => RecipeRepositoryImpl(
    remoteDataSource: remote,
    localDataSource: local,
    networkInfo: networkInfo,
  );
}

// Auto-registered with @injectable annotation
@injectable
class GetRecipesUseCase {
  final RecipeRepository _repository;

  GetRecipesUseCase(this._repository);

  Future<Either<Failure, List<Recipe>>> call(RecipeFilter filter) {
    return _repository.getRecipes(filter);
  }
}

@injectable
class RecipeListBloc extends Bloc<RecipeListEvent, RecipeListState> {
  final GetRecipesUseCase _getRecipes;
  final SearchRecipesUseCase _searchRecipes;

  RecipeListBloc(this._getRecipes, this._searchRecipes)
    : super(const RecipeListState.initial());
}
```

---

## 4. Navigation Architecture

Using `go_router` with type-safe routes and deep linking support.

### 4.1 Route Definitions

```dart
// lib/core/router/app_router.dart
import 'package:go_router/go_router.dart';

part 'app_router.g.dart';

@TypedGoRoute<HomeRoute>(
  path: '/',
  routes: [
    TypedGoRoute<RecipeListRoute>(path: 'recipes'),
    TypedGoRoute<RecipeDetailRoute>(path: 'recipes/:recipeId'),
    TypedGoRoute<CookingModeRoute>(path: 'recipes/:recipeId/cook'),
    TypedGoRoute<DeviceListRoute>(path: 'devices'),
    TypedGoRoute<DeviceControlRoute>(path: 'devices/:deviceId'),
    TypedGoRoute<DemigramFeedRoute>(path: 'demigram'),
    TypedGoRoute<PostDetailRoute>(path: 'demigram/posts/:postId'),
    TypedGoRoute<ShopRoute>(path: 'shop'),
    TypedGoRoute<ProductDetailRoute>(path: 'shop/products/:productId'),
    TypedGoRoute<ProfileRoute>(path: 'profile'),
    TypedGoRoute<SettingsRoute>(path: 'profile/settings'),
  ],
)
class HomeRoute extends GoRouteData {
  const HomeRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return const MainScaffold();
  }
}

@TypedGoRoute<RecipeDetailRoute>(path: 'recipes/:recipeId')
class RecipeDetailRoute extends GoRouteData {
  final String recipeId;

  const RecipeDetailRoute({required this.recipeId});

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return RecipeDetailPage(recipeId: recipeId);
  }
}
```

### 4.2 Router Configuration

```dart
// lib/core/router/router_config.dart
final appRouter = GoRouter(
  navigatorKey: rootNavigatorKey,
  initialLocation: '/',
  debugLogDiagnostics: kDebugMode,
  refreshListenable: authStateNotifier,
  redirect: _globalRedirect,
  routes: $appRoutes,
  errorBuilder: (context, state) => ErrorPage(error: state.error),
);

String? _globalRedirect(BuildContext context, GoRouterState state) {
  final authState = getIt<AuthBloc>().state;
  final isAuthRoute = state.matchedLocation.startsWith('/auth');

  if (authState is Unauthenticated && !isAuthRoute) {
    return '/auth/login?redirect=${state.matchedLocation}';
  }

  if (authState is Authenticated && isAuthRoute) {
    return state.uri.queryParameters['redirect'] ?? '/';
  }

  return null;
}
```

### 4.3 Deep Link Configuration

```dart
// lib/core/router/deep_link_handler.dart
class DeepLinkHandler {
  static const scheme = 'smartchef';
  static const host = 'app.smartchef.com';

  static final patterns = {
    // Universal links
    RegExp(r'^https://app\.smartchef\.com/recipes/(\w+)$'):
      (match) => '/recipes/${match.group(1)}',
    RegExp(r'^https://app\.smartchef\.com/demigram/posts/(\w+)$'):
      (match) => '/demigram/posts/${match.group(1)}',
    RegExp(r'^https://app\.smartchef\.com/shop/products/(\w+)$'):
      (match) => '/shop/products/${match.group(1)}',

    // Custom scheme
    RegExp(r'^smartchef://recipe/(\w+)$'):
      (match) => '/recipes/${match.group(1)}',
    RegExp(r'^smartchef://device/(\w+)$'):
      (match) => '/devices/${match.group(1)}',
  };

  String? resolve(Uri uri) {
    final uriString = uri.toString();
    for (final entry in patterns.entries) {
      final match = entry.key.firstMatch(uriString);
      if (match != null) {
        return entry.value(match);
      }
    }
    return null;
  }
}
```

---

## 5. State Management Strategy

Unified approach using **BLoC/Cubit** exclusively for all state management across the project.

### 5.1 State Management Decision Matrix

| Feature | Complexity | State Manager | Reason |
|---------|------------|---------------|--------|
| Recipe List/Detail | High | BLoC | Complex filtering, pagination, caching |
| Cooking Mode | High | BLoC | Real-time device sync, timers |
| AI Assistant | Medium | Cubit | Streaming responses, simpler state transitions |
| Demigram Feed | High | BLoC | Optimistic updates, infinite scroll |
| Device Control | High | BLoC | WebSocket sync, command queuing |
| Shop Catalog | Medium | Cubit | Simple filtering, wishlist |
| User Profile | Low | Cubit | Simple CRUD, preferences |
| Auth | Medium | BLoC | Token refresh, session management |

### 5.1.1 BLoC vs Cubit Decision Guidelines

- **Use BLoC** when: Complex event-driven logic, multiple event types, event transformers needed
- **Use Cubit** when: Simpler state transitions, direct method calls, no complex event handling

### 5.2 BLoC Pattern (Complex Features)

```dart
// lib/features/devices/presentation/bloc/device_control_bloc.dart
class DeviceControlBloc extends Bloc<DeviceControlEvent, DeviceControlState> {
  final DeviceConnectionService _connectionService;
  final SendCommandUseCase _sendCommand;
  final StreamSubscription<DeviceStatus>? _statusSubscription;

  DeviceControlBloc(this._connectionService, this._sendCommand)
      : super(const DeviceControlState.disconnected()) {
    on<ConnectToDevice>(_onConnect);
    on<DisconnectFromDevice>(_onDisconnect);
    on<SendCommand>(_onSendCommand);
    on<DeviceStatusReceived>(_onStatusReceived);
    on<StartCooking>(_onStartCooking);
    on<StopCooking>(_onStopCooking);
    on<UpdateTemperature>(_onUpdateTemperature);
    on<UpdateTimer>(_onUpdateTimer);
  }

  Future<void> _onConnect(
    ConnectToDevice event,
    Emitter<DeviceControlState> emit,
  ) async {
    emit(const DeviceControlState.connecting());

    final result = await _connectionService.connect(event.deviceId);

    result.fold(
      (failure) => emit(DeviceControlState.error(failure.message)),
      (connection) {
        _statusSubscription?.cancel();
        _statusSubscription = connection.statusStream.listen(
          (status) => add(DeviceStatusReceived(status)),
        );
        emit(DeviceControlState.connected(connection.device));
      },
    );
  }
}
```

### 5.3 Cubit Pattern (Simpler Features)

```dart
// lib/features/ai_assistant/presentation/cubit/ai_chat_cubit.dart
@injectable
class AiChatCubit extends Cubit<AiChatState> {
  final AiService _aiService;

  AiChatCubit(this._aiService) : super(const AiChatState.initial());

  Future<void> sendMessage(String message) async {
    final messages = [...state.messages, ChatMessage.user(message)];
    emit(state.copyWith(messages: messages, isLoading: true));

    final stream = _aiService.streamResponse(message);

    String fullResponse = '';
    await for (final chunk in stream) {
      fullResponse += chunk;
      emit(state.copyWith(
        messages: [...messages, ChatMessage.assistant(fullResponse)],
      ));
    }

    emit(state.copyWith(isLoading: false));
  }
}

// lib/features/ai_assistant/presentation/cubit/ai_chat_state.dart
@freezed
class AiChatState with _$AiChatState {
  const factory AiChatState({
    @Default([]) List<ChatMessage> messages,
    @Default(false) bool isLoading,
    String? error,
  }) = _AiChatState;

  const factory AiChatState.initial() = _Initial;
}

// lib/features/recipes/presentation/cubit/suggested_recipes_cubit.dart
@injectable
class SuggestedRecipesCubit extends Cubit<SuggestedRecipesState> {
  final AiService _aiService;
  final UserPreferencesRepository _prefsRepository;

  SuggestedRecipesCubit(this._aiService, this._prefsRepository)
      : super(const SuggestedRecipesState.initial());

  Future<void> loadSuggestions() async {
    emit(const SuggestedRecipesState.loading());

    final prefsResult = await _prefsRepository.getUserPreferences();

    await prefsResult.fold(
      (failure) async => emit(SuggestedRecipesState.error(failure.message)),
      (prefs) async {
        final recipes = await _aiService.suggestRecipes(prefs.dietaryRestrictions);
        emit(SuggestedRecipesState.loaded(recipes));
      },
    );
  }
}
```

---

## 6. API Client Architecture

### 6.1 Base API Client

```dart
// lib/core/api/api_client.dart
class ApiClient {
  final Dio _dio;

  ApiClient(this._dio);

  Future<T> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    T Function(Map<String, dynamic>)? fromJson,
    CachePolicy cachePolicy = CachePolicy.networkFirst,
  }) async {
    try {
      final response = await _dio.get(
        path,
        queryParameters: queryParameters,
        options: Options(extra: {'cachePolicy': cachePolicy}),
      );

      if (fromJson != null) {
        return fromJson(response.data as Map<String, dynamic>);
      }
      return response.data as T;
    } on DioException catch (e) {
      throw _mapDioException(e);
    }
  }

  Future<T> post<T>(
    String path, {
    dynamic data,
    T Function(Map<String, dynamic>)? fromJson,
  }) async {
    try {
      final response = await _dio.post(path, data: data);

      if (fromJson != null) {
        return fromJson(response.data as Map<String, dynamic>);
      }
      return response.data as T;
    } on DioException catch (e) {
      throw _mapDioException(e);
    }
  }

  ApiException _mapDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return NetworkException('Connection timeout');
      case DioExceptionType.badResponse:
        return _mapHttpError(e.response!);
      case DioExceptionType.connectionError:
        return NetworkException('No internet connection');
      default:
        return UnknownException(e.message ?? 'Unknown error');
    }
  }

  ApiException _mapHttpError(Response response) {
    final statusCode = response.statusCode ?? 0;
    final message = response.data?['message'] ?? 'Unknown error';

    switch (statusCode) {
      case 400: return ValidationException(message);
      case 401: return UnauthorizedException(message);
      case 403: return ForbiddenException(message);
      case 404: return NotFoundException(message);
      case 422: return UnprocessableException(message);
      case 429: return RateLimitException(message);
      case >= 500: return ServerException(message);
      default: return UnknownException(message);
    }
  }
}
```

### 6.2 Auth Interceptor

```dart
// lib/core/api/interceptors/auth_interceptor.dart
@injectable
class AuthInterceptor extends Interceptor {
  final SecureStorage _storage;
  final AuthBloc _authBloc;

  AuthInterceptor(this._storage, this._authBloc);

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _storage.read(key: 'access_token');
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode == 401) {
      final refreshed = await _refreshToken();
      if (refreshed) {
        // Retry original request
        final response = await _retry(err.requestOptions);
        return handler.resolve(response);
      } else {
        // Force logout
        _authBloc.add(const AuthEvent.logout());
      }
    }
    handler.next(err);
  }

  Future<bool> _refreshToken() async {
    final refreshToken = await _storage.read(key: 'refresh_token');
    if (refreshToken == null) return false;

    try {
      final response = await Dio().post(
        '${AppConfig.apiBaseUrl}/auth/refresh',
        data: {'refresh_token': refreshToken},
      );

      await _storage.write(
        key: 'access_token',
        value: response.data['access_token'],
      );
      await _storage.write(
        key: 'refresh_token',
        value: response.data['refresh_token'],
      );

      return true;
    } catch (_) {
      return false;
    }
  }
}
```

---

## 7. Cross-Module Communication

### 7.1 Event Bus for Loose Coupling

```dart
// lib/core/events/event_bus.dart
abstract class AppEvent {
  const AppEvent();
}

class RecipeStartedCooking extends AppEvent {
  final String recipeId;
  final String deviceId;
  const RecipeStartedCooking(this.recipeId, this.deviceId);
}

class DeviceStatusChanged extends AppEvent {
  final String deviceId;
  final DeviceStatus status;
  const DeviceStatusChanged(this.deviceId, this.status);
}

class UserLoggedOut extends AppEvent {
  const UserLoggedOut();
}

@lazySingleton
class EventBus {
  final _controller = StreamController<AppEvent>.broadcast();

  Stream<T> on<T extends AppEvent>() {
    return _controller.stream.whereType<T>();
  }

  void fire(AppEvent event) {
    _controller.add(event);
  }

  void dispose() {
    _controller.close();
  }
}
```

### 7.2 Module Dependencies

```
┌─────────────────────────────────────────────────────────────────┐
│                          CORE                                    │
│  (API, DI, Router, Theme, Utils, Services)                      │
└─────────────────────────────────────────────────────────────────┘
                              ▲
         ┌────────────────────┼────────────────────┐
         │                    │                    │
┌────────┴───────┐   ┌───────┴────────┐   ┌──────┴───────┐
│      AUTH      │   │     SHARED     │   │   EVENT BUS  │
│  (Foundation)  │   │   (Entities,   │   │   (Cross-    │
│                │   │    Widgets)    │   │   module)    │
└────────────────┘   └────────────────┘   └──────────────┘
         ▲                    ▲                    ▲
         │         ┌──────────┴──────────┐        │
         │         │                     │        │
┌────────┴─────────┴──┐  ┌──────────────┴────────┴────────┐
│      PROFILE        │  │           RECIPES              │
│  (User, Settings)   │  │  (List, Detail, Cooking Mode)  │
└─────────────────────┘  └───────────────────────────────┘
         │                            │
         │                            │
         │         ┌──────────────────┤
         │         │                  │
         │         ▼                  ▼
         │  ┌─────────────┐   ┌─────────────┐
         │  │   DEVICES   │◄──│  AI ASSIST  │
         │  │ (IoT Ctrl)  │   │  (Chat, CV) │
         │  └─────────────┘   └─────────────┘
         │         │
         │         │
         ▼         ▼
┌─────────────────────────┐
│        DEMIGRAM         │
│  (Social, Posts, Feed)  │
└─────────────────────────┘
         │
         ▼
┌─────────────────────────┐
│          SHOP           │
│  (Catalog, Products)    │
└─────────────────────────┘
```

---

## 8. Offline Support Strategy

### 8.1 Cache Policy

```dart
// lib/core/cache/cache_policy.dart
enum CachePolicy {
  /// Always fetch from network, cache for offline
  networkFirst,

  /// Use cache if available, refresh in background
  cacheFirst,

  /// Only use cache, never network
  cacheOnly,

  /// Only use network, never cache
  networkOnly,

  /// Use stale cache while revalidating
  staleWhileRevalidate,
}

class CacheManager {
  final HiveInterface _hive;

  Future<T?> get<T>(String key, T Function(Map<String, dynamic>) fromJson) async {
    final box = await _hive.openBox('cache');
    final cached = box.get(key);

    if (cached == null) return null;

    final entry = CacheEntry.fromJson(cached);
    if (entry.isExpired) {
      await box.delete(key);
      return null;
    }

    return fromJson(entry.data);
  }

  Future<void> put<T>(
    String key,
    T data,
    Map<String, dynamic> Function(T) toJson, {
    Duration ttl = const Duration(hours: 1),
  }) async {
    final box = await _hive.openBox('cache');
    final entry = CacheEntry(
      data: toJson(data),
      expiry: DateTime.now().add(ttl),
    );
    await box.put(key, entry.toJson());
  }
}
```

### 8.2 Offline-Aware Repository

```dart
// lib/features/recipes/data/repositories/recipe_repository_impl.dart
@LazySingleton(as: RecipeRepository)
class RecipeRepositoryImpl implements RecipeRepository {
  final RecipeRemoteDataSource _remote;
  final RecipeLocalDataSource _local;
  final NetworkInfo _networkInfo;
  final CacheManager _cache;

  RecipeRepositoryImpl(
    this._remote,
    this._local,
    this._networkInfo,
    this._cache,
  );

  @override
  Future<Either<Failure, List<Recipe>>> getRecipes(
    RecipeFilter filter, {
    CachePolicy policy = CachePolicy.networkFirst,
  }) async {
    switch (policy) {
      case CachePolicy.networkFirst:
        return _networkFirst(filter);
      case CachePolicy.cacheFirst:
        return _cacheFirst(filter);
      case CachePolicy.staleWhileRevalidate:
        return _staleWhileRevalidate(filter);
      default:
        return _networkFirst(filter);
    }
  }

  Future<Either<Failure, List<Recipe>>> _networkFirst(RecipeFilter filter) async {
    if (await _networkInfo.isConnected) {
      try {
        final recipes = await _remote.getRecipes(filter);
        await _local.cacheRecipes(recipes);
        return Right(recipes.map((m) => m.toEntity()).toList());
      } catch (e) {
        return _getCachedRecipes(filter);
      }
    } else {
      return _getCachedRecipes(filter);
    }
  }

  Future<Either<Failure, List<Recipe>>> _getCachedRecipes(RecipeFilter filter) async {
    try {
      final cached = await _local.getCachedRecipes(filter);
      if (cached.isNotEmpty) {
        return Right(cached.map((m) => m.toEntity()).toList());
      }
      return const Left(CacheFailure('No cached recipes available'));
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }
}
```

---

## 9. Testing Architecture

### 9.1 Test Structure

```
test/
├── core/
│   ├── api/
│   │   └── api_client_test.dart
│   ├── cache/
│   │   └── cache_manager_test.dart
│   └── router/
│       └── deep_link_handler_test.dart
│
├── features/
│   ├── recipes/
│   │   ├── data/
│   │   │   ├── datasources/
│   │   │   │   └── recipe_remote_datasource_test.dart
│   │   │   └── repositories/
│   │   │       └── recipe_repository_test.dart
│   │   ├── domain/
│   │   │   └── usecases/
│   │   │       └── get_recipes_test.dart
│   │   └── presentation/
│   │       ├── bloc/
│   │       │   └── recipe_list_bloc_test.dart
│   │       └── pages/
│   │           └── recipe_list_page_test.dart
│   └── ...
│
├── integration/
│   ├── recipe_flow_test.dart
│   ├── cooking_flow_test.dart
│   └── auth_flow_test.dart
│
├── fixtures/
│   ├── recipe_fixtures.dart
│   ├── device_fixtures.dart
│   └── json/
│       ├── recipes.json
│       └── devices.json
│
└── helpers/
    ├── pump_app.dart
    ├── mock_providers.dart
    └── test_di.dart
```

### 9.2 Mock Strategies

```dart
// test/helpers/mock_providers.dart
class MockRecipeRepository extends Mock implements RecipeRepository {}
class MockDeviceService extends Mock implements DeviceConnectionService {}
class MockApiClient extends Mock implements ApiClient {}

// test/helpers/test_di.dart
Future<void> setupTestDependencies() async {
  getIt.reset();

  // Register mocks
  getIt.registerLazySingleton<RecipeRepository>(() => MockRecipeRepository());
  getIt.registerLazySingleton<DeviceConnectionService>(() => MockDeviceService());
  getIt.registerLazySingleton<ApiClient>(() => MockApiClient());

  // Register real implementations for unit tests
  getIt.registerFactory<RecipeListBloc>(
    () => RecipeListBloc(getIt(), getIt()),
  );
}

// test/helpers/pump_app.dart
extension PumpApp on WidgetTester {
  Future<void> pumpApp(Widget widget) async {
    await pumpWidget(
      MultiBlocProvider(
        providers: testBlocProviders,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: widget,
        ),
      ),
    );
  }
}

// test/helpers/test_bloc_providers.dart
List<BlocProvider> get testBlocProviders => [
  BlocProvider<AuthBloc>(create: (_) => MockAuthBloc()),
  BlocProvider<RecipeListBloc>(create: (_) => MockRecipeListBloc()),
  BlocProvider<DeviceControlBloc>(create: (_) => MockDeviceControlBloc()),
  // Add other bloc providers as needed
];
```

### 9.3 BLoC Testing

```dart
// test/features/recipes/presentation/bloc/recipe_list_bloc_test.dart
void main() {
  late RecipeListBloc bloc;
  late MockGetRecipesUseCase mockGetRecipes;

  setUp(() {
    mockGetRecipes = MockGetRecipesUseCase();
    bloc = RecipeListBloc(mockGetRecipes);
  });

  tearDown(() {
    bloc.close();
  });

  group('RecipeListBloc', () {
    blocTest<RecipeListBloc, RecipeListState>(
      'emits [loading, loaded] when LoadRecipes succeeds',
      build: () {
        when(() => mockGetRecipes(any()))
          .thenAnswer((_) async => Right(testRecipes));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadRecipes()),
      expect: () => [
        const RecipeListState.loading(),
        RecipeListState.loaded(recipes: testRecipes),
      ],
    );

    blocTest<RecipeListBloc, RecipeListState>(
      'emits [loading, error] when LoadRecipes fails',
      build: () {
        when(() => mockGetRecipes(any()))
          .thenAnswer((_) async => const Left(ServerFailure('Error')));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadRecipes()),
      expect: () => [
        const RecipeListState.loading(),
        const RecipeListState.error('Error'),
      ],
    );
  });
}
```

---

## 10. Performance Optimizations

### 10.1 Image Optimization

```dart
// lib/shared/presentation/widgets/optimized_image.dart
class OptimizedImage extends StatelessWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;

  const OptimizedImage({
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    return CachedNetworkImage(
      imageUrl: _optimizedUrl,
      width: width,
      height: height,
      fit: fit,
      memCacheWidth: _cacheWidth,
      memCacheHeight: _cacheHeight,
      placeholder: (_, __) => ShimmerPlaceholder(
        width: width,
        height: height,
      ),
      errorWidget: (_, __, ___) => const Icon(Icons.broken_image),
    );
  }

  String get _optimizedUrl {
    // Add CDN transformation for optimal size
    final pixelRatio = WidgetsBinding.instance.window.devicePixelRatio;
    final optWidth = ((width ?? 300) * pixelRatio).round();
    return '$imageUrl?w=$optWidth&q=80&fm=webp';
  }

  int? get _cacheWidth => width?.round();
  int? get _cacheHeight => height?.round();
}
```

### 10.2 List Optimization

```dart
// lib/features/demigram/presentation/widgets/post_list.dart
class PostList extends StatelessWidget {
  final List<Post> posts;
  final VoidCallback onLoadMore;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: posts.length,
      cacheExtent: 500,
      addAutomaticKeepAlives: false,
      addRepaintBoundaries: true,
      itemBuilder: (context, index) {
        if (index == posts.length - 5) {
          onLoadMore();
        }
        return RepaintBoundary(
          child: PostCard(
            key: ValueKey(posts[index].id),
            post: posts[index],
          ),
        );
      },
    );
  }
}
```

### 10.3 Memory Management

```dart
// lib/core/utils/memory_manager.dart
class MemoryManager {
  static void onLowMemory() {
    // Clear image cache
    PaintingBinding.instance.imageCache.clear();
    PaintingBinding.instance.imageCache.clearLiveImages();

    // Clear non-essential caches
    getIt<CacheManager>().clearNonEssential();
  }

  static void registerMemoryPressureCallback() {
    WidgetsBinding.instance.addObserver(_MemoryObserver());
  }
}

class _MemoryObserver extends WidgetsBindingObserver {
  @override
  void didHaveMemoryPressure() {
    MemoryManager.onLowMemory();
  }
}
```

---

## 11. Security Considerations

### 11.1 Secure Storage

```dart
// lib/core/services/secure_storage.dart
class SecureStorageService {
  final FlutterSecureStorage _storage;

  SecureStorageService() : _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
      keyCipherAlgorithm: KeyCipherAlgorithm.RSA_ECB_PKCS1Padding,
      storageCipherAlgorithm: StorageCipherAlgorithm.AES_GCM_NoPadding,
    ),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );

  Future<void> saveTokens(AuthTokens tokens) async {
    await _storage.write(key: 'access_token', value: tokens.accessToken);
    await _storage.write(key: 'refresh_token', value: tokens.refreshToken);
    await _storage.write(
      key: 'token_expiry',
      value: tokens.expiresAt.toIso8601String(),
    );
  }

  Future<void> clearAll() async {
    await _storage.deleteAll();
  }
}
```

### 11.2 Certificate Pinning

```dart
// lib/core/api/certificate_pinner.dart
class CertificatePinner {
  static const _pinnedCerts = [
    'sha256/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=', // Production
    'sha256/BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB=', // Backup
  ];

  static HttpClient createHttpClient() {
    final client = HttpClient();
    client.badCertificateCallback = (cert, host, port) {
      if (host != 'api.smartchef.com') return false;

      final certHash = sha256.convert(cert.der).toString();
      return _pinnedCerts.contains('sha256/$certHash');
    };
    return client;
  }
}
```

---

## 12. CI/CD Pipeline

### 12.1 GitHub Actions Workflow

```yaml
# .github/workflows/ci.yml
name: CI/CD Pipeline

on:
  push:
    branches: [main, develop]
  pull_request:
    branches: [main]

jobs:
  analyze:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.19.0'
          cache: true
      - run: flutter pub get
      - run: flutter analyze --fatal-infos
      - run: dart format --set-exit-if-changed .

  test:
    runs-on: ubuntu-latest
    needs: analyze
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.19.0'
          cache: true
      - run: flutter pub get
      - run: flutter test --coverage
      - uses: codecov/codecov-action@v3
        with:
          file: coverage/lcov.info

  build-android:
    runs-on: ubuntu-latest
    needs: test
    if: github.ref == 'refs/heads/main'
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
      - run: flutter build apk --release
      - uses: actions/upload-artifact@v3
        with:
          name: android-release
          path: build/app/outputs/flutter-apk/app-release.apk

  build-ios:
    runs-on: macos-latest
    needs: test
    if: github.ref == 'refs/heads/main'
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
      - run: flutter build ios --release --no-codesign
```

---

## 13. Environment Configuration

### 13.1 Flavor Setup

```dart
// lib/core/config/environment.dart
enum Environment { dev, staging, prod }

class AppConfig {
  final Environment environment;
  final String apiBaseUrl;
  final String wsBaseUrl;
  final String cdnBaseUrl;
  final bool enableAnalytics;
  final bool enableCrashReporting;

  const AppConfig._({
    required this.environment,
    required this.apiBaseUrl,
    required this.wsBaseUrl,
    required this.cdnBaseUrl,
    required this.enableAnalytics,
    required this.enableCrashReporting,
  });

  static const dev = AppConfig._(
    environment: Environment.dev,
    apiBaseUrl: 'https://api-dev.smartchef.com/v1',
    wsBaseUrl: 'wss://ws-dev.smartchef.com',
    cdnBaseUrl: 'https://cdn-dev.smartchef.com',
    enableAnalytics: false,
    enableCrashReporting: false,
  );

  static const staging = AppConfig._(
    environment: Environment.staging,
    apiBaseUrl: 'https://api-staging.smartchef.com/v1',
    wsBaseUrl: 'wss://ws-staging.smartchef.com',
    cdnBaseUrl: 'https://cdn-staging.smartchef.com',
    enableAnalytics: true,
    enableCrashReporting: true,
  );

  static const prod = AppConfig._(
    environment: Environment.prod,
    apiBaseUrl: 'https://api.smartchef.com/v1',
    wsBaseUrl: 'wss://ws.smartchef.com',
    cdnBaseUrl: 'https://cdn.smartchef.com',
    enableAnalytics: true,
    enableCrashReporting: true,
  );
}
```

---

## 14. Package Dependencies

```yaml
# pubspec.yaml
name: smartchef
description: SmartChef - Smart Kitchen Assistant
version: 1.0.0+1

environment:
  sdk: '>=3.2.0 <4.0.0'

dependencies:
  flutter:
    sdk: flutter
  flutter_localizations:
    sdk: flutter

  # State Management (BLoC only)
  flutter_bloc: ^8.1.3
  bloc: ^8.1.2

  # Dependency Injection
  get_it: ^7.6.4
  injectable: ^2.3.2

  # Routing
  go_router: ^13.0.1

  # Networking
  dio: ^5.4.0
  web_socket_channel: ^2.4.0
  connectivity_plus: ^5.0.2

  # Storage
  hive_flutter: ^1.1.0
  flutter_secure_storage: ^9.0.0
  shared_preferences: ^2.2.2

  # UI
  cached_network_image: ^3.3.1
  shimmer: ^3.0.0
  flutter_svg: ^2.0.9
  lottie: ^3.0.0

  # Media
  image_picker: ^1.0.7
  camera: ^0.10.5+9

  # IoT
  network_info_plus: ^4.1.0
  permission_handler: ^11.1.0

  # Utils
  freezed_annotation: ^2.4.1
  json_annotation: ^4.8.1
  equatable: ^2.0.5
  dartz: ^0.10.1
  intl: ^0.19.0
  uuid: ^4.2.2

  # Firebase (optional)
  firebase_core: ^2.24.2
  firebase_messaging: ^14.7.10
  firebase_analytics: ^10.7.4
  firebase_crashlytics: ^3.4.9

dev_dependencies:
  flutter_test:
    sdk: flutter

  # Code Generation
  build_runner: ^2.4.8
  freezed: ^2.4.6
  json_serializable: ^6.7.1
  injectable_generator: ^2.4.1
  go_router_builder: ^2.4.1
  hive_generator: ^2.0.1

  # Testing
  bloc_test: ^9.2.4
  mocktail: ^1.0.1

  # Linting
  flutter_lints: ^3.0.1

  # Analysis
  very_good_analysis: ^5.1.0

flutter:
  uses-material-design: true
  generate: true

  assets:
    - assets/images/
    - assets/icons/
    - assets/animations/

  fonts:
    - family: Roboto
      fonts:
        - asset: assets/fonts/Roboto-Regular.ttf
        - asset: assets/fonts/Roboto-Medium.ttf
          weight: 500
        - asset: assets/fonts/Roboto-Bold.ttf
          weight: 700
```

---

## Summary

This architecture provides:

1. **Modularity**: Each feature is isolated with clear boundaries
2. **Testability**: Clean separation makes unit and integration testing straightforward
3. **Scalability**: New features can be added without affecting existing code
4. **Maintainability**: Consistent patterns across all modules
5. **Unified State Management**: BLoC/Cubit exclusively for predictable, testable state
6. **Offline Support**: Built-in caching strategies for resilient UX
7. **Security**: Secure storage, certificate pinning, proper token handling
8. **Performance**: Optimized images, list rendering, memory management
9. **Type Safety**: Full Dart 3 null safety with compile-time DI

The architecture uses **BLoC/Cubit exclusively** for state management, providing a consistent and predictable pattern across all features. BLoC is used for complex event-driven features, while Cubit handles simpler state transitions—both part of the same bloc library family.
