import 'package:get/get.dart';
import '../../data/model/daily_log_model.dart';
import '../../data/repositories/daily_logs_repository.dart';

class ProfileController extends GetxController {
  final DailyLogsRepository dailyLogsRepository;

  ProfileController(this.dailyLogsRepository);

  var logs = <DailyLogModel>[].obs;
  var loading = false.obs;
  var error = ''.obs;

  /// Son günün verisi
  DailyLogModel? get latestLog =>
      logs.isNotEmpty ? logs.last : null;

  /// Ortalama uyku
  double get avgSleep =>
      logs.isEmpty ? 0 : logs.map((e) => e.sleepHours).reduce((a, b) => a + b) / logs.length;

  /// Ortalama adım
  double get avgSteps =>
      logs.isEmpty ? 0 : logs.map((e) => e.steps).reduce((a, b) => a + b) / logs.length;

  /// Ortalama ekran süresi
  double get avgScreen =>
      logs.isEmpty ? 0 : logs.map((e) => e.screenTimeMin).reduce((a, b) => a + b) / logs.length;

  /// Ortalama su
  double get avgWater =>
      logs.isEmpty ? 0 : logs.map((e) => e.waterMl).reduce((a, b) => a + b) / logs.length;

  /// Ortalama sağlık puanı
  double get avgHealth =>
      logs.isEmpty ? 0 : logs.map((e) => e.healthScore).reduce((a, b) => a + b) / logs.length;

  /// Kullanıcının tüm günlük verilerini çek
  Future<void> loadUserLogs(String userId) async {
    loading.value = true;
    error.value = '';

    try {
      final result = await dailyLogsRepository.getLogs(userId);
      if (result is List) {
        logs.assignAll(
          (result as List).map((json) => 
            DailyLogModel.fromJson(Map<String, dynamic>.from(json))
          ).toList(),
        );
        // Tarihe göre sırala (en yeni en son)
        logs.sort((a, b) => a.date.compareTo(b.date));
      }
    } catch (e) {
      error.value = "Profil verileri alınamadı: $e";
    }

    loading.value = false;
  }
}
