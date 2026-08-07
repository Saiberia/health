import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:path_provider/path_provider.dart';
import '../database/app_database.dart';

/// Export/Import encrypted JSON files for sync fallback
class EncryptedExportImport {
  static const String _passphraseKey = 'healthpulse_export_key_v1';

  /// Generate a key from passphrase using SHA-256
  static Key _deriveKey(String passphrase) {
    final bytes = utf8.encode(passphrase);
    final hash = sha256.convert(bytes);
    return Key(hash.bytes);
  }

  /// Export all data to an AES-256 encrypted JSON file
  static Future<File> exportData({
    required AppDatabase db,
    String? passphrase,
  }) async {
    // Gather all data
    final sleepSessions = await db.select(db.sleepSessions).get();
    final sleepStages = await db.select(db.sleepStages).get();
    final heartRateSamples = await db.select(db.heartRateSamples).get();
    final hrvSamples = await db.select(db.hrvSamples).get();
    final stepsDaily = await db.select(db.stepsDaily).get();
    final workouts = await db.select(db.workouts).get();
    final dailyMetrics = await db.select(db.dailyMetrics).get();

    final data = {
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'sleepSessions': sleepSessions.map((s) => s.toData()).toList(),
      'sleepStages': sleepStages.map((s) => s.toData()).toList(),
      'heartRateSamples': heartRateSamples.map((h) => h.toData()).toList(),
      'hrvSamples': hrvSamples.map((h) => h.toData()).toList(),
      'stepsDaily': stepsDaily.map((s) => s.toData()).toList(),
      'workouts': workouts.map((w) => w.toData()).toList(),
      'dailyMetrics': dailyMetrics.map((d) => d.toData()).toList(),
    };

    final jsonString = jsonEncode(data);
    
    // Encrypt with AES-256
    final key = _deriveKey(passphrase ?? _passphraseKey);
    final iv = IV.fromLength(16); // Random IV
    final encrypter = encrypt.Encrypter(encrypt.AES(key));
    final encrypted = encrypter.encrypt(jsonString, iv: iv);

    // Save to file
    final directory = await getApplicationDocumentsDirectory();
    final timestamp = DateTime.now().toIso8601String().replaceAll(':', '-');
    final file = File('${directory.path}/healthpulse_export_$timestamp.enc');
    
    // Write IV + encrypted data
    final bytes = iv.bytes + encrypted.bytes;
    await file.writeAsBytes(bytes);

    return file;
  }

  /// Import data from an AES-256 encrypted JSON file
  static Future<bool> importData({
    required AppDatabase db,
    required File file,
    String? passphrase,
  }) async {
    try {
      final bytes = await file.readAsBytes();
      
      if (bytes.length < 16) {
        throw Exception('Invalid file format');
      }

      // Extract IV and encrypted data
      final iv = IV(bytes.sublist(0, 16));
      final encryptedData = bytes.sublist(16);

      // Decrypt
      final key = _deriveKey(passphrase ?? _passphraseKey);
      final encrypter = encrypt.Encrypter(encrypt.AES(key));
      final decrypted = encrypter.decrypt(encrypted.Encrypted(encryptedData), iv: iv);

      // Parse JSON
      final data = jsonDecode(decrypted) as Map<String, dynamic>;

      // Apply to database
      await _applyImportData(db, data);
      
      return true;
    } catch (e) {
      print('Import error: $e');
      return false;
    }
  }

  static Future<void> _applyImportData(AppDatabase db, Map<String, dynamic> data) async {
    await db.transaction(() async {
      // Apply sleep sessions
      if (data['sleepSessions'] != null) {
        for (var sessionData in data['sleepSessions']) {
          final session = SleepSessionsCompanion.fromJson(sessionData);
          await db.into(db.sleepSessions).insert(
            session,
            mode: InsertMode.insertOrReplace,
          );
        }
      }

      // Apply sleep stages
      if (data['sleepStages'] != null) {
        for (var stageData in data['sleepStages']) {
          final stage = SleepStagesCompanion.fromJson(stageData);
          await db.into(db.sleepStages).insert(
            stage,
            mode: InsertMode.insertOrReplace,
          );
        }
      }

      // Apply heart rate samples
      if (data['heartRateSamples'] != null) {
        for (var hrData in data['heartRateSamples']) {
          final hr = HeartRateSamplesCompanion.fromJson(hrData);
          await db.into(db.heartRateSamples).insert(
            hr,
            mode: InsertMode.insertOrReplace,
          );
        }
      }

      // Apply HRV samples
      if (data['hrvSamples'] != null) {
        for (var hrvData in data['hrvSamples']) {
          final hrv = HrvSamplesCompanion.fromJson(hrvData);
          await db.into(db.hrvSamples).insert(
            hrv,
            mode: InsertMode.insertOrReplace,
          );
        }
      }

      // Apply steps
      if (data['stepsDaily'] != null) {
        for (var stepsData in data['stepsDaily']) {
          final steps = StepsDailyCompanion.fromJson(stepsData);
          await db.into(db.stepsDaily).insert(
            steps,
            mode: InsertMode.insertOrReplace,
          );
        }
      }

      // Apply workouts
      if (data['workouts'] != null) {
        for (var workoutData in data['workouts']) {
          final workout = WorkoutsCompanion.fromJson(workoutData);
          await db.into(db.workouts).insert(
            workout,
            mode: InsertMode.insertOrReplace,
          );
        }
      }

      // Apply daily metrics
      if (data['dailyMetrics'] != null) {
        for (var metricData in data['dailyMetrics']) {
          final metric = DailyMetricsCompanion.fromJson(metricData);
          await db.into(db.dailyMetrics).insert(
            metric,
            mode: InsertMode.insertOrReplace,
          );
        }
      }
    });
  }
}
