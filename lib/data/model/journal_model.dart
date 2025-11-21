class JournalModel {
  final String entryId;
  final String userId;
  final String date;
  final String note;
  final String mood;

  JournalModel({
    required this.entryId,
    required this.userId,
    required this.date,
    required this.note,
    required this.mood,
  });

  factory JournalModel.fromJson(Map<String, dynamic> json) {
    return JournalModel(
      entryId: json['entryId'],
      userId: json['userId'],
      date: json['date'],
      note: json['note'],
      mood: json['mood'],
    );
  }
}
