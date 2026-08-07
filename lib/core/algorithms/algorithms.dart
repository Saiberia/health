import '../database/app_database.dart';

/// Sleep Score Algorithm (0-100)
/// Formula: 0.3*duration_norm + 0.3*efficiency_norm + 0.2*deep_norm + 0.2*rem_norm
/// Optimal: 7-9h duration, efficiency >=85%, deep 15-25%, REM 20-25%
class SleepScoreCalculator {
  static int calculate({
    required int durationMinutes,
    required double efficiency,
    required double deepPercent,
    required double remPercent,
  }) {
    // Duration normalization (optimal 7-9 hours = 420-540 minutes)
    double durationNorm;
    if (durationMinutes < 420) {
      durationNorm = durationMinutes / 420;
    } else if (durationMinutes > 540) {
      durationNorm = 1 - ((durationMinutes - 540) / 120);
      if (durationNorm < 0) durationNorm = 0;
    } else {
      durationNorm = 1.0;
    }

    // Efficiency normalization (>=85% is optimal)
    double efficiencyNorm = efficiency / 85;
    if (efficiencyNorm > 1) efficiencyNorm = 1;

    // Deep sleep normalization (optimal 15-25%)
    double deepNorm;
    if (deepPercent < 15) {
      deepNorm = deepPercent / 15;
    } else if (deepPercent > 25) {
      deepNorm = 1 - ((deepPercent - 25) / 25);
      if (deepNorm < 0) deepNorm = 0;
    } else {
      deepNorm = 1.0;
    }

    // REM normalization (optimal 20-25%)
    double remNorm;
    if (remPercent < 20) {
      remNorm = remPercent / 20;
    } else if (remPercent > 25) {
      remNorm = 1 - ((remPercent - 25) / 25);
      if (remNorm < 0) remNorm = 0;
    } else {
      remNorm = 1.0;
    }

    // Calculate weighted score
    double score = (0.3 * durationNorm) +
        (0.3 * efficiencyNorm) +
        (0.2 * deepNorm) +
        (0.2 * remNorm);

    return (score * 100).round().clamp(0, 100);
  }
}

/// Recovery Score Algorithm (0-100)
/// Formula: 0.4*hrv_norm + 0.3*rhr_norm(inverted) + 0.2*sleep_norm + 0.1*(1-strain_norm)
class RecoveryScoreCalculator {
  static int calculate({
    required double currentHrv,
    required double baselineHrv,
    required int restingHeartRate,
    required int minRhr,
    required int maxRhr,
    required int sleepScore,
    required double strain,
  }) {
    // HRV normalization vs baseline
    double hrvRatio = currentHrv / baselineHrv;
    double hrvNorm;
    if (hrvRatio > 1.5) {
      hrvNorm = 1.0;
    } else if (hrvRatio < 0.5) {
      hrvNorm = 0;
    } else {
      hrvNorm = (hrvRatio - 0.5) / 1.0;
    }

    // RHR normalization (inverted - lower is better)
    double rhrNorm;
    if (restingHeartRate <= minRhr) {
      rhrNorm = 1.0;
    } else if (restingHeartRate >= maxRhr) {
      rhrNorm = 0;
    } else {
      rhrNorm = 1 - ((restingHeartRate - minRhr) / (maxRhr - minRhr));
    }

    // Sleep normalization (already 0-100)
    double sleepNorm = sleepScore / 100;

    // Strain normalization (0-21 scale, inverted)
    double strainNorm = strain / 21;
    double invertedStrain = 1 - strainNorm;

    // Calculate weighted score
    double score = (0.4 * hrvNorm) +
        (0.3 * rhrNorm) +
        (0.2 * sleepNorm) +
        (0.1 * invertedStrain);

    return (score * 100).round().clamp(0, 100);
  }
}

/// HRV Status vs 30-day baseline
/// Ready (>1.1x), Normal (0.9-1.1x), Strained (<0.9x)
enum HrvStatus { ready, normal, strained }

class HrvStatusCalculator {
  static HrvStatus calculate({
    required double currentHrv,
    required double baselineHrv,
  }) {
    if (baselineHrv <= 0) return HrvStatus.normal;
    
    double ratio = currentHrv / baselineHrv;
    
    if (ratio > 1.1) {
      return HrvStatus.ready;
    } else if (ratio < 0.9) {
      return HrvStatus.strained;
    } else {
      return HrvStatus.normal;
    }
  }
  
  static String getLabel(HrvStatus status) {
    switch (status) {
      case HrvStatus.ready:
        return 'Ready';
      case HrvStatus.normal:
        return 'Normal';
      case HrvStatus.strained:
        return 'Strained';
    }
  }
}

/// Strain Calculator (0-21) - TRIMP-based from heart-rate zone minutes
/// Zones: Zone1 (50-60%), Zone2 (60-70%), Zone3 (70-80%), Zone4 (80-90%), Zone5 (90-100%)
class StrainCalculator {
  static const Map<int, double> _zoneMultipliers = {
    1: 1.0,
    2: 2.0,
    3: 3.0,
    4: 4.0,
    5: 5.0,
  };

  static double calculate({
    required Map<int, int> zoneMinutes, // zone -> minutes in zone
  }) {
    double totalTrimps = 0;
    
    for (int zone = 1; zone <= 5; zone++) {
      int minutes = zoneMinutes[zone] ?? 0;
      double multiplier = _zoneMultipliers[zone] ?? 1.0;
      totalTrimps += minutes * multiplier;
    }
    
    // Normalize to 0-21 scale (typical max TRIMPs ~150 for very intense day)
    double strain = totalTrimps / 150 * 21;
    return strain.clamp(0, 21);
  }
  
  /// Calculate zones from heart rate samples
  static Map<int, int> calculateZonesFromSamples({
    required List<double> heartRates,
    required int maxHeartRate,
    required int restDurationMinutes,
  }) {
    Map<int, int> zoneMinutes = {1: 0, 2: 0, 3: 0, 4: 0, 5: 0};
    
    int maxHr = maxHeartRate;
    double zone1Upper = maxHr * 0.60;
    double zone2Upper = maxHr * 0.70;
    double zone3Upper = maxHr * 0.80;
    double zone4Upper = maxHr * 0.90;
    
    for (double hr in heartRates) {
      if (hr < zone1Upper) {
        zoneMinutes[1] = (zoneMinutes[1] ?? 0) + 1;
      } else if (hr < zone2Upper) {
        zoneMinutes[2] = (zoneMinutes[2] ?? 0) + 1;
      } else if (hr < zone3Upper) {
        zoneMinutes[3] = (zoneMinutes[3] ?? 0) + 1;
      } else if (hr < zone4Upper) {
        zoneMinutes[4] = (zoneMinutes[4] ?? 0) + 1;
      } else {
        zoneMinutes[5] = (zoneMinutes[5] ?? 0) + 1;
      }
    }
    
    // Convert from sample count to minutes (assuming 1 sample per minute average)
    // For more accuracy, use actual timestamps
    return zoneMinutes;
  }
}
