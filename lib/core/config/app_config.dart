class AppConfig {
  static const String appName = 'Campus Nexus';
  static const String appVersion = '1.0.0';
  
  // API Timeouts 
  static const int connectionTimeout = 30000; // 30 seconds
  static const int receiveTimeout = 30000;
  
  // Storage Keys
  static const String userTokenKey = 'auth_token';
  static const String userDataKey = 'user_data';
  static const String themeKey = 'app_theme_mode';
}
