import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../controllers/progress_controller.dart';
import '../controllers/auth_controller.dart';
import '../../data/repositories/daily_logs_repository.dart';
import '../../data/repositories/journal_repository.dart';
import '../../data/model/daily_log_model.dart';
import '../../data/model/journal_model.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();
    final userId = authController.user['userId'] ?? '';
    final progressController = Get.put(
      ProgressController(
        DailyLogsRepository(),
        JournalRepository(),
      ),
      tag: 'progress',
    );

    // Verileri yükle
    WidgetsBinding.instance.addPostFrameCallback((_) {
      progressController.loadProgress(userId);
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('İlerleme'),
        backgroundColor: const Color(0xFF4CAF50),
        foregroundColor: Colors.white,
      ),
      body: Obx(() {
        if (progressController.loading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (progressController.error.value.isNotEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                Text(
                  progressController.error.value,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => progressController.loadProgress(userId),
                  child: const Text('Yeniden Dene'),
                ),
              ],
            ),
          );
        }

        if (progressController.logs.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.trending_up, size: 64, color: Colors.grey),
                SizedBox(height: 16),
                Text(
                  'Henüz yeterli veri bulunmuyor',
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
                Text(
                  'En az 5 günlük veri gerekli',
                  style: TextStyle(fontSize: 14, color: Colors.grey),
                ),
              ],
            ),
          );
        }

        // Grafik için verileri hazırla
        final chartData = progressController.logs.reversed.toList();

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Grafik başlığı
              const Text(
                'Son 5 Günün Sağlık Skorları',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              // Çizgi grafik
              Container(
                height: 250,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: LineChart(
                  _buildLineChart(chartData),
                ),
              ),

              const SizedBox(height: 32),

              // Günlük notlar başlığı
              const Text(
                'Günlük Notlar',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              // Günlük notlar listesi
              ...chartData.map((log) {
                final journalNote = progressController.journals
                    .firstWhereOrNull((j) => j.date == log.date);
                return _buildDayCard(log, journalNote);
              }).toList(),
            ],
          ),
        );
      }),
    );
  }

  LineChartData _buildLineChart(List<DailyLogModel> data) {
    // Min ve max değerleri hesapla
    double minY = 0;
    double maxY = 100;
    if (data.isNotEmpty) {
      final scores = data.map((e) => e.healthScore).toList();
      minY = (scores.reduce((a, b) => a < b ? a : b) - 10).clamp(0, 100);
      maxY = (scores.reduce((a, b) => a > b ? a : b) + 10).clamp(0, 100);
    }

    return LineChartData(
      gridData: FlGridData(
        show: true,
        drawVerticalLine: false,
        horizontalInterval: 20,
        getDrawingHorizontalLine: (value) {
          return FlLine(
            color: Colors.grey[300]!,
            strokeWidth: 1,
          );
        },
      ),
      titlesData: FlTitlesData(
        show: true,
        rightTitles: const AxisTitles(
          sideTitles: SideTitles(showTitles: false),
        ),
        topTitles: const AxisTitles(
          sideTitles: SideTitles(showTitles: false),
        ),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 30,
            interval: 1,
            getTitlesWidget: (value, meta) {
              final index = value.toInt();
              if (index < 0 || index >= data.length) {
                return const Text('');
              }
              try {
                final date = DateTime.parse(data[index].date);
                return Text(
                  DateFormat('dd/MM', 'tr_TR').format(date),
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                );
              } catch (e) {
                return Text(
                  '${index + 1}',
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                );
              }
            },
          ),
        ),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 40,
            interval: 20,
            getTitlesWidget: (value, meta) {
              return Text(
                value.toInt().toString(),
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                ),
              );
            },
          ),
        ),
      ),
      borderData: FlBorderData(
        show: true,
        border: Border.all(color: Colors.grey[300]!),
      ),
      minX: 0,
      maxX: (data.length - 1).toDouble(),
      minY: minY,
      maxY: maxY,
      lineBarsData: [
        LineChartBarData(
          spots: data.asMap().entries.map((entry) {
            return FlSpot(entry.key.toDouble(), entry.value.healthScore);
          }).toList(),
          isCurved: true,
          color: const Color(0xFF4CAF50),
          barWidth: 3,
          isStrokeCapRound: true,
          dotData: FlDotData(
            show: true,
            getDotPainter: (spot, percent, barData, index) {
              return FlDotCirclePainter(
                radius: 5,
                color: const Color(0xFF4CAF50),
                strokeWidth: 2,
                strokeColor: Colors.white,
              );
            },
          ),
          belowBarData: BarAreaData(
            show: true,
            color: const Color(0xFF4CAF50).withOpacity(0.1),
          ),
        ),
      ],
    );
  }

  Widget _buildDayCard(DailyLogModel log, JournalModel? journalNote) {
    String formattedDate = log.date;
    try {
      final parsedDate = DateTime.parse(log.date);
      formattedDate = DateFormat('dd MMMM yyyy', 'tr_TR').format(parsedDate);
    } catch (e) {
      // Parse edilemezse olduğu gibi göster
    }

    IconData moodIcon = Icons.sentiment_neutral;
    Color moodColor = Colors.orange;

    if (journalNote != null) {
      switch (journalNote.mood.toLowerCase()) {
        case 'pozitif':
          moodIcon = Icons.sentiment_very_satisfied;
          moodColor = Colors.green;
          break;
        case 'negatif':
          moodIcon = Icons.sentiment_very_dissatisfied;
          moodColor = Colors.red;
          break;
        default:
          moodIcon = Icons.sentiment_neutral;
          moodColor = Colors.orange;
      }
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF4CAF50).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.calendar_today,
                    color: Color(0xFF4CAF50),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    formattedDate,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE91E63).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${log.healthScore.toStringAsFixed(1)}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFE91E63),
                    ),
                  ),
                ),
              ],
            ),
            if (journalNote != null) ...[
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(moodIcon, color: moodColor, size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      journalNote.note,
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                ],
              ),
            ] else ...[
              const SizedBox(height: 12),
              const Text(
                'Bu güne ait not bulunmuyor',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

