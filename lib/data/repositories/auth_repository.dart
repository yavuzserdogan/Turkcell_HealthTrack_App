import '../../core/services/http_service.dart';

class AuthRepository {
  Future<dynamic> login(String email, String password) async {
    final data = {
      "email": email,
      "password": password,
    };

    return await HttpService.post("auth/login", data);
  }

  Future<dynamic> register(Map<String, dynamic> userData) async {
    return await HttpService.post("auth/register", userData);
  }
}
