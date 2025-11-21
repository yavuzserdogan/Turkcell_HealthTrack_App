import 'package:get/get.dart';
import '../../data/model/leaderboard_model.dart';
import '../../data/repositories/leaderboard_repository.dart';

class LeaderboardController extends GetxController {
  final LeaderboardRepository repository;

  LeaderboardController(this.repository);

  var leaderboard = <LeaderboardModel>[].obs;
  var loading = false.obs;
  var error = ''.obs;

  // Sıralamayı yükle
  Future<void> fetchLeaderboard() async {
    loading.value = true;
    error.value = '';

    try {
      final result = await repository.getLeaderboard();

      leaderboard.assignAll(
        result.map((e) => LeaderboardModel.fromJson(Map<String, dynamic>.from(e))).toList(),
      );
    } catch (e) {
      error.value = "Sıralama alınamadı: $e";
    }

    loading.value = false;
  }
}
