import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:demiand_ai/core/api/api_client.dart';
import 'package:demiand_ai/core/cache/cache_manager.dart';
import 'package:demiand_ai/core/config/app_config.dart';
import 'package:demiand_ai/core/config/environment.dart' as env;
import 'package:demiand_ai/core/di/injection.config.dart';
import 'package:demiand_ai/core/di/modules/network_module.dart';
import 'package:demiand_ai/core/events/event_bus.dart';
import 'package:demiand_ai/core/network/connectivity_service.dart';
import 'package:demiand_ai/core/network/network_info.dart';
import 'package:demiand_ai/core/network/websocket_manager.dart';
import 'package:demiand_ai/core/router/app_router.dart';
import 'package:demiand_ai/core/deep_link/deep_link_service.dart';
import 'package:demiand_ai/core/services/analytics_service.dart';
import 'package:demiand_ai/core/services/secure_storage.dart';
import 'package:demiand_ai/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:demiand_ai/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:demiand_ai/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:demiand_ai/features/auth/domain/repositories/auth_repository.dart';
import 'package:demiand_ai/features/auth/domain/usecases/check_auth_status_usecase.dart';
import 'package:demiand_ai/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:demiand_ai/features/auth/domain/usecases/login_usecase.dart';
import 'package:demiand_ai/features/auth/domain/usecases/logout_usecase.dart';
import 'package:demiand_ai/features/auth/domain/usecases/register_usecase.dart';
import 'package:demiand_ai/features/auth/domain/usecases/reset_password_usecase.dart';
import 'package:demiand_ai/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:demiand_ai/features/profile/data/datasources/profile_local_datasource.dart';
import 'package:demiand_ai/features/profile/data/datasources/profile_remote_datasource.dart';
import 'package:demiand_ai/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:demiand_ai/features/profile/domain/repositories/profile_repository.dart';
import 'package:demiand_ai/features/profile/domain/usecases/change_password_usecase.dart';
import 'package:demiand_ai/features/profile/domain/usecases/get_preferences_usecase.dart';
import 'package:demiand_ai/features/profile/domain/usecases/get_profile_usecase.dart';
import 'package:demiand_ai/features/profile/domain/usecases/get_user_stats_usecase.dart';
import 'package:demiand_ai/features/profile/domain/usecases/update_avatar_usecase.dart';
import 'package:demiand_ai/features/profile/domain/usecases/update_preferences_usecase.dart';
import 'package:demiand_ai/features/profile/domain/usecases/update_profile_usecase.dart';
import 'package:demiand_ai/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:demiand_ai/features/recipes/data/datasources/recipe_local_datasource.dart';
import 'package:demiand_ai/features/recipes/data/datasources/recipe_remote_datasource.dart';
import 'package:demiand_ai/features/recipes/data/repositories/recipe_repository_impl.dart';
import 'package:demiand_ai/features/recipes/domain/repositories/recipe_repository.dart';
import 'package:demiand_ai/features/recipes/domain/usecases/cache_recipe_usecase.dart';
import 'package:demiand_ai/features/recipes/domain/usecases/get_recipe_by_id_usecase.dart';
import 'package:demiand_ai/features/recipes/domain/usecases/get_recipes_usecase.dart';
import 'package:demiand_ai/features/recipes/domain/usecases/get_recommendations_usecase.dart';
import 'package:demiand_ai/features/recipes/domain/usecases/get_trending_recipes_usecase.dart';
import 'package:demiand_ai/features/recipes/domain/usecases/rate_recipe_usecase.dart';
import 'package:demiand_ai/features/recipes/domain/usecases/record_recipe_view_usecase.dart';
import 'package:demiand_ai/features/recipes/domain/usecases/search_recipes_usecase.dart';
import 'package:demiand_ai/features/recipes/domain/usecases/toggle_favorite_usecase.dart';
import 'package:demiand_ai/features/recipes/domain/usecases/uncache_recipe_usecase.dart';
import 'package:demiand_ai/features/recipes/presentation/bloc/recipe_list_bloc.dart';
import 'package:demiand_ai/features/recipes/presentation/cubit/recipe_detail_cubit.dart';
import 'package:demiand_ai/features/ai_assistant/data/datasources/ai_local_datasource.dart';
import 'package:demiand_ai/features/ai_assistant/data/datasources/ai_remote_datasource.dart';
import 'package:demiand_ai/features/ai_assistant/data/repositories/ai_repository_impl.dart';
import 'package:demiand_ai/features/ai_assistant/domain/repositories/ai_repository.dart';
import 'package:demiand_ai/features/ai_assistant/domain/usecases/get_conversations_usecase.dart';
import 'package:demiand_ai/features/ai_assistant/domain/usecases/get_messages_usecase.dart';
import 'package:demiand_ai/features/ai_assistant/domain/usecases/get_suggested_prompts_usecase.dart';
import 'package:demiand_ai/features/ai_assistant/domain/usecases/manage_conversation_usecase.dart';
import 'package:demiand_ai/features/ai_assistant/domain/usecases/send_message_usecase.dart';
import 'package:demiand_ai/features/ai_assistant/presentation/cubit/ai_chat_cubit.dart';
import 'package:demiand_ai/features/demigram/data/datasources/demigram_remote_datasource.dart';
import 'package:demiand_ai/features/demigram/data/repositories/demigram_repository_impl.dart';
import 'package:demiand_ai/features/demigram/domain/repositories/demigram_repository.dart';
import 'package:demiand_ai/features/demigram/domain/usecases/feed_usecases.dart';
import 'package:demiand_ai/features/demigram/domain/usecases/post_usecases.dart';
import 'package:demiand_ai/features/demigram/domain/usecases/social_usecases.dart';
import 'package:demiand_ai/features/demigram/presentation/cubit/feed_cubit.dart';
import 'package:demiand_ai/features/shop/data/datasources/shop_remote_datasource.dart';
import 'package:demiand_ai/features/shop/data/repositories/shop_repository_impl.dart';
import 'package:demiand_ai/features/shop/domain/repositories/shop_repository.dart';
import 'package:demiand_ai/features/shop/domain/usecases/cart_usecases.dart';
import 'package:demiand_ai/features/shop/domain/usecases/product_usecases.dart';
import 'package:demiand_ai/features/shop/presentation/cubit/shop_cubit.dart';
import 'package:demiand_ai/features/devices/data/datasources/device_local_datasource.dart';
import 'package:demiand_ai/features/devices/data/datasources/device_remote_datasource.dart';
import 'package:demiand_ai/features/devices/data/repositories/device_repository_impl.dart';
import 'package:demiand_ai/features/devices/domain/repositories/device_repository.dart';
import 'package:demiand_ai/features/devices/domain/usecases/get_devices_usecase.dart';
import 'package:demiand_ai/features/devices/domain/usecases/get_device_by_id_usecase.dart';
import 'package:demiand_ai/features/devices/domain/usecases/register_device_usecase.dart';
import 'package:demiand_ai/features/devices/domain/usecases/remove_device_usecase.dart';
import 'package:demiand_ai/features/devices/domain/usecases/update_device_usecase.dart';
import 'package:demiand_ai/features/devices/domain/usecases/send_command_usecase.dart';
import 'package:demiand_ai/features/devices/domain/usecases/get_presets_usecase.dart';
import 'package:demiand_ai/features/devices/domain/usecases/get_usage_stats_usecase.dart';
import 'package:demiand_ai/features/devices/domain/usecases/scan_devices_usecase.dart';
import 'package:demiand_ai/features/devices/domain/usecases/subscribe_to_device_events_usecase.dart';
import 'package:demiand_ai/features/devices/presentation/bloc/device_list_bloc.dart';
import 'package:demiand_ai/features/devices/presentation/cubit/device_control_cubit.dart';
import 'package:demiand_ai/features/cooking_mode/data/repositories/cooking_mode_repository_impl.dart';
import 'package:demiand_ai/features/cooking_mode/domain/repositories/cooking_mode_repository.dart';
import 'package:demiand_ai/features/cooking_mode/domain/usecases/cooking_session_usecases.dart';
import 'package:demiand_ai/features/cooking_mode/presentation/cubit/cooking_mode_cubit.dart';
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart' show InjectableInit;

