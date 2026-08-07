import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../core/database/app_database.dart';
import '../../core/algorithms/algorithms.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  final _dateFormat = DateFormat('EEE, MMM d');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('HealthPulse'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.pushNamed(context, '/settings'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          // Trigger data refresh
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Date header
              Text(
                _dateFormat.format(DateTime.now()),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 16),
              
              // Top metrics row
              Row(
                children: [
                  Expanded(child: _buildSleepScoreCard(context)),
                  const SizedBox(width: 12),
                  Expanded(child: _buildRecoveryCard(context)),
                ],
              ),
              const SizedBox(height: 12),
              
              // Second row
              Row(
                children: [
                  Expanded(child: _buildHrvCard(context)),
                  const SizedBox(width: 12),
                  Expanded(child: _buildRestingHrCard(context)),
                ],
              ),
              const SizedBox(height: 12),
              
              // Steps card full width
              _buildStepsCard(context),
              const SizedBox(height: 12),
              
              // Calories card
              _buildCaloriesCard(context),
              const SizedBox(height: 16),
              
              // Trend chart placeholder
              _buildTrendChart(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSleepScoreCard(BuildContext context) {
    return _MetricCard(
      title: 'Сон',
      value: '78',
      unit: '/100',
      icon: Icons.bedtime,
      trend: 5,
      color: Colors.indigo,
      onTap: () => Navigator.pushNamed(context, '/sleep'),
    );
  }

  Widget _buildRecoveryCard(BuildContext context) {
    return _MetricCard(
      title: 'Восстановление',
      value: '65',
      unit: '/100',
      icon: Icons.favorite,
      trend: -3,
      color: Colors.green,
      onTap: () {},
    );
  }

  Widget _buildHrvCard(BuildContext context) {
    return _MetricCard(
      title: 'ВСР',
      value: '45',
      unit: ' мс',
      icon: Icons.monitor_heart,
      trend: 2,
      color: Colors.orange,
      status: HrvStatusCalculator.getLabel(HrvStatus.normal),
      onTap: () => Navigator.pushNamed(context, '/heart'),
    );
  }

  Widget _buildRestingHrCard(BuildContext context) {
    return _MetricCard(
      title: 'Пульс покоя',
      value: '58',
      unit: ' уд/мин',
      icon: Icons.favorite_border,
      trend: -1,
      color: Colors.red,
      onTap: () => Navigator.pushNamed(context, '/heart'),
    );
  }

  Widget _buildStepsCard(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.directions_walk, color: Colors.blue[700]),
                const SizedBox(width: 8),
                Text('Шаги', style: Theme.of(context).textTheme.titleSmall),
                const Spacer(),
                Icon(Icons.trending_up, size: 16, color: Colors.green[700]),
                const SizedBox(width: 4),
                Text('+12%', style: TextStyle(color: Colors.green[700])),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('7,542', style: Theme.of(context).textTheme.headlineMedium),
                    Text('из 10,000', style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
                SizedBox(
                  width: 100,
                  height: 100,
                  child: CircularProgressIndicator(
                    value: 0.75,
                    strokeWidth: 8,
                    backgroundColor: Colors.grey[300],
                    valueColor: AlwaysStoppedAnimation(Colors.blue),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCaloriesCard(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(Icons.local_fire_department, color: Colors.orange[700]),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Калории', style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 4),
                Text('2,340 ккал', style: Theme.of(context).textTheme.headlineSmall),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTrendChart(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Тренд восстановления (7 дней)', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(show: false),
                  titlesData: FlTitlesData(show: true),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: [
                        FlSpot(0, 65),
                        FlSpot(1, 68),
                        FlSpot(2, 72),
                        FlSpot(3, 70),
                        FlSpot(4, 75),
                        FlSpot(5, 73),
                        FlSpot(6, 78),
                      ],
                      isCurved: true,
                      color: Colors.green,
                      barWidth: 3,
                      dotData: FlDotData(show: true),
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
}

class _MetricCard extends StatelessWidget {
  final String title;
  final String value;
  final String unit;
  final IconData icon;
  final int? trend;
  final Color color;
  final String? status;
  final VoidCallback? onTap;

  const _MetricCard({
    required this.title,
    required this.value,
    required this.unit,
    required this.icon,
    this.trend,
    required this.color,
    this.status,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, size: 20, color: color),
                  const SizedBox(width: 6),
                  Text(title, style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(value, style: Theme.of(context).textTheme.headlineSmall),
                  Text(unit, style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
              if (trend != null) ...[
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      trend! >= 0 ? Icons.arrow_upward : Icons.arrow_downward,
                      size: 14,
                      color: trend! >= 0 ? Colors.green : Colors.red,
                    ),
                    Text(
                      '${trend!.abs()}%',
                      style: TextStyle(
                        fontSize: 12,
                        color: trend! >= 0 ? Colors.green : Colors.red,
                      ),
                    ),
                  ],
                ),
              ],
              if (status != null) ...[
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    status!,
                    style: TextStyle(fontSize: 10, color: color),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
