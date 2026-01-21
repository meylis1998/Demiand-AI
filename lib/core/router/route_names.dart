/// Route name constants
abstract class RouteNames {
  // Initial routes
  static const String splash = '/splash';

  // Auth routes
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String forgotPassword = '/auth/forgot-password';

  // Main routes
  static const String home = '/';
  static const String recipes = '/';
  static const String recipeDetail = 'recipeDetail';
  static const String cookingMode = 'cookingMode';

  // Device routes
  static const String devices = '/devices';
  static const String deviceDetail = 'deviceDetail';
  static const String devicePairing = 'devicePairing';

  // AI Assistant routes
  static const String aiAssistant = '/ai';

  // Social routes
  static const String demigram = '/demigram';
  static const String postDetail = 'postDetail';
  static const String createPost = 'createPost';
  static const String userProfile = 'userProfile';

  // Shop routes
  static const String shop = '/shop';
  static const String productDetail = 'productDetail';
  static const String cart = 'cart';
  static const String checkout = 'checkout';
  static const String orders = 'orders';

  // Profile routes
  static const String profile = '/profile';
  static const String settings = 'settings';
  static const String editProfile = 'editProfile';
}
