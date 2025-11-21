import '../../core/services/http_service.dart';

class LeaderboardRepository {
  Future<List<dynamic>> getLeaderboard() async {
    final response = await HttpService.get("leaderboard");
    return response is List ? response : (response as List).toList();
  }
}
