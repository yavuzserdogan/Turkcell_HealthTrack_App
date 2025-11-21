import '../../core/services/http_service.dart';
import '../model/badge_model.dart';

class BadgeRepository {
  Future<List<BadgeModel>> getUserBadges(String userId) async {
    final response = await HttpService.get("badges/$userId");

    return (response as List)
        .map((json) => BadgeModel.fromJson(Map<String, dynamic>.from(json)))
        .toList();
  }
}