/// Global service locator instance
final GetIt getIt = GetIt.instance;

/// Initializes all dependencies
@InjectableInit(
  preferRelativeImports: true,
)
Future<void> configureDependencies(env.Environment environment) async {
  // Register AppConfig first
  getIt.registerSingleton<AppConfig>(
    AppConfig.fromEnvironment(environment),
  );

  // Register Connectivity
  getIt.registerLazySingleton<Connectivity>(Connectivity.new);

  // Register network services
  getIt.registerLazySingleton<NetworkInfo>(
    () => NetworkInfoImpl(getIt<Connectivity>()),
  );
  getIt.registerLazySingleton<ConnectivityService>(
    () => ConnectivityService(getIt<Connectivity>()),
  );

  // Register Dio
  getIt.registerLazySingleton<Dio>(createDio);

  // Register API client
  getIt.registerLazySingleton<ApiClient>(() => ApiClient(getIt<Dio>()));

  // Register WebSocket manager
  getIt.registerLazySingleton<WebSocketManager>(
    () => WebSocketManager(getIt<AppConfig>()),
  );

  // Register cache manager
  getIt.registerLazySingleton<CacheManager>(CacheManager.new);

  // Register secure storage
  getIt.registerLazySingleton<SecureStorage>(SecureStorage.new);

  // Register event bus
  getIt.registerLazySingleton<EventBus>(EventBus.new);

  // Register analytics service
  getIt.registerLazySingleton<AnalyticsService>(
    () => AnalyticsService(getIt<AppConfig>()),
  );

  // ============ Auth Module Dependencies ============

  // Auth Data Sources
  getIt.registerLazySingleton<AuthLocalDataSource>(
    () => AuthLocalDataSourceImpl(getIt<SecureStorage>()),
  );

  getIt.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(getIt<ApiClient>()),
  );

  // Auth Repository
  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: getIt<AuthRemoteDataSource>(),
      localDataSource: getIt<AuthLocalDataSource>(),
      networkInfo: getIt<NetworkInfo>(),
    ),
  );

  // Auth Use Cases
  getIt.registerLazySingleton<LoginUseCase>(
    () => LoginUseCase(getIt<AuthRepository>()),
  );

  getIt.registerLazySingleton<RegisterUseCase>(
    () => RegisterUseCase(getIt<AuthRepository>()),
  );

  getIt.registerLazySingleton<LogoutUseCase>(
    () => LogoutUseCase(getIt<AuthRepository>()),
  );

  getIt.registerLazySingleton<CheckAuthStatusUseCase>(
    () => CheckAuthStatusUseCase(getIt<AuthRepository>()),
  );

  getIt.registerLazySingleton<GetCurrentUserUseCase>(
    () => GetCurrentUserUseCase(getIt<AuthRepository>()),
  );

  getIt.registerLazySingleton<SendPasswordResetEmailUseCase>(
    () => SendPasswordResetEmailUseCase(getIt<AuthRepository>()),
  );

  // Auth BLoC
  getIt.registerLazySingleton<AuthBloc>(
    () => AuthBloc(
      loginUseCase: getIt<LoginUseCase>(),
      registerUseCase: getIt<RegisterUseCase>(),
      logoutUseCase: getIt<LogoutUseCase>(),
      checkAuthStatusUseCase: getIt<CheckAuthStatusUseCase>(),
      getCurrentUserUseCase: getIt<GetCurrentUserUseCase>(),
      sendPasswordResetEmailUseCase: getIt<SendPasswordResetEmailUseCase>(),
    ),
  );

  // ============ Profile Module Dependencies ============

  // Profile Data Sources
  getIt.registerLazySingleton<ProfileLocalDataSource>(
    () => ProfileLocalDataSourceImpl(getIt<SecureStorage>()),
  );

  getIt.registerLazySingleton<ProfileRemoteDataSource>(
    () => ProfileRemoteDataSourceImpl(getIt<ApiClient>()),
  );

  // Profile Repository
  getIt.registerLazySingleton<ProfileRepository>(
    () => ProfileRepositoryImpl(
      remoteDataSource: getIt<ProfileRemoteDataSource>(),
      localDataSource: getIt<ProfileLocalDataSource>(),
      networkInfo: getIt<NetworkInfo>(),
    ),
  );

  // Profile Use Cases
  getIt.registerLazySingleton<GetProfileUseCase>(
    () => GetProfileUseCase(getIt<ProfileRepository>()),
  );

  getIt.registerLazySingleton<UpdateProfileUseCase>(
    () => UpdateProfileUseCase(getIt<ProfileRepository>()),
  );

  getIt.registerLazySingleton<GetPreferencesUseCase>(
    () => GetPreferencesUseCase(getIt<ProfileRepository>()),
  );

  getIt.registerLazySingleton<UpdatePreferencesUseCase>(
    () => UpdatePreferencesUseCase(getIt<ProfileRepository>()),
  );

  getIt.registerLazySingleton<GetUserStatsUseCase>(
    () => GetUserStatsUseCase(getIt<ProfileRepository>()),
  );

  getIt.registerLazySingleton<UpdateAvatarUseCase>(
    () => UpdateAvatarUseCase(getIt<ProfileRepository>()),
  );

  getIt.registerLazySingleton<DeleteAvatarUseCase>(
    () => DeleteAvatarUseCase(getIt<ProfileRepository>()),
  );

  getIt.registerLazySingleton<ChangePasswordUseCase>(
    () => ChangePasswordUseCase(getIt<ProfileRepository>()),
  );

  // Profile Cubit
  getIt.registerFactory<ProfileCubit>(
    () => ProfileCubit(
      getProfileUseCase: getIt<GetProfileUseCase>(),
      updateProfileUseCase: getIt<UpdateProfileUseCase>(),
      getPreferencesUseCase: getIt<GetPreferencesUseCase>(),
      updatePreferencesUseCase: getIt<UpdatePreferencesUseCase>(),
      getUserStatsUseCase: getIt<GetUserStatsUseCase>(),
      updateAvatarUseCase: getIt<UpdateAvatarUseCase>(),
      deleteAvatarUseCase: getIt<DeleteAvatarUseCase>(),
    ),
  );

  // ============ Recipes Module Dependencies ============

  // Recipe Data Sources
  getIt.registerLazySingleton<RecipeLocalDataSource>(
    RecipeLocalDataSourceImpl.new,
  );

  getIt.registerLazySingleton<RecipeRemoteDataSource>(
    () => RecipeRemoteDataSourceImpl(getIt<ApiClient>()),
  );

  // Recipe Repository
  getIt.registerLazySingleton<RecipeRepository>(
    () => RecipeRepositoryImpl(
      remoteDataSource: getIt<RecipeRemoteDataSource>(),
      localDataSource: getIt<RecipeLocalDataSource>(),
      networkInfo: getIt<NetworkInfo>(),
    ),
  );

  // Recipe Use Cases
  getIt.registerLazySingleton<GetRecipesUseCase>(
    () => GetRecipesUseCase(getIt<RecipeRepository>()),
  );

  getIt.registerLazySingleton<GetRecipeByIdUseCase>(
    () => GetRecipeByIdUseCase(getIt<RecipeRepository>()),
  );

  getIt.registerLazySingleton<SearchRecipesUseCase>(
    () => SearchRecipesUseCase(getIt<RecipeRepository>()),
  );

  getIt.registerLazySingleton<ToggleFavoriteUseCase>(
    () => ToggleFavoriteUseCase(getIt<RecipeRepository>()),
  );

  getIt.registerLazySingleton<CacheRecipeUseCase>(
    () => CacheRecipeUseCase(getIt<RecipeRepository>()),
  );

  getIt.registerLazySingleton<UncacheRecipeUseCase>(
    () => UncacheRecipeUseCase(getIt<RecipeRepository>()),
  );

  getIt.registerLazySingleton<GetRecommendationsUseCase>(
    () => GetRecommendationsUseCase(getIt<RecipeRepository>()),
  );

  getIt.registerLazySingleton<GetTrendingRecipesUseCase>(
    () => GetTrendingRecipesUseCase(getIt<RecipeRepository>()),
  );

  getIt.registerLazySingleton<RateRecipeUseCase>(
    () => RateRecipeUseCase(getIt<RecipeRepository>()),
  );

  getIt.registerLazySingleton<RecordRecipeViewUseCase>(
    () => RecordRecipeViewUseCase(getIt<RecipeRepository>()),
  );

  // Recipe List BLoC (factory - new instance per screen)
  getIt.registerFactory<RecipeListBloc>(
    () => RecipeListBloc(
      getRecipesUseCase: getIt<GetRecipesUseCase>(),
      searchRecipesUseCase: getIt<SearchRecipesUseCase>(),
      toggleFavoriteUseCase: getIt<ToggleFavoriteUseCase>(),
      getRecommendationsUseCase: getIt<GetRecommendationsUseCase>(),
      getTrendingRecipesUseCase: getIt<GetTrendingRecipesUseCase>(),
    ),
  );

  // Recipe Detail Cubit (factory - new instance per recipe)
  getIt.registerFactory<RecipeDetailCubit>(
    () => RecipeDetailCubit(
      getRecipeByIdUseCase: getIt<GetRecipeByIdUseCase>(),
      toggleFavoriteUseCase: getIt<ToggleFavoriteUseCase>(),
      cacheRecipeUseCase: getIt<CacheRecipeUseCase>(),
      uncacheRecipeUseCase: getIt<UncacheRecipeUseCase>(),
      rateRecipeUseCase: getIt<RateRecipeUseCase>(),
      recordRecipeViewUseCase: getIt<RecordRecipeViewUseCase>(),
    ),
  );

  // ============ AI Assistant Module Dependencies ============

  // AI Data Sources
  getIt.registerLazySingleton<AiLocalDataSource>(
    AiLocalDataSourceImpl.new,
  );

  getIt.registerLazySingleton<AiRemoteDataSource>(
    () => AiRemoteDataSourceImpl(dio: getIt<Dio>()),
  );

  // AI Repository
  getIt.registerLazySingleton<AiRepository>(
    () => AiRepositoryImpl(
      localDataSource: getIt<AiLocalDataSource>(),
      remoteDataSource: getIt<AiRemoteDataSource>(),
    ),
  );

  // AI Use Cases
  getIt.registerLazySingleton<SendMessageUseCase>(
    () => SendMessageUseCase(getIt<AiRepository>()),
  );

  getIt.registerLazySingleton<GetConversationsUseCase>(
    () => GetConversationsUseCase(getIt<AiRepository>()),
  );

  getIt.registerLazySingleton<GetConversationUseCase>(
    () => GetConversationUseCase(getIt<AiRepository>()),
  );

  getIt.registerLazySingleton<CreateConversationUseCase>(
    () => CreateConversationUseCase(getIt<AiRepository>()),
  );

  getIt.registerLazySingleton<UpdateConversationUseCase>(
    () => UpdateConversationUseCase(getIt<AiRepository>()),
  );

  getIt.registerLazySingleton<DeleteConversationUseCase>(
    () => DeleteConversationUseCase(getIt<AiRepository>()),
  );

  getIt.registerLazySingleton<GetMessagesUseCase>(
    () => GetMessagesUseCase(getIt<AiRepository>()),
  );

  getIt.registerLazySingleton<GetSuggestedPromptsUseCase>(
    () => GetSuggestedPromptsUseCase(getIt<AiRepository>()),
  );

  getIt.registerLazySingleton<ClearHistoryUseCase>(
    () => ClearHistoryUseCase(getIt<AiRepository>()),
  );

  // AI Chat Cubit (factory - new instance per screen)
  getIt.registerFactory<AiChatCubit>(
    () => AiChatCubit(
      sendMessageUseCase: getIt<SendMessageUseCase>(),
      getConversationsUseCase: getIt<GetConversationsUseCase>(),
      getConversationUseCase: getIt<GetConversationUseCase>(),
      createConversationUseCase: getIt<CreateConversationUseCase>(),
      updateConversationUseCase: getIt<UpdateConversationUseCase>(),
      deleteConversationUseCase: getIt<DeleteConversationUseCase>(),
      getMessagesUseCase: getIt<GetMessagesUseCase>(),
      getSuggestedPromptsUseCase: getIt<GetSuggestedPromptsUseCase>(),
      clearHistoryUseCase: getIt<ClearHistoryUseCase>(),
    ),
  );

  // ============ Demigram Module Dependencies ============

  // Demigram Data Source
  getIt.registerLazySingleton<DemigramRemoteDataSource>(
    () => DemigramRemoteDataSourceImpl(getIt<ApiClient>()),
  );

  // Demigram Repository
  getIt.registerLazySingleton<DemigramRepository>(
    () => DemigramRepositoryImpl(
      remoteDataSource: getIt<DemigramRemoteDataSource>(),
    ),
  );

  // Demigram Use Cases
  getIt.registerLazySingleton<GetFeedUseCase>(
    () => GetFeedUseCase(getIt<DemigramRepository>()),
  );

  getIt.registerLazySingleton<GetUserPostsUseCase>(
    () => GetUserPostsUseCase(getIt<DemigramRepository>()),
  );

  getIt.registerLazySingleton<GetSavedPostsUseCase>(
    () => GetSavedPostsUseCase(getIt<DemigramRepository>()),
  );

  getIt.registerLazySingleton<GetPostByIdUseCase>(
    () => GetPostByIdUseCase(getIt<DemigramRepository>()),
  );

  getIt.registerLazySingleton<CreatePostUseCase>(
    () => CreatePostUseCase(getIt<DemigramRepository>()),
  );

  getIt.registerLazySingleton<DeletePostUseCase>(
    () => DeletePostUseCase(getIt<DemigramRepository>()),
  );

  getIt.registerLazySingleton<TogglePostLikeUseCase>(
    () => TogglePostLikeUseCase(getIt<DemigramRepository>()),
  );

  getIt.registerLazySingleton<TogglePostSaveUseCase>(
    () => TogglePostSaveUseCase(getIt<DemigramRepository>()),
  );

  getIt.registerLazySingleton<GetTrendingTagsUseCase>(
    () => GetTrendingTagsUseCase(getIt<DemigramRepository>()),
  );

  // Feed Cubit (factory - new instance per screen)
  getIt.registerFactory<FeedCubit>(
    () => FeedCubit(
      getFeedUseCase: getIt<GetFeedUseCase>(),
      togglePostLikeUseCase: getIt<TogglePostLikeUseCase>(),
      togglePostSaveUseCase: getIt<TogglePostSaveUseCase>(),
      getTrendingTagsUseCase: getIt<GetTrendingTagsUseCase>(),
    ),
  );

  // ============ Shop Module Dependencies ============

  // Shop Data Source
  getIt.registerLazySingleton<ShopRemoteDataSource>(
    () => ShopRemoteDataSourceImpl(getIt<ApiClient>()),
  );

  // Shop Repository
  getIt.registerLazySingleton<ShopRepository>(
    () => ShopRepositoryImpl(
      remoteDataSource: getIt<ShopRemoteDataSource>(),
    ),
  );

  // Shop Use Cases - Products
  getIt.registerLazySingleton<GetProductsUseCase>(
    () => GetProductsUseCase(getIt<ShopRepository>()),
  );

  getIt.registerLazySingleton<GetProductByIdUseCase>(
    () => GetProductByIdUseCase(getIt<ShopRepository>()),
  );

  getIt.registerLazySingleton<GetFeaturedProductsUseCase>(
    () => GetFeaturedProductsUseCase(getIt<ShopRepository>()),
  );

  getIt.registerLazySingleton<GetDealsOfTheDayUseCase>(
    () => GetDealsOfTheDayUseCase(getIt<ShopRepository>()),
  );

  // Shop Use Cases - Cart
  getIt.registerLazySingleton<GetCartUseCase>(
    () => GetCartUseCase(getIt<ShopRepository>()),
  );

  getIt.registerLazySingleton<AddToCartUseCase>(
    () => AddToCartUseCase(getIt<ShopRepository>()),
  );

  getIt.registerLazySingleton<UpdateCartItemUseCase>(
    () => UpdateCartItemUseCase(getIt<ShopRepository>()),
  );

  getIt.registerLazySingleton<RemoveFromCartUseCase>(
    () => RemoveFromCartUseCase(getIt<ShopRepository>()),
  );

  // Shop Cubit (factory - new instance per screen)
  getIt.registerFactory<ShopCubit>(
    () => ShopCubit(
      getProductsUseCase: getIt<GetProductsUseCase>(),
      getFeaturedProductsUseCase: getIt<GetFeaturedProductsUseCase>(),
      getDealsOfTheDayUseCase: getIt<GetDealsOfTheDayUseCase>(),
      getCartUseCase: getIt<GetCartUseCase>(),
      addToCartUseCase: getIt<AddToCartUseCase>(),
      updateCartItemUseCase: getIt<UpdateCartItemUseCase>(),
      removeFromCartUseCase: getIt<RemoveFromCartUseCase>(),
    ),
  );

  // ============ Devices Module Dependencies ============

  // Device Data Sources
  getIt.registerLazySingleton<DeviceLocalDataSource>(
    DeviceLocalDataSourceImpl.new,
  );

  getIt.registerLazySingleton<DeviceRemoteDataSource>(
    () => DeviceRemoteDataSourceImpl(getIt<ApiClient>()),
  );

  // Device Repository
  getIt.registerLazySingleton<DeviceRepository>(
    () => DeviceRepositoryImpl(
      remoteDataSource: getIt<DeviceRemoteDataSource>(),
      localDataSource: getIt<DeviceLocalDataSource>(),
      networkInfo: getIt<NetworkInfo>(),
      webSocketManager: getIt<WebSocketManager>(),
    ),
  );

  // Device Use Cases
  getIt.registerLazySingleton<GetDevicesUseCase>(
    () => GetDevicesUseCase(getIt<DeviceRepository>()),
  );

  getIt.registerLazySingleton<GetDeviceByIdUseCase>(
    () => GetDeviceByIdUseCase(getIt<DeviceRepository>()),
  );

  getIt.registerLazySingleton<RegisterDeviceUseCase>(
    () => RegisterDeviceUseCase(getIt<DeviceRepository>()),
  );

  getIt.registerLazySingleton<RemoveDeviceUseCase>(
    () => RemoveDeviceUseCase(getIt<DeviceRepository>()),
  );

  getIt.registerLazySingleton<UpdateDeviceUseCase>(
    () => UpdateDeviceUseCase(getIt<DeviceRepository>()),
  );

  getIt.registerLazySingleton<SendCommandUseCase>(
    () => SendCommandUseCase(getIt<DeviceRepository>()),
  );

  getIt.registerLazySingleton<GetPresetsUseCase>(
    () => GetPresetsUseCase(getIt<DeviceRepository>()),
  );

  getIt.registerLazySingleton<GetUsageStatsUseCase>(
    () => GetUsageStatsUseCase(getIt<DeviceRepository>()),
  );

  getIt.registerLazySingleton<ScanDevicesUseCase>(
    () => ScanDevicesUseCase(getIt<DeviceRepository>()),
  );

  getIt.registerLazySingleton<SubscribeToDeviceEventsUseCase>(
    () => SubscribeToDeviceEventsUseCase(getIt<DeviceRepository>()),
  );

  // Device List BLoC (factory - new instance per screen)
  getIt.registerFactory<DeviceListBloc>(
    () => DeviceListBloc(
      getDevicesUseCase: getIt<GetDevicesUseCase>(),
      scanDevicesUseCase: getIt<ScanDevicesUseCase>(),
      registerDeviceUseCase: getIt<RegisterDeviceUseCase>(),
      removeDeviceUseCase: getIt<RemoveDeviceUseCase>(),
      subscribeToEventsUseCase: getIt<SubscribeToDeviceEventsUseCase>(),
    ),
  );

  // Device Control Cubit (factory - new instance per device)
  getIt.registerFactory<DeviceControlCubit>(
    () => DeviceControlCubit(
      getDeviceByIdUseCase: getIt<GetDeviceByIdUseCase>(),
      sendCommandUseCase: getIt<SendCommandUseCase>(),
      getPresetsUseCase: getIt<GetPresetsUseCase>(),
      getUsageStatsUseCase: getIt<GetUsageStatsUseCase>(),
      updateDeviceUseCase: getIt<UpdateDeviceUseCase>(),
      subscribeToEventsUseCase: getIt<SubscribeToDeviceEventsUseCase>(),
    ),
  );

  // ============ Cooking Mode Module Dependencies ============

  // Cooking Mode Repository
  getIt.registerLazySingleton<CookingModeRepository>(
    () => CookingModeRepositoryImpl(
      deviceRepository: getIt<DeviceRepository>(),
    ),
  );

  // Cooking Mode Use Cases
  getIt.registerLazySingleton<StartCookingSessionUseCase>(
    () => StartCookingSessionUseCase(getIt<CookingModeRepository>()),
  );

  getIt.registerLazySingleton<GetCookingSessionUseCase>(
    () => GetCookingSessionUseCase(getIt<CookingModeRepository>()),
  );

  getIt.registerLazySingleton<NavigateStepUseCase>(
    () => NavigateStepUseCase(getIt<CookingModeRepository>()),
  );

  getIt.registerLazySingleton<ControlSessionUseCase>(
    () => ControlSessionUseCase(getIt<CookingModeRepository>()),
  );

  getIt.registerLazySingleton<ManageDeviceConnectionUseCase>(
    () => ManageDeviceConnectionUseCase(getIt<CookingModeRepository>()),
  );

  getIt.registerLazySingleton<SendDeviceCommandUseCase>(
    () => SendDeviceCommandUseCase(getIt<CookingModeRepository>()),
  );

  getIt.registerLazySingleton<ManageTimerUseCase>(
    () => ManageTimerUseCase(getIt<CookingModeRepository>()),
  );

  getIt.registerLazySingleton<SubscribeToCookingUpdatesUseCase>(
    () => SubscribeToCookingUpdatesUseCase(getIt<CookingModeRepository>()),
  );

  getIt.registerLazySingleton<GetCookingHistoryUseCase>(
    () => GetCookingHistoryUseCase(getIt<CookingModeRepository>()),
  );

  // Cooking Mode Cubit (factory - new instance per session)
  getIt.registerFactory<CookingModeCubit>(
    () => CookingModeCubit(
      startSession: getIt<StartCookingSessionUseCase>(),
      getSession: getIt<GetCookingSessionUseCase>(),
      navigateStep: getIt<NavigateStepUseCase>(),
      controlSession: getIt<ControlSessionUseCase>(),
      manageDevice: getIt<ManageDeviceConnectionUseCase>(),
      sendCommand: getIt<SendDeviceCommandUseCase>(),
      manageTimer: getIt<ManageTimerUseCase>(),
      subscribe: getIt<SubscribeToCookingUpdatesUseCase>(),
    ),
  );

  // ============ Router ============

  getIt.registerLazySingleton<AppRouter>(
    () => AppRouter(authBloc: getIt<AuthBloc>()),
  );

  // ============ Deep Linking ============

  getIt.registerLazySingleton<DeepLinkService>(
    () => DeepLinkService(router: getIt<AppRouter>().router),
  );

  // Initialize generated dependencies (if any)
  await getIt.init(environment: environment.name);
}

/// Environment constants for dependency injection
abstract class Env {
  /// Development environment
  static const dev = 'dev';

  /// Staging environment
  static const staging = 'staging';

  /// Production environment
  static const prod = 'prod';

  /// Test environment
  static const test = 'test';
}
