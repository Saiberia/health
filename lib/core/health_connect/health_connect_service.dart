import 'package:flutter/foundation.dart';
import 'package:health/health.dart';
import '../database/app_database.dart';

class HealthConnectService {
  final Health _health = Health();
  
  bool get isAvailable => defaultTargetPlatform == TargetPlatform.android;

  Future<bool> requestPermissions() async {
    if (!isAvailable) return false;

    try {
      // Request permissions for all health data types
      bool requested = await _health.requestAuthorization([
        HealthDataType.SLEEP_ASLEEP,
        HealthDataType.SLEEP_AWAKE,
        HealthDataType.SLEEP_DEEP,
        HealthDataType.SLEEP_REM,
        HealthDataType.SLEEP_LIGHT,
        HealthDataType.HEART_RATE,
        HealthDataType.HEART_RATE_VARIABILITY_RMSSD,
        HealthDataType.RESTING_HEART_RATE,
        HealthDataType.STEPS,
        HealthDataType.DISTANCE,
        HealthDataType.ACTIVE_ENERGY_BURNED,
        HealthDataType.TOTAL_CALORIES_BURNED,
        HealthDataType.WORKOUT,
        HealthDataType.BLOOD_OXYGEN,
        HealthDataType.RESPIRATORY_RATE,
      ]);
      return requested;
    } catch (e) {
      debugPrint('Error requesting health permissions: $e');
      return false;
    }
  }

  Future<List<HealthDataPoint>> fetchSleepData({
    required DateTime startTime,
    required DateTime endTime,
  }) async {
    if (!isAvailable) return [];

    try {
      return await _health.getHealthDataFromTypes(
        startTime: startTime,
        endTime: endTime,
        types: [
          HealthDataType.SLEEP_ASLEEP,
          HealthDataType.SLEEP_AWAKE,
          HealthDataType.SLEEP_DEEP,
          HealthDataType.SLEEP_REM,
          HealthDataType.SLEEP_LIGHT,
        ],
      );
    } catch (e) {
      debugPrint('Error fetching sleep data: $e');
      return [];
    }
  }

  Future<List<HealthDataPoint>> fetchHeartRateData({
    required DateTime startTime,
    required DateTime endTime,
  }) async {
    if (!isAvailable) return [];

    try {
      return await _health.getHealthDataFromTypes(
        startTime: startTime,
        endTime: endTime,
        types: [
          HealthDataType.HEART_RATE,
          HealthDataType.HEART_RATE_VARIABILITY_RMSSD,
          HealthDataType.RESTING_HEART_RATE,
        ],
      );
    } catch (e) {
      debugPrint('Error fetching heart rate data: $e');
      return [];
    }
  }

  Future<List<HealthDataPoint>> fetchActivityData({
    required DateTime startTime,
    required DateTime endTime,
  }) async {
    if (!isAvailable) return [];

    try {
      return await _health.getHealthDataFromTypes(
        startTime: startTime,
        endTime: endTime,
        types: [
          HealthDataType.STEPS,
          HealthDataType.DISTANCE,
          HealthDataType.ACTIVE_ENERGY_BURNED,
          HealthDataType.TOTAL_CALORIES_BURNED,
        ],
      );
    } catch (e) {
      debugPrint('Error fetching activity data: $e');
      return [];
    }
  }

  Future<List<HealthDataPoint>> fetchWorkoutData({
    required DateTime startTime,
    required DateTime endTime,
  }) async {
    if (!isAvailable) return [];

    try {
      return await _health.getHealthDataFromTypes(
        startTime: startTime,
        endTime: endTime,
        types: [HealthDataType.WORKOUT],
      );
    } catch (e) {
      debugPrint('Error fetching workout data: $e');
      return [];
    }
  }

  Future<void> syncHealthDataToDatabase(AppDatabase db) async {
    if (!isAvailable) return;

    final now = DateTime.now();
    final thirtyDaysAgo = now.subtract(const Duration(days: 30));

    // Fetch all data types
    final sleepData = await fetchSleepData(startTime: thirtyDaysAgo, endTime: now);
    final hrData = await fetchHeartRateData(startTime: thirtyDaysAgo, endTime: now);
    final activityData = await fetchActivityData(startTime: thirtyDaysAgo, endTime: now);
    final workoutData = await fetchWorkoutData(startTime: thirtyDaysAgo, endTime: now);

    // Process and store in database
    await _processSleepData(db, sleepData);
    await _processHeartRateData(db, hrData);
    await _processActivityData(db, activityData);
    await _processWorkoutData(db, workoutData);
  }

