import 'package:get/get.dart';
import '../../data/model/daily_log_model.dart';
import '../../data/repositories/daily_logs_repository.dart';
import '../../data/repositories/recommendations_repository.dart';
import '../../data/model/recommendation_model.dart';

class ActivityController extends GetxController {
  final DailyLogsRepository dailyLogsRepository;
  final RecommendationsRepository recommendationsRepository;

  ActivityController(
      this.dailyLogsRepository,
      this.recommendationsRepository,
      );

  var selectedDate = ''.obs;
  var selectedLog = Rxn<DailyLogModel>();
  var recommendations = <RecommendationModel>[].obs;

  var loading = false.obs;
  var error = ''.obs;

  /// Tarih seçildiğinde API çağrısı yapılır
  Future<void> loadActivity(String userId, String date) async {
    loading.value = true;
    selectedDate.value = date;
    error.value = '';

    try {
      // 1) Günlük veri
      final log = await dailyLogsRepository.getLogByDate(userId, date);
      selectedLog.value = log;

      // 2) O güne ait öneriler (kullanıcıya bağlı)
      final recs = await recommendationsRepository.getUserRecommendations(userId);
      if (recs is List) {
        recommendations.assignAll(
          (recs as List).map((e) => 
            RecommendationModel.fromJson(Map<String, dynamic>.from(e))
          ).toList(),
        );
      }
    } catch (e) {
      error.value = "Veriler alınamadı: $e";
    }

    loading.value = false;
  }
}
