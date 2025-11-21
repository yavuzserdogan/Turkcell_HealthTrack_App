class LeaderboardModel {
  final String city;
  final int avgHealthScore;
  final int rank;

  LeaderboardModel({
    required this.city,
    required this.avgHealthScore,
    required this.rank,
  });

  factory LeaderboardModel.fromJson(Map<String, dynamic> json) {
    return LeaderboardModel(
      city: json['city'],
      avgHealthScore: json['avg_health_score'],
      rank: json['rank'],
    );
  }
}
