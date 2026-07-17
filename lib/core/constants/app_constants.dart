/// Static, app-wide constant values.
/// Keeping these in one place avoids "magic strings" scattered
/// throughout the codebase and makes renaming/refactoring safe.
class AppConstants {
  AppConstants._();

  // App info
  static const String appName = 'KrishiMitra';
  static const String appTagline = 'Smart Farmers Super App';

  // Firestore collection names
  static const String usersCollection = 'users';
  static const String productsCollection = 'products';
  static const String notificationsCollection = 'notifications';
  static const String activityLogsCollection = 'activity_logs';

  // Firebase Storage paths
  static const String profileImagesPath = 'profile_images';
  static const String productImagesPath = 'product_images';
  static const String cropImagesPath = 'crop_images';

  // Shared Preferences keys
  static const String prefKeyIsLoggedIn = 'is_logged_in';
  static const String prefKeyUserId = 'user_id';
  static const String prefKeyThemeMode = 'theme_mode';
  static const String prefKeyLanguageCode = 'language_code';
  static const String prefKeyCachedWeather = 'cached_weather';
  static const String prefKeyCachedWeatherTime = 'cached_weather_time';
  static const String prefKeyCachedProducts = 'cached_products';
  static const String prefKeyCachedProfile = 'cached_profile';

  // Roles
  static const String roleFarmer = 'farmer';
  static const String roleAdmin = 'admin';

  // Durations
  static const Duration splashDuration = Duration(seconds: 2);
  static const Duration apiTimeout = Duration(seconds: 20);
  static const Duration snackBarDuration = Duration(seconds: 3);
  static const Duration weatherCacheValidity = Duration(hours: 1);

  // Pagination
  static const int productsPageSize = 12;

  // Weather API
  // NOTE: Replace with your own OpenWeatherMap API key before running the app.
  // Get a free key at https://openweathermap.org/api
  static const String openWeatherApiKey = 'YOUR_OPENWEATHERMAP_API_KEY';
  static const String openWeatherBaseUrl =
      'https://api.openweathermap.org/data/2.5';

  // Crop disease detection - placeholder AI endpoint.
  // Replace with a real model endpoint when available; app falls back
  // to a mock JSON response automatically if this call fails.
  static const String cropDetectionApiUrl =
      'https://api.krishimitra.example.com/v1/crop-detection';

  // Product categories
  static const List<String> productCategories = [
    'Vegetables',
    'Fruits',
    'Grains',
    'Seeds',
    'Fertilizers',
    'Pesticides',
    'Tools & Equipment',
    'Dairy',
    'Livestock',
    'Other',
  ];

  // Supported languages
  static const List<Map<String, String>> supportedLanguages = [
    {'code': 'en', 'label': 'English'},
    {'code': 'ta', 'label': 'தமிழ்'},
  ];
}
