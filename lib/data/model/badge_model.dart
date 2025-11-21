class BadgeModel {
  final String badgeId;
  final String userId;
  final String name;
  final String awardedAt;

  BadgeModel({
    required this.badgeId,
    required this.userId,
    required this.name,
    required this.awardedAt,
  });

  factory BadgeModel.fromJson(Map<String, dynamic> json) {
    return BadgeModel(
      badgeId: json['badgeId'],
      userId: json['userId'],
      name: json['name'],
      awardedAt: json['awardedAt'],
    );
  }
}
