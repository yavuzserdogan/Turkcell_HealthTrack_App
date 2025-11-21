import 'package:get/get.dart';
import '../../data/model/badge_model.dart';
import '../../data/repositories/badge_repository.dart';

class BadgeController extends GetxController {
  final BadgeRepository repository;

  BadgeController(this.repository);

  var badges = <BadgeModel>[].obs;
  var loading = false.obs;
  var error = ''.obs;

  Future<void> fetchBadges(String userId) async {
    loading.value = true;
    error.value = '';

    try {
      final result = await repository.getUserBadges(userId);
      badges.assignAll(result);
    } catch (e) {
      error.value = "Rozetler alınamadı: $e";
    }

    loading.value = false;
  }
}
