import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class AuthController extends GetxController {
  var isLoading = false.obs;
  var isLoggedIn = false.obs;

  var user = {}.obs;

  final baseUrl = "http://10.0.2.2:5094/api"; // Android emulator için

  Future<void> login(String email, String password) async {
    try {
      isLoading.value = true;

      final response = await http.post(
        Uri.parse("$baseUrl/auth/login"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "email": email,
          "password": password,
        }),
      );

      if (response.statusCode == 200) {
        user.value = jsonDecode(response.body);
        isLoggedIn.value = true;
      } else {
        Get.snackbar("Hata", "Email veya şifre yanlış!");
      }
    } catch (e) {
      Get.snackbar("Hata", e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> register(Map<String, dynamic> data) async {
    try {
      isLoading.value = true;

      final response = await http.post(
        Uri.parse("$baseUrl/auth/register"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(data),
      );

      if (response.statusCode == 200) {
        Get.snackbar("Başarılı", "Kayıt oluşturuldu!");
      } else {
        Get.snackbar("Hata", "Kayıt oluşturulamadı!");
      }
    } finally {
      isLoading.value = false;
    }
  }
}
