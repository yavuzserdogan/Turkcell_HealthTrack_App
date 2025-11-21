import '../../core/services/http_service.dart';

class JournalRepository {
  Future<List<dynamic>> getUserJournals(String userId) async {
    final response = await HttpService.get("journals/$userId");
    return response is List ? response : (response as List).toList();
  }

  Future<dynamic> addJournal(String userId, String note, String mood) async {
    final data = {
      "userId": userId,
      "note": note,
      "mood": mood,
    };

    return await HttpService.post("journals", data);
  }
}
