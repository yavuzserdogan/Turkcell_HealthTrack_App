import 'package:get/get.dart';
import '../../data/model/daily_log_model.dart';
import '../../data/model/journal_model.dart';
import '../../data/repositories/daily_logs_repository.dart';
import '../../data/repositories/journal_repository.dart';

class ProgressController extends GetxController {
  final DailyLogsRepository dailyLogsRepository;
  final JournalRepository journalRepository;

  ProgressController(this.dailyLogsRepository, this.journalRepository);

  var logs = <DailyLogModel>[].obs;
  var journals = <JournalModel>[].obs;
  var loading = false.obs;
  var error = ''.obs;

  /// Son 5 günün verilerini ve journal notlarını yükle
  Future<void> loadProgress(String userId) async {
    loading.value = true;
    error.value = '';

    try {
      // Günlük verileri çek
      final logsResult = await dailyLogsRepository.getLogs(userId);
      final allLogs = (logsResult as List)
          .map((json) => DailyLogModel.fromJson(Map<String, dynamic>.from(json)))
          .toList();

      // Tarihe göre sırala ve son 5 günü al
      allLogs.sort((a, b) => b.date.compareTo(a.date));
      logs.assignAll(allLogs.take(5).toList());

      // Journal notlarını çek
      final journalsResult = await journalRepository.getUserJournals(userId);
      final allJournals = (journalsResult as List)
          .map((json) => JournalModel.fromJson(Map<String, dynamic>.from(json)))
          .toList();

      // Son 5 günün tarihlerini al
      final lastFiveDates = logs.map((log) => log.date).toSet();

      // Son 5 güne ait journal notlarını filtrele
      journals.assignAll(allJournals
          .where((journal) => lastFiveDates.contains(journal.date))
          .toList());
    } catch (e) {
      error.value = "İlerleme verileri alınamadı: $e";
    }

    loading.value = false;
  }
}

