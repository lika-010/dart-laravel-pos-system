import '../models/user.dart';
import '../services/api_service.dart';

class AuthService {
  final ApiService api;

  AuthService(this.api);

  Future<User?> login(String email, String password) async {
    try {
      final res = await api.post("login", {
        "email": email,
        "password": password,
      });

      if (res is Map && res["token"] != null && res["user"] != null) {
        api.token = res["token"] as String;
        final userJson = Map<String, dynamic>.from(res["user"] as Map);
        return User.fromJson({
          ...userJson,
          'token': res['token'],
        });
      }
    } catch (e) {
      print('Login error: $e');
    }

    return null;
  }
}