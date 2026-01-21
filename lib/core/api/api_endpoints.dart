/// API endpoint paths
abstract class ApiEndpoints {
  // Auth endpoints
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String logout = '/auth/logout';
  static const String refreshToken = '/auth/refresh';
  static const String forgotPassword = '/auth/forgot-password';
  static const String resetPassword = '/auth/reset-password';
  static const String verifyEmail = '/auth/verify-email';
  static const String resendVerification = '/auth/resend-verification';
  static const String me = '/auth/me';
  static const String changePassword = '/auth/change-password';
  static const String updateProfile = '/auth/profile';
  static const String deleteAccount = '/auth/account';

  // User endpoints
  static const String user = '/user';
  static const String userProfile = '/user/profile';
  static const String userSettings = '/user/settings';
  static const String userPreferences = '/user/preferences';

  // Recipe endpoints
  static const String recipes = '/recipes';
  static String recipeDetail(String id) => '/recipes/$id';
  static String recipeComments(String id) => '/recipes/$id/comments';
  static String recipeLike(String id) => '/recipes/$id/like';
  static String recipeSave(String id) => '/recipes/$id/save';
  static const String recipeCategories = '/recipes/categories';
  static const String recipeSearch = '/recipes/search';
  static const String recipeSuggestions = '/recipes/suggestions';
  static const String searchRecipes = '/recipes/search';
  static const String recipesByCategory = '/recipes/by-category';
  static const String favoriteRecipes = '/recipes/favorites';
  static const String recentlyViewedRecipes = '/recipes/recently-viewed';
  static const String recommendedRecipes = '/recipes/recommended';
  static const String trendingRecipes = '/recipes/trending';

  // Device endpoints
  static const String devices = '/devices';
  static String deviceDetail(String id) => '/devices/$id';
  static String deviceControl(String id) => '/devices/$id/control';
  static String deviceStatus(String id) => '/devices/$id/status';
  static const String devicePair = '/devices/pair';

  // AI Assistant endpoints
  static const String aiChat = '/ai/chat';
  static const String aiSuggest = '/ai/suggest';
  static const String aiAnalyze = '/ai/analyze';

  // Social (Demigram) endpoints
  static const String feed = '/feed';
  static const String posts = '/posts';
  static String postDetail(String id) => '/posts/$id';
  static String postComments(String id) => '/posts/$id/comments';
  static String postLike(String id) => '/posts/$id/like';
  static const String stories = '/stories';
  static String userPosts(String userId) => '/users/$userId/posts';
  static String followUser(String userId) => '/users/$userId/follow';

  // Shop endpoints
  static const String products = '/products';
  static String productDetail(String id) => '/products/$id';
  static const String productCategories = '/products/categories';
  static const String cart = '/cart';
  static const String orders = '/orders';
  static String orderDetail(String id) => '/orders/$id';
  static const String wishlist = '/wishlist';

  // Notification endpoints
  static const String notifications = '/notifications';
  static const String notificationSettings = '/notifications/settings';
  static String notificationMarkRead(String id) => '/notifications/$id/read';
}
