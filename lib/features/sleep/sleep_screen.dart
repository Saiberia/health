import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class SleepScreen extends StatelessWidget {
  const SleepScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Анализ сна')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hypnogram chart
            _buildHypnogramCard(context),
            const SizedBox(height: 16),
            
            // Sleep stages breakdown
            _buildStagesBreakdown(context),
            const SizedBox(height: 16),
            
            // Sleep HR and HRV charts
            _buildSleepCharts(context),
            const SizedBox(height: 16),
            
            // History
            _buildHistoryChart(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHypnogramCard(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Гипнограмма', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 16),
            SizedBox(
              height: 120,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(show: false),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          switch (value.toInt()) {
                            case 3: return const Text('Глубокий');
                            case 2: return const Text('Светлый');
                            case 1: return const Text('REM');
                            case 0: return const Text('Бодрствование');
                            default: return const Text('');
                          }
                        },
                      ),
                    ),
                    bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: [
                        FlSpot(0, 1),
                        FlSpot(1, 2),
                        FlSpot(2, 2),
                        FlSpot(3, 3),
                        FlSpot(4, 3),
                        FlSpot(5, 2),
                        FlSpot(6, 1),
                        FlSpot(7, 1),
                        FlSpot(8, 2),
                        FlSpot(9, 3),
                        FlSpot(10, 2),
                        FlSpot(11, 1),
                        FlSpot(12, 0),
                      ],
                      isCurved: false,
                      color: Colors.indigo,
                      barWidth: 2,
                      dotData: FlDotData(show: false),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStagesBreakdown(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Этапы сна', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 16),
            _buildStageRow(context, 'Всего', '7ч 32мин', Colors.grey),
            _buildStageRow(context, 'Глубокий', '1ч 45мин (23%)', Colors.blue),
            _buildStageRow(context, 'REM', '1ч 30мин (20%)', Colors.orange),
            _buildStageRow(context, 'Светкий', '3ч 42мин (49%)', Colors.green),
            _buildStageRow(context, 'Бодрствование', '35мин (8%)', Colors.red),
            const SizedBox(height: 16),
            LinearProgressIndicator(
              value: 0.23,
              backgroundColor: Colors.grey[300],
              valueColor: const AlwaysStoppedAnimation(Colors.blue),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Expanded(
                  child: LinearProgressIndicator(
                    value: 0.20 / 0.77,
                    backgroundColor: Colors.grey[300],
                    valueColor: const AlwaysStoppedAnimation(Colors.orange),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStageRow(BuildContext context, String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 8),
          Text(label),
          const Spacer(),
          Text(value, style: TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildSleepCharts(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Пульс и ВСР во сне', style: Theme.of(context).textTheme.titleMedium),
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
                        FlSpot(0, 52),
                        FlSpot(2, 50),
                        FlSpot(4, 48),
                        FlSpot(6, 55),
                        FlSpot(8, 58),
                        FlSpot(10, 54),
                        FlSpot(12, 52),
                      ],
                      isCurved: true,
                      color: Colors.red,
                      barWidth: 2,
                      dotData: FlDotData(show: false),
                    ),
                    LineChartBarData(
                      spots: [
                        FlSpot(0, 45),
                        FlSpot(2, 48),
                        FlSpot(4, 52),
                        FlSpot(6, 40),
                        FlSpot(8, 38),
                        FlSpot(10, 44),
                        FlSpot(12, 46),
                      ],
                      isCurved: true,
                      color: Colors.green,
                      barWidth: 2,
                      dotData: FlDotData(show: false),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryChart(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('История сна (7 дней)', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: BarChart(
                BarChartData(
                  gridData: FlGridData(show: false),
                  titlesData: FlTitlesData(show: true),
                  borderData: FlBorderData(show: false),
                  barTouchData: BarTouchData(enabled: true),
                  barGroups: [
                    BarChartGroupData(x: 0, barRods: [BarChartRodData(toY: 7.5, color: Colors.indigo)]),
                    BarChartGroupData(x: 1, barRods: [BarChartRodData(toY: 6.8, color: Colors.indigo)]),
                    BarChartGroupData(x: 2, barRods: [BarChartRodData(toY: 8.2, color: Colors.indigo)]),
                    BarChartGroupData(x: 3, barRods: [BarChartRodData(toY: 7.0, color: Colors.indigo)]),
                    BarChartGroupData(x: 4, barRods: [BarChartRodData(toY: 7.8, color: Colors.indigo)]),
                    BarChartGroupData(x: 5, barRods: [BarChartRodData(toY: 6.5, color: Colors.indigo)]),
                    BarChartGroupData(x: 6, barRods: [BarChartRodData(toY: 7.5, color: Colors.indigo)]),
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
