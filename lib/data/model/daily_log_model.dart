class DailyLogModel {
  final String logId;
  final String userId;
  final String date;
  final int steps;
  final int calories;
  final double sleepHours;
  final int waterMl;
  final int screenTimeMin;
  final double healthScore;

  DailyLogModel({
    required this.logId,
    required this.userId,
    required this.date,
    required this.steps,
    required this.calories,
    required this.sleepHours,
    required this.waterMl,
    required this.screenTimeMin,
    required this.healthScore,
  });

  factory DailyLogModel.fromJson(Map<String, dynamic> json) {
    return DailyLogModel(
      logId: json['logId'],
      userId: json['userId'],
      date: json['date'],
      steps: json['steps'],
      calories: json['calories'],
      sleepHours: (json['sleepHours'] as num).toDouble(),
      waterMl: json['waterMl'],
      screenTimeMin: json['screenTimeMin'],
      healthScore: (json['healthScore'] as num).toDouble(),
    );
  }
}
