/// Application-wide constants for FarmSense
class AppConstants {
  // API Configuration
  // Connected to Render backend with SimpleJWT
  static const bool useMockApi = false;
  static const String baseUrl = 'https://farm-sense-pc7z.onrender.com';
  // static const String baseUrl = 'http://localhost:8000';
  static const String apiPrefix = '/api';

  // Auth Endpoints
  static const String loginEndpoint = '/auth/jwt/create/';
  static const String registerEndpoint = '/auth/users/';
  static const String currentUserEndpoint = '/auth/users/me/';
  static const String refreshTokenEndpoint = '/auth/jwt/refresh/';
  static const String resetPasswordEndpoint = '/auth/users/reset_password/';
  static const String resetPasswordConfirmEndpoint = '/auth/users/reset_password_confirm/';

  // Feature Endpoints
  static const String farmsEndpoint = '$apiPrefix/farms/';
  static const String labourersEndpoint = '$apiPrefix/labourers/';
  static const String livestockEndpoint = '$apiPrefix/livestock/';
  static const String feedEndpoint = '$apiPrefix/feeds/'; // Catalog (Corn, Hay, etc.)
  static const String feedRecordEndpoint = '$apiPrefix/feed-records/'; // Records (Feeding history)
  static const String yieldEndpoint = '$apiPrefix/yield-records/'; 
  static const String drugEndpoint = '$apiPrefix/drugs/';
  static const String amuEndpoint = '$apiPrefix/amu-records/';
  static const String healthEndpoint = '$apiPrefix/health-records/';

  static const String insightsEndpoint = '$apiPrefix/insights/'; // Likely legacy or general insights
  static const String amuInsightsChartDataEndpoint = '$apiPrefix/amu-insights/chart-data/'; // Validated from backend urls.py
  static const String amuInsightsGenerateEndpoint = '$apiPrefix/amu-insights/generate/'; // New Endpoint
  static const String parseVoiceEndpoint = '$apiPrefix/amu-insights/parse-voice/';
  static const String feedInsightsChartDataEndpoint = '$apiPrefix/feed-insights/chart-data/';
  static const String yieldInsightsChartDataEndpoint = '$apiPrefix/yield-insights/chart-data/';

  // Headers
  static const String authorizationHeader = 'Authorization';
  static const String contentTypeHeader = 'Content-Type';
  static const String bearerPrefix = 'JWT ';

  // Local Storage Keys
  static const String tokenKey = 'auth_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userKey = 'user_data';
  static const String languageKey = 'app_language';
  static const String themeKey = 'app_theme';
  static const String livestockBoxKey = 'livestock_box';
  static const String feedBoxKey = 'feed_box';

  // Pagination
  static const int pageSize = 20;

  // Timeouts (in seconds)
  static const int connectTimeout = 60;
  static const int receiveTimeout = 60;
  static const int sendTimeout = 60;

  // Validation
  static const int minPasswordLength = 8;
  static const int maxNameLength = 50;

  // AI Thresholds
  static const double antibioticThreshold = 80.0; // % usage threshold
  static const double lowYieldThreshold = 5.0; // liters per day
  static const int lowYieldDays = 5; // consecutive days

  // Supported Languages
  static const List<String> supportedLanguages = ['en', 'hi', 'mr', 'gu'];
  static const Map<String, String> languageNames = {
    'en': 'English',
    'hi': 'हिंदी',
    'mr': 'मराठी',
    'gu': 'ગુજરાતી',
  };

  // UI Constants
  static const double defaultPadding = 16.0;
  static const double defaultBorderRadius = 12.0;
  static const Duration animationDuration = Duration(milliseconds: 300);
}
