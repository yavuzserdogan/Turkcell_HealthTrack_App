import '../../core/services/http_service.dart';
import '../model/daily_log_model.dart';

class DailyLogsRepository {
  Future<List<dynamic>> getLogs(String userId) async {
    final response = await HttpService.get("dailylogs/$userId");
    return response is List ? response : (response as List).toList();
  }

  Future<DailyLogModel?> getLogByDate(String userId, String date) async {
    try {
      final response = await HttpService.get("dailylogs/$userId/$date");
      if (response is Map) {
        return DailyLogModel.fromJson(Map<String, dynamic>.from(response));
      } else if (response is List && response.isNotEmpty) {
        return DailyLogModel.fromJson(Map<String, dynamic>.from(response.first));
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}
