import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class WorkoutsScreen extends StatelessWidget {
  const WorkoutsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Тренировки')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _workouts.length,
        itemBuilder: (context, index) {
          final workout = _workouts[index];
          return _buildWorkoutCard(context, workout);
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildWorkoutCard(BuildContext context, Map<String, dynamic> workout) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => WorkoutDetailScreen(workout: workout))),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: _getWorkoutColor(workout['type']).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(_getWorkoutIcon(workout['type']), color: _getWorkoutColor(workout['type'])),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _getWorkoutName(workout['type']),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      DateFormat('dd MMMM, HH:mm').format(workout['date']),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${workout['duration']} мин',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  Text(
                    '${workout['calories']} ккал',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getWorkoutColor(String type) {
    switch (type) {
      case 'running': return Colors.orange;
      case 'cycling': return Colors.blue;
      case 'strength': return Colors.red;
      case 'yoga': return Colors.green;
      default: return Colors.grey;
    }
  }

  IconData _getWorkoutIcon(String type) {
    switch (type) {
      case 'running': return Icons.directions_run;
      case 'cycling': return Icons.directions_bike;
      case 'strength': return Icons.fitness_center;
      case 'yoga': return Icons.self_improvement;
      default: return Icons.sports;
    }
  }

  String _getWorkoutName(String type) {
    switch (type) {
      case 'running': return 'Бег';
      case 'cycling': return 'Велосипед';
      case 'strength': return 'Силовая';
      case 'yoga': return 'Йога';
      default: return 'Тренировка';
    }
  }

  static final List<Map<String, dynamic>> _workouts = [
    {'type': 'running', 'date': DateTime.now().subtract(const Duration(hours: 2)), 'duration': 45, 'calories': 520, 'avgHr': 152, 'maxHr': 175},
    {'type': 'strength', 'date': DateTime.now().subtract(const Duration(days: 1)), 'duration': 60, 'calories': 380, 'avgHr': 128, 'maxHr': 165},
    {'type': 'cycling', 'date': DateTime.now().subtract(const Duration(days: 2)), 'duration': 90, 'calories': 780, 'avgHr': 142, 'maxHr': 168},
    {'type': 'yoga', 'date': DateTime.now().subtract(const Duration(days: 3)), 'duration': 45, 'calories': 180, 'avgHr': 95, 'maxHr': 115},
  ];
}

class WorkoutDetailScreen extends StatelessWidget {
  final Map<String, dynamic> workout;

  const WorkoutDetailScreen({super.key, required this.workout});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_getWorkoutName(workout['type']))),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Summary cards
            Row(
              children: [
                Expanded(child: _buildSummaryCard('Длительность', '${workout['duration']} мин', Icons.timer)),
                const SizedBox(width: 12),
                Expanded(child: _buildSummaryCard('Калории', '${workout['calories']} ккал', Icons.local_fire_department)),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _buildSummaryCard('Средний пульс', '${workout['avgHr']} уд/мин', Icons.favorite)),
                const SizedBox(width: 12),
                Expanded(child: _buildSummaryCard('Макс. пульс', '${workout['maxHr']} уд/мин', Icons.favorite_border)),
              ],
            ),
            const SizedBox(height: 24),
            
            // HR chart placeholder
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Пульс во время тренировки', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 200,
                      child: Center(child: Text('[График пульса]')),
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

  Widget _buildSummaryCard(String label, String value, IconData icon) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Icon(icon, size: 24),
            const SizedBox(height: 8),
            Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text(label, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }

  String _getWorkoutName(String type) {
    switch (type) {
      case 'running': return 'Бег';
      case 'cycling': return 'Велосипед';
      case 'strength': return 'Силовая';
      case 'yoga': return 'Йога';
      default: return 'Тренировка';
    }
  }
}
