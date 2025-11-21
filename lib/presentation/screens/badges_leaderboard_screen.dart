import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/badge_controller.dart';
import '../controllers/leaderboard_controller.dart';
import '../controllers/auth_controller.dart';
import '../../data/repositories/badge_repository.dart';
import '../../data/repositories/leaderboard_repository.dart';
import '../../data/model/badge_model.dart';
import '../../data/model/leaderboard_model.dart';
import '../../data/model/user_model.dart';

class BadgesLeaderboardScreen extends StatelessWidget {
  const BadgesLeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();
    final userId = authController.user['userId'] ?? '';
    final userCity = authController.user['city'] ?? '';
    
    final badgeController = Get.put(
      BadgeController(BadgeRepository()),
      tag: 'badges',
    );
    
    final leaderboardController = Get.put(
      LeaderboardController(LeaderboardRepository()),
      tag: 'leaderboard',
    );

    // Verileri yükle
    WidgetsBinding.instance.addPostFrameCallback((_) {
      badgeController.fetchBadges(userId);
      leaderboardController.fetchLeaderboard();
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rozetler & Sıralama'),
        backgroundColor: const Color(0xFF4CAF50),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Rozetler bölümü
            const Text(
              'Rozetlerim',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Obx(() {
              if (badgeController.loading.value) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32.0),
                    child: CircularProgressIndicator(),
                  ),
                );
              }

              if (badgeController.error.value.isNotEmpty) {
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text(
                      badgeController.error.value,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
                );
              }

              if (badgeController.badges.isEmpty) {
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.emoji_events_outlined,
                          size: 64,
                          color: Colors.grey,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Henüz rozet kazanmadınız',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: badgeController.badges.map((badge) {
                  return _buildBadgeCard(badge);
                }).toList(),
              );
            }),

            const SizedBox(height: 32),

            // Sıralama bölümü
            const Text(
              'Şehir Sıralaması',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Obx(() {
              if (leaderboardController.loading.value) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32.0),
                    child: CircularProgressIndicator(),
                  ),
                );
              }

              if (leaderboardController.error.value.isNotEmpty) {
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text(
                      leaderboardController.error.value,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
                );
              }

              if (leaderboardController.leaderboard.isEmpty) {
                return const Card(
                  child: Padding(
                    padding: EdgeInsets.all(32.0),
                    child: Text(
                      'Henüz sıralama verisi bulunmuyor',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                );
              }

              return Column(
                children: leaderboardController.leaderboard.asMap().entries.map((entry) {
                  final index = entry.key;
                  final item = entry.value;
                  final isUserCity = item.city.toLowerCase() == userCity.toLowerCase();

                  return _buildLeaderboardItem(item, index + 1, isUserCity);
                }).toList(),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildBadgeCard(BadgeModel badge) {
    // Rozet ismine göre ikon ve renk belirle
    IconData icon;
    Color color;
    String description;

    final badgeName = badge.name.toLowerCase();
    if (badgeName.contains('mükemmel')) {
      icon = Icons.stars;
      color = Colors.amber;
      description = 'Mükemmel Performans';
    } else if (badgeName.contains('disiplinli')) {
      icon = Icons.verified;
      color = Colors.blue;
      description = 'Disiplinli Kullanıcı';
    } else if (badgeName.contains('aktif')) {
      icon = Icons.directions_run;
      color = Colors.green;
      description = 'Aktif Kullanıcı';
    } else if (badgeName.contains('sağlık')) {
      icon = Icons.favorite;
      color = Colors.red;
      description = 'Sağlıklı Yaşam';
    } else {
      icon = Icons.emoji_events;
      color = Colors.orange;
      description = badge.name;
    }

    return Container(
      width: Get.width * 0.43,
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 2,
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.white, size: 32),
          ),
          const SizedBox(height: 12),
          Text(
            badge.name,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            description,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildLeaderboardItem(
    LeaderboardModel item,
    int rank,
    bool isUserCity,
  ) {
    Color rankColor;
    IconData rankIcon;

    if (rank == 1) {
      rankColor = Colors.amber;
      rankIcon = Icons.looks_one;
    } else if (rank == 2) {
      rankColor = Colors.grey[400]!;
      rankIcon = Icons.looks_two;
    } else if (rank == 3) {
      rankColor = Colors.brown[400]!;
      rankIcon = Icons.looks_3;
    } else {
      rankColor = Colors.grey[300]!;
      rankIcon = Icons.circle;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: isUserCity ? 4 : 2,
      color: isUserCity ? const Color(0xFF4CAF50).withOpacity(0.1) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isUserCity ? const Color(0xFF4CAF50) : Colors.transparent,
          width: isUserCity ? 2 : 0,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            // Sıra numarası
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: rankColor,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: rank <= 3
                    ? Icon(rankIcon, color: Colors.white, size: 28)
                    : Text(
                        '$rank',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
            const SizedBox(width: 16),
            // Şehir bilgisi
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.city,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: isUserCity ? const Color(0xFF4CAF50) : Colors.black,
                          ),
                        ),
                      ),
                      if (isUserCity)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF4CAF50),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            'Sen',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Ortalama Sağlık Skoru: ${item.avgHealthScore}',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

