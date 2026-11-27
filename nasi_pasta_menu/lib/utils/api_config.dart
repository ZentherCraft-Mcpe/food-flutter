class ApiConfig {
  static const String baseUrl = 'http://127.0.0.1:8000/api';

  // Auth
  static const String register = '$baseUrl/register';
  static const String login = '$baseUrl/login';
  static const String logout = '$baseUrl/logout';
  static const String profile = '$baseUrl/me';
  static const String updateProfile = '$baseUrl/profile';

  // Meals
  static const String meals = '$baseUrl/meals';
  static const String favorites = '$baseUrl/favorites';

  // Products
  static const String products = '$baseUrl/products';

  // Cart
  static const String cart = '$baseUrl/cart';

  // Orders
  static const String orders = '$baseUrl/orders';
  static const String checkout = '$baseUrl/checkout';

  // Admin
  static const String adminDashboard = '$baseUrl/admin/dashboard';
  static const String adminProducts = '$baseUrl/admin/products';
  static const String adminOrders = '$baseUrl/admin/orders';
}