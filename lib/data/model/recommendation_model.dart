class RecommendationModel {
  final String recId;
  final String userId;
  final String message;
  final String category;
  final int impactScore;

  RecommendationModel({
    required this.recId,
    required this.userId,
    required this.message,
    required this.category,
    required this.impactScore,
  });

  factory RecommendationModel.fromJson(Map<String, dynamic> json) {
    return RecommendationModel(
      recId: json['recId'],
      userId: json['userId'],
      message: json['message'],
      category: json['category'],
      impactScore: json['impactScore'],
    );
  }
}
