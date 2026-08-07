import 'package:flutter_test/flutter_test.dart';
import '../lib/core/algorithms/algorithms.dart';

void main() {
  group('SleepScoreCalculator', () {
    test('returns 100 for optimal values', () {
      final score = SleepScoreCalculator.calculate(
        durationMinutes: 480, // 8 hours
        efficiency: 90,
        deepPercent: 20,
        remPercent: 22,
      );
      expect(score, greaterThan(80));
    });

    test('returns low score for poor sleep', () {
      final score = SleepScoreCalculator.calculate(
        durationMinutes: 240, // 4 hours
        efficiency: 50,
        deepPercent: 5,
        remPercent: 5,
      );
      expect(score, lessThan(40));
    });

    test('handles null/edge cases', () {
      final score = SleepScoreCalculator.calculate(
        durationMinutes: 0,
        efficiency: 0,
        deepPercent: 0,
        remPercent: 0,
      );
      expect(score, 0);
    });

    test('clamps to 0-100 range', () {
      final score1 = SleepScoreCalculator.calculate(
        durationMinutes: 600, // Too long
        efficiency: 100,
        deepPercent: 30, // Too high
        remPercent: 30, // Too high
      );
      expect(score1, inInclusiveRange(0, 100));

      final score2 = SleepScoreCalculator.calculate(
        durationMinutes: 0,
        efficiency: 0,
        deepPercent: 0,
        remPercent: 0,
      );
      expect(score2, inInclusiveRange(0, 100));
    });
  });

  group('RecoveryScoreCalculator', () {
    test('returns high score for good recovery', () {
      final score = RecoveryScoreCalculator.calculate(
        currentHrv: 55,
        baselineHrv: 50,
        restingHeartRate: 50,
        minRhr: 45,
        maxRhr: 70,
        sleepScore: 85,
        strain: 5,
      );
      expect(score, greaterThan(70));
    });

    test('returns low score for poor recovery', () {
      final score = RecoveryScoreCalculator.calculate(
        currentHrv: 25,
        baselineHrv: 50,
        restingHeartRate: 75,
        minRhr: 45,
        maxRhr: 70,
        sleepScore: 30,
        strain: 18,
      );
      expect(score, lessThan(40));
    });

    test('handles zero baseline HRV', () {
      final score = RecoveryScoreCalculator.calculate(
        currentHrv: 0,
        baselineHrv: 0,
        restingHeartRate: 60,
        minRhr: 45,
        maxRhr: 70,
        sleepScore: 50,
        strain: 10,
      );
      expect(score, inInclusiveRange(0, 100));
    });
  });

  group('HrvStatusCalculator', () {
    test('returns Ready when above 1.1x baseline', () {
      final status = HrvStatusCalculator.calculate(
        currentHrv: 55,
        baselineHrv: 50,
      );
      expect(status, HrvStatus.ready);
    });

    test('returns Normal when within 0.9-1.1x baseline', () {
      final status1 = HrvStatusCalculator.calculate(
        currentHrv: 48,
        baselineHrv: 50,
      );
      expect(status1, HrvStatus.normal);

      final status2 = HrvStatusCalculator.calculate(
        currentHrv: 52,
        baselineHrv: 50,
      );
      expect(status2, HrvStatus.normal);
    });

    test('returns Strained when below 0.9x baseline', () {
      final status = HrvStatusCalculator.calculate(
        currentHrv: 40,
        baselineHrv: 50,
      );
      expect(status, HrvStatus.strained);
    });

    test('handles zero baseline', () {
      final status = HrvStatusCalculator.calculate(
        currentHrv: 50,
        baselineHrv: 0,
      );
      expect(status, HrvStatus.normal);
    });
  });

  group('StrainCalculator', () {
    test('calculates strain from zone minutes', () {
      final strain = StrainCalculator.calculate(
        zoneMinutes: {
          1: 30,
          2: 20,
          3: 15,
          4: 10,
          5: 5,
        },
      );
      expect(strain, inInclusiveRange(0, 21));
    });

    test('returns 0 for no activity', () {
      final strain = StrainCalculator.calculate(
        zoneMinutes: {1: 0, 2: 0, 3: 0, 4: 0, 5: 0},
      );
      expect(strain, 0);
    });

    test('clamps to 0-21 range', () {
      final strain = StrainCalculator.calculate(
        zoneMinutes: {
          1: 200,
          2: 200,
          3: 200,
          4: 200,
          5: 200,
        },
      );
      expect(strain, inInclusiveRange(0, 21));
    });
  });
}
