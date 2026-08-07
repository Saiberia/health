import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../core/algorithms/algorithms.dart';

class HeartScreen extends StatelessWidget {
  const HeartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Сердце и ВСР')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // HRV Status badge
            _buildHrvStatusCard(context),
            const SizedBox(height: 16),
            
            // Daily HR chart with zones
            _buildDailyHrChart(context),
            const SizedBox(height: 16),
            
            // HRV trend with baseline
            _buildHrvTrendChart(context),
            const SizedBox(height: 16),
            
            // Resting HR history
            _buildRestingHrHistory(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHrvStatusCard(BuildContext context) {
    final status = HrvStatus.normal;
    final label = HrvStatusCalculator.getLabel(status);
    
    Color statusColor;
    switch (status) {
      case HrvStatus.ready:
        statusColor = Colors.green;
        break;
      case HrvStatus.normal:
        statusColor = Colors.orange;
        break;
      case HrvStatus.strained:
        statusColor = Colors.red;
        break;
    }

    return Card(
      color: statusColor.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(Icons.analytics, color: statusColor, size: 32),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Статус ВСР', style: Theme.of(context).textTheme.titleSmall),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: statusColor,
                  ),
                ),
              ],
            ),
            const Spacer(),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('Текущая', style: Theme.of(context).textTheme.bodySmall),
                Text('45 мс', style: Theme.of(context).textTheme.headlineSmall),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDailyHrChart(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Пульс по зонам (сегодня)', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 16),
            SizedBox(
              height: 250,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(show: true),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          if (value == 60) return const Text('60');
                          if (value == 120) return const Text('120');
                          if (value == 180) return const Text('180');
                          return const Text('');
                        },
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          switch (value.toInt()) {
                            case 0: return const Text('6:00');
                            case 6: return const Text('12:00');
                            case 12: return const Text('18:00');
                            case 18: return const Text('0:00');
                            default: return const Text('');
                          }
                        },
                      ),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: [
                        FlSpot(0, 55),
                        FlSpot(2, 58),
                        FlSpot(4, 62),
                        FlSpot(6, 75),
                        FlSpot(8, 95),
                        FlSpot(10, 145),
                        FlSpot(11, 165),
                        FlSpot(12, 155),
                        FlSpot(13, 120),
                        FlSpot(14, 85),
                        FlSpot(16, 78),
                        FlSpot(18, 72),
                        FlSpot(20, 65),
                        FlSpot(22, 58),
                        FlSpot(24, 55),
                      ],
                      isCurved: true,
                      color: Colors.red,
                      barWidth: 2,
                      dotData: FlDotData(show: false),
                      belowBarData: BarAreaData(
                        show: true,
                        gradient: LinearGradient(
                          colors: [
                            Colors.red.withOpacity(0.3),
                            Colors.red.withOpacity(0.1),
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: [
                _buildZoneLegend('Зона 1', '55 мин', Colors.blue),
                _buildZoneLegend('Зона 2', '42 мин', Colors.green),
                _buildZoneLegend('Зона 3', '28 мин', Colors.yellow[700]!),
                _buildZoneLegend('Зона 4', '15 мин', Colors.orange),
                _buildZoneLegend('Зона 5', '8 мин', Colors.red),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildZoneLegend(String label, String value, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text('$label: $value', style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  Widget _buildHrvTrendChart(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Тренд ВСР (30 дней)', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(show: true),
                  titlesData: FlTitlesData(show: true),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: [
                        FlSpot(0, 42),
                        FlSpot(5, 45),
                        FlSpot(10, 48),
                        FlSpot(15, 44),
                        FlSpot(20, 50),
                        FlSpot(25, 47),
                        FlSpot(30, 45),
                      ],
                      isCurved: true,
                      color: Colors.green,
                      barWidth: 2,
                      dotData: FlDotData(show: false),
                    ),
                    // Baseline line
                    LineChartBarData(
                      spots: [
                        FlSpot(0, 46),
                        FlSpot(30, 46),
                      ],
                      isCurved: false,
                      color: Colors.grey,
                      barWidth: 2,
                      dotData: FlDotData(show: false),
                      dashArray: [5, 5],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: Text(
                'Пунктир: 30-дневная базовая линия (46 мс)',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRestingHrHistory(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Пульс покоя (7 дней)', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 16),
            SizedBox(
              height: 150,
              child: BarChart(
                BarChartData(
                  gridData: FlGridData(show: false),
                  titlesData: FlTitlesData(show: true),
                  borderData: FlBorderData(show: false),
                  barGroups: [
                    BarChartGroupData(x: 0, barRods: [BarChartRodData(toY: 58, color: Colors.red)]),
                    BarChartGroupData(x: 1, barRods: [BarChartRodData(toY: 56, color: Colors.red)]),
                    BarChartGroupData(x: 2, barRods: [BarChartRodData(toY: 59, color: Colors.red)]),
                    BarChartGroupData(x: 3, barRods: [BarChartRodData(toY: 57, color: Colors.red)]),
                    BarChartGroupData(x: 4, barRods: [BarChartRodData(toY: 55, color: Colors.red)]),
                    BarChartGroupData(x: 5, barRods: [BarChartRodData(toY: 58, color: Colors.red)]),
                    BarChartGroupData(x: 6, barRods: [BarChartRodData(toY: 58, color: Colors.red)]),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
