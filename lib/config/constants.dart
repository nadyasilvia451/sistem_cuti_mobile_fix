class AppConstants {
  static const String appName = 'Employee Leave Management';

  // Change this to your Laravel API URL
  // Android Emulator: http://10.0.2.2:8000/api
  // iOS Simulator: http://localhost:8000/api
  // Physical Device: http://YOUR_IP:8000/api
  static const String baseUrl = 'http://10.0.2.2:8000/api';

  static const String tokenKey = 'auth_token';
  static const String userKey = 'user_data';

  static const Duration splashDuration = Duration(seconds: 3);
  static const Duration animationDuration = Duration(milliseconds: 300);
}
