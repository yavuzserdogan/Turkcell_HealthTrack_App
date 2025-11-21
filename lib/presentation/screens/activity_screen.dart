import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../controllers/activity_controller.dart';
import '../controllers/auth_controller.dart';
import '../../data/repositories/daily_logs_repository.dart';
import '../../data/repositories/recommendations_repository.dart';
import '../../data/model/daily_log_model.dart';
import '../../data/model/recommendation_model.dart';
import 'journal_screen.dart';

class ActivityScreen extends StatefulWidget {
  const ActivityScreen({super.key});

  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
  final ActivityController activityController = Get.put(
    ActivityController(
      DailyLogsRepository(),
      RecommendationsRepository(),
    ),
    tag: 'activity',
  );
  List<String> availableDates = [];
  bool isLoadingDates = false;

  @override
  void initState() {
    super.initState();
    _loadAvailableDates();
  }

  Future<void> _loadAvailableDates() async {
    setState(() {
      isLoadingDates = true;
    });

    try {
      final authController = Get.find<AuthController>();
      final userId = authController.user['userId'] ?? '';
      final logsResult = await DailyLogsRepository().getLogs(userId);
      final allLogs = (logsResult as List)
          .map((json) => DailyLogModel.fromJson(json))
          .toList();

      setState(() {
        availableDates = allLogs.map((log) => log.date).toList();
        availableDates.sort((a, b) => b.compareTo(a)); // En yeni tarih önce
        isLoadingDates = false;
      });

      // İlk tarihi seç
      if (availableDates.isNotEmpty) {
        activityController.loadActivity(
          authController.user['userId'] ?? '',
          availableDates.first,
        );
      }
    } catch (e) {
      setState(() {
        isLoadingDates = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();
    final userId = authController.user['userId'] ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Aktivite Takibi'),
        backgroundColor: const Color(0xFF4CAF50),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Tarih seçici
          Container(
            padding: const EdgeInsets.all(16.0),
            color: Colors.grey[100],
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Tarih Seç',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                isLoadingDates
                    ? const Center(child: CircularProgressIndicator())
                    : availableDates.isEmpty
                        ? const Text('Henüz veri bulunmuyor')
                        : Obx(() => Container(
                              height: 50,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.grey[300]!),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  value: activityController.selectedDate.value.isEmpty
                                      ? availableDates.first
                                      : activityController.selectedDate.value,
                                  isExpanded: true,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16),
                                  items: availableDates.map((date) {
                                    String formattedDate = date;
                                    try {
                                      final parsedDate = DateTime.parse(date);
                                      formattedDate = DateFormat('dd MMMM yyyy', 'tr_TR')
                                          .format(parsedDate);
                                    } catch (e) {
                                      // Parse edilemezse olduğu gibi göster
                                    }
                                    return DropdownMenuItem(
                                      value: date,
                                      child: Text(formattedDate),
                                    );
                                  }).toList(),
                                  onChanged: (selectedDate) {
                                    if (selectedDate != null) {
                                      activityController.loadActivity(
                                        userId,
                                        selectedDate,
                                      );
                                    }
                                  },
                                ),
                              ),
                            )),
              ],
            ),
          ),

          // İçerik
          Expanded(
            child: Obx(() {
              if (activityController.loading.value) {
                return const Center(child: CircularProgressIndicator());
              }

              final selectedLog = activityController.selectedLog.value;
              if (selectedLog == null) {
                return const Center(
                  child: Text('Veri bulunamadı'),
                );
              }

              return SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Günlük veriler
                    _buildActivityCard(
                      icon: Icons.bedtime,
                      label: 'Uyku Süresi',
                      value: '${selectedLog.sleepHours.toStringAsFixed(1)} saat',
                      color: const Color(0xFF2196F3),
                    ),
                    const SizedBox(height: 12),
                    _buildActivityCard(
                      icon: Icons.directions_walk,
                      label: 'Adım Sayısı',
                      value: '${selectedLog.steps} adım',
                      color: const Color(0xFF4CAF50),
                    ),
                    const SizedBox(height: 12),
                    _buildActivityCard(
                      icon: Icons.water_drop,
                      label: 'Su Miktarı',
                      value: '${selectedLog.waterMl} ml',
                      color: const Color(0xFF00BCD4),
                    ),
                    const SizedBox(height: 12),
                    _buildActivityCard(
                      icon: Icons.phone_android,
                      label: 'Ekran Süresi',
                      value: '${selectedLog.screenTimeMin} dakika',
                      color: const Color(0xFFFF9800),
                    ),
                    const SizedBox(height: 12),
                    _buildActivityCard(
                      icon: Icons.favorite,
                      label: 'Sağlık Puanı',
                      value: selectedLog.healthScore.toStringAsFixed(1),
                      color: const Color(0xFFE91E63),
                    ),

                    const SizedBox(height: 32),

                    // Otomatik Öneriler
                    const Text(
                      'Otomatik Öneriler',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Obx(() {
                      if (activityController.recommendations.isEmpty) {
                        return Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Row(
                              children: [
                                const Icon(Icons.info_outline,
                                    color: Colors.grey),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    _generateRecommendations(selectedLog),
                                    style: const TextStyle(fontSize: 14),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }

                      return Column(
                        children: activityController.recommendations
                            .map((rec) => _buildRecommendationCard(rec))
                            .toList(),
                      );
                    }),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildActivityCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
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

  Widget _buildRecommendationCard(RecommendationModel rec) {
    IconData icon;
    Color color;
    switch (rec.category.toLowerCase()) {
      case 'uyku':
        icon = Icons.bedtime;
        color = const Color(0xFF2196F3);
        break;
      case 'adım':
      case 'aktivite':
        icon = Icons.directions_walk;
        color = const Color(0xFF4CAF50);
        break;
      case 'su':
        icon = Icons.water_drop;
        color = const Color(0xFF00BCD4);
        break;
      case 'ekran':
        icon = Icons.phone_android;
        color = const Color(0xFFFF9800);
        break;
      default:
        icon = Icons.lightbulb;
        color = const Color(0xFFFFC107);
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                rec.message,
                style: const TextStyle(fontSize: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _generateRecommendations(DailyLogModel log) {
    List<String> recommendations = [];

    if (log.sleepHours < 7) {
      recommendations.add('Biraz daha erken uyumayı dene');
    }

    if (log.steps < 5000) {
      recommendations.add('Bugün hedefini artırabilirsin');
    }

    if (log.waterMl < 1500) {
      recommendations.add('Daha fazla su içmeyi unutma');
    }

    if (log.screenTimeMin > 300) {
      recommendations.add('Ekran süresini azaltmayı dene');
    }

    if (recommendations.isEmpty) {
      return 'Harika gidiyorsun! Hedeflerine ulaşıyorsun.';
    }

    return recommendations.join('\n');
  }
}

