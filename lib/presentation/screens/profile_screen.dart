import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/profile_controller.dart';
import '../controllers/auth_controller.dart';
import '../../data/repositories/daily_logs_repository.dart';
import '../../data/model/daily_log_model.dart';
import '../widgets/stat_card.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();
    final userId = authController.user['userId'] ?? '';
    final profileController = Get.put(
      ProfileController(DailyLogsRepository()),
      tag: 'profile',
    );

    // Verileri yükle
    WidgetsBinding.instance.addPostFrameCallback((_) {
      profileController.loadUserLogs(userId);
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil'),
        backgroundColor: const Color(0xFF4CAF50),
        foregroundColor: Colors.white,
      ),
      body: Obx(() {
        if (profileController.loading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (profileController.error.value.isNotEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                Text(
                  profileController.error.value,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => profileController.loadUserLogs(userId),
                  child: const Text('Yeniden Dene'),
                ),
              ],
            ),
          );
        }

        final latestLog = profileController.latestLog;
        if (latestLog == null) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.inbox, size: 64, color: Colors.grey),
                SizedBox(height: 16),
                Text(
                  'Henüz veri bulunmuyor',
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
              ],
            ),
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Büyük istatistik kartı - Uyku süresi
              StatCard(
                title: 'Uyku Süresi',
                value: '${latestLog.sleepHours.toStringAsFixed(1)} saat',
                icon: Icons.bedtime,
                color: const Color(0xFF2196F3),
                date: latestLog.date,
              ),
              const SizedBox(height: 16),

              // Diğer veriler
              _buildInfoCard(
                icon: Icons.directions_walk,
                label: 'Adım Sayısı',
                value: '${latestLog.steps} adım',
                color: const Color(0xFF4CAF50),
              ),
              const SizedBox(height: 12),
              _buildInfoCard(
                icon: Icons.water_drop,
                label: 'Su Miktarı',
                value: '${latestLog.waterMl} ml',
                color: const Color(0xFF00BCD4),
              ),
              const SizedBox(height: 12),
              _buildInfoCard(
                icon: Icons.phone_android,
                label: 'Ekran Süresi',
                value: '${latestLog.screenTimeMin} dakika',
                color: const Color(0xFFFF9800),
              ),
              const SizedBox(height: 24),

              // Sağlık Puanı
              Container(
                padding: const EdgeInsets.all(24.0),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFF4CAF50).withOpacity(0.8),
                      const Color(0xFF2196F3).withOpacity(0.8),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    const Text(
                      'Sağlık Puanı',
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      latestLog.healthScore.toStringAsFixed(1),
                      style: const TextStyle(
                        fontSize: 48,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildInfoCard({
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
}

