/// Application configuration and API endpoints
class AppConfig {
  AppConfig._();

  // API Configuration
  static const String baseUrl = 'https://api.linkcarge.com/v1';
  static const String teslaAuthUrl = 'https://auth.tesla.com/oauth2/v3';
  static const String stripePublishableKey = 'pk_test_YOUR_KEY_HERE';
  
  // Tesla Fleet API
  static const String teslaClientId = 'YOUR_TESLA_CLIENT_ID';
  static const String teslaClientSecret = 'YOUR_TESLA_CLIENT_SECRET';
  static const String teslaRedirectUri = 'linkcarge://oauth/callback';
  static const List<String> teslaScopes = [
    'openid',
    'offline_access',
    'vehicle_device_data',
    'vehicle_cmds',
    'vehicle_charging_cmds',
  ];
  
  // Map Configuration
  static const double defaultMapZoom = 14.0;
  static const double defaultMapTilt = 0.0;
  static const double defaultMapBearing = 0.0;
  static const double markerClusterDistance = 50.0;
  
  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;
  
  // Image Upload
  static const int maxImageSize = 5 * 1024 * 1024; // 5MB
  static const List<String> allowedImageFormats = ['jpg', 'jpeg', 'png', 'webp'];
  static const int maxImagesPerListing = 10;
  
  // Booking
  static const int minBookingHours = 1;
  static const int maxBookingDays = 30;
  static const double platformFeePercentage = 0.15; // 15%
  
  // Cache
  static const Duration cacheExpiry = Duration(hours: 1);
  static const Duration tokenRefreshThreshold = Duration(minutes: 5);
  
  // Timeouts
  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  
  // Feature Flags
  static const bool enableBiometricAuth = true;
  static const bool enablePushNotifications = true;
  static const bool enableChat = true;
  static const bool enableDarkMode = true;
}

