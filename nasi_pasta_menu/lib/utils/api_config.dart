class ApiConfig {
  // Alamat backend Laravel
  static const String baseUrl = 'http://127.0.0.1:8000/api';

  // Endpoint autentikasi
  static const String register = '$baseUrl/register';
  static const String login = '$baseUrl/login';
  static const String logout = '$baseUrl/logout';

  // Endpoint profil
  static const String profile = '$baseUrl/me';
  static const String updateProfile = '$baseUrl/profile';

  // Endpoint makanan
  static const String meals = '$baseUrl/meals';

  // Endpoint favorit
  static const String favorites = '$baseUrl/favorites';
}