  Future<void> _processSleepData(AppDatabase db, List<HealthDataPoint> data) async {
    // Group by session date
    Map<String, List<HealthDataPoint>> sessions = {};
    
    for (var point in data) {
      String dateKey = point.dateTo.toIso8601String().split('T')[0];
      sessions.putIfAbsent(dateKey, () => []);
      sessions[dateKey]!.add(point);
    }

    for (var entry in sessions.entries) {
      await db.transaction(() async {
        // Calculate sleep metrics
        int totalMinutes = 0;
        double deepPercent = 0;
        double remPercent = 0;
        double efficiency = 0;

        for (var point in entry.value) {
          if (point.value is SleepSessionRecord) {
            var record = point.value as SleepSessionRecord;
            totalMinutes += (record.endTime - record.startTime).inMinutes;
            
            // Calculate stage percentages based on duration
            // This is simplified - real implementation would track stages separately
          }
        }

        if (totalMinutes > 0) {
          // Insert sleep session
          final session = SleepSessionsCompanion.insert(
            id: const Uuid().v4(),
            date: DateTime.parse(entry.key),
            startTime: entry.value.first.dateFrom.millisecondsSinceEpoch,
            endTime: entry.value.last.dateTo.millisecondsSinceEpoch,
            durationMinutes: totalMinutes,
            deepPercent: deepPercent,
            remPercent: remPercent,
            efficiency: efficiency,
            updatedAt: DateTime.now(),
          );
          
          await db.into(db.sleepSessions).insert(session);
        }
      });
    }
  }

  Future<void> _processHeartRateData(AppDatabase db, List<HealthDataPoint> data) async {
    for (var point in data) {
      if (point.value is HeartRateRecord) {
        var record = point.value as HeartRateRecord;
        
        for (var sample in record.samples) {
          await db.into(db.heartRateSamples).insert(
            HeartRateSamplesCompanion.insert(
              id: const Uuid().v4(),
              timestamp: sample.time.millisecondsSinceEpoch,
              heartRate: sample.heartRate,
              updatedAt: DateTime.now(),
            ),
          );
        }
      } else if (point.value is HeartRateVariabilityRmssdRecord) {
        var record = point.value as HeartRateVariabilityRmssdRecord;
        
        for (var sample in record.samples) {
          await db.into(db.hrvSamples).insert(
            HrvSamplesCompanion.insert(
              id: const Uuid().v4(),
              timestamp: sample.time.millisecondsSinceEpoch,
              hrvRmssd: sample.hrvRmssd,
              updatedAt: DateTime.now(),
            ),
          );
        }
      }
    }
  }

  Future<void> _processActivityData(AppDatabase db, List<HealthDataPoint> data) async {
    // Group steps by day
    Map<String, int> dailySteps = {};
    
    for (var point in data) {
      if (point.value is StepsRecord) {
        var record = point.value as StepsRecord;
        String dateKey = point.dateFrom.toIso8601String().split('T')[0];
        
        for (var sample in record.samples) {
          dailySteps[dateKey] = (dailySteps[dateKey] ?? 0) + sample.count.round();
        }
      }
    }

    for (var entry in dailySteps.entries) {
      await db.into(db.stepsDaily).insert(
        StepsDailyCompanion.insert(
          id: const Uuid().v4(),
          date: DateTime.parse(entry.key),
          steps: entry.value,
          updatedAt: DateTime.now(),
        ),
        mode: InsertMode.insertOrReplace,
      );
    }
  }

  Future<void> _processWorkoutData(AppDatabase db, List<HealthDataPoint> data) async {
    for (var point in data) {
      if (point.value is ExerciseSessionRecord) {
        var record = point.value as ExerciseSessionRecord;
        
        await db.into(db.workouts).insert(
          WorkoutsCompanion.insert(
            id: const Uuid().v4(),
            type: record.exerciseType?.name ?? 'unknown',
            startTime: record.startTime.millisecondsSinceEpoch,
            endTime: record.endTime.millisecondsSinceEpoch,
            durationSeconds: (record.endTime - record.startTime).inSeconds,
            calories: 0, // Would need to fetch from separate calories record
            updatedAt: DateTime.now(),
          ),
        );
      }
    }
  }
}
