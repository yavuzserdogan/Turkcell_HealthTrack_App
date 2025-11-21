import '../../core/services/http_service.dart';

class RecommendationsRepository {
  Future<List<dynamic>> getUserRecommendations(String userId) async {
    final response = await HttpService.get("recommendations/$userId");
    return response is List ? response : (response as List).toList();
  }
}
