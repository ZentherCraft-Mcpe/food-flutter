import '../services/auth_service.dart';

class AuthGuard {
  static bool get isLoggedIn {
    return AuthService.token != null;
  }
}
