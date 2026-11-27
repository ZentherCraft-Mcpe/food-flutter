import 'package:image_picker/image_picker.dart';

import 'auth_service.dart';

class ProfileService {
  static Future<Map<String, dynamic>> getProfile() async {
    return await AuthService.getProfile();
  }

  static Future<Map<String, dynamic>> updateProfile({
    required String name,
    required String email,
    XFile? profileImage,
  }) async {
    return await AuthService.updateProfile(
      name: name,
      email: email,
      profileImage: profileImage,
    );
  }
}
