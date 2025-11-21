import 'package:get/get.dart';
import '../../data/model/journal_model.dart';
import '../../data/repositories/journal_repository.dart';

class JournalController extends GetxController {
  final JournalRepository repository;

  JournalController(this.repository);

  var journals = <JournalModel>[].obs;
  var loading = false.obs;
  var error = ''.obs;

  /// Belirli kullanıcının tüm günlük notlarını getirir
  Future<void> fetchJournals(String userId) async {
    loading.value = true;
    error.value = '';

    try {
      final response = await repository.getUserJournals(userId);
      journals.assignAll(response.map<JournalModel>((e) => 
        JournalModel.fromJson(Map<String, dynamic>.from(e))
      ).toList());
    } catch (e) {
      error.value = "Günlük notlar alınamadı: $e";
    }

    loading.value = false;
  }

  /// Yeni bir günlük ekler
  Future<bool> addJournal(String userId, String note, String mood) async {
    try {
      final response = await repository.addJournal(userId, note, mood);
      final newJournal = JournalModel.fromJson(Map<String, dynamic>.from(response));

      journals.add(newJournal);
      return true;
    } catch (e) {
      error.value = "Günlük eklenemedi: $e";
      return false;
    }
  }
}
