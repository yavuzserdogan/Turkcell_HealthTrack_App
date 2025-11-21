import 'package:get/get.dart';
import '../../data/model/daily_log_model.dart';
import '../../data/repositories/daily_logs_repository.dart';

class DailyLogsController extends GetxController {
  final DailyLogsRepository repository;

  DailyLogsController(this.repository);

  var logs = <DailyLogModel>[].obs;     // Günlük log listesi
  var loading = false.obs;              // Yüklenme durumu
  var error = ''.obs;                   // Hata mesajı

  /// Profil ekranı için SON günün kaydı
  DailyLogModel? get latestLog =>
      logs.isNotEmpty ? logs.last : null;

  /// Kullanıcının tüm günlük kayıtlarını getir
  Future<void> fetchLogs(String userId) async {
    loading.value = true;
    error.value = '';

    try {
      final result = await repository.getLogs(userId);
      logs.assignAll(result as Iterable<DailyLogModel>);
    } catch (e) {
      error.value = 'Veri alınamadı: $e';
    }

    loading.value = false;
  }

  /// Belirli bir tarih için log getir
  Future<DailyLogModel?> fetchLogByDate(String userId, String date) async {
    try {
      return await repository.getLogByDate(userId, date);
    } catch (e) {
      return null;
    }
  }
}
