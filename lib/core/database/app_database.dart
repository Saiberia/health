import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

enum SleepStage { awake, rem, light, deep }

class SleepSessions extends Table {
  TextColumn get id => text()();
  DateTimeColumn get date => dateTime()();
  IntColumn get startTime => integer()(); // milliseconds since epoch
  IntColumn get endTime => integer()();
  IntColumn get durationMinutes => integer().nullable()();
  RealColumn get efficiency => real().nullable()(); // 0-100
  RealColumn get deepPercent => real().nullable()(); // 0-100
  RealColumn get remPercent => real().nullable()(); // 0-100
  IntColumn get sleepScore => integer().nullable()(); // 0-100
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class SleepStages extends Table {
  TextColumn get id => text()();
  TextColumn get sessionId => text().references(SleepSessions, #id)();
  IntColumn get startTime => integer()(); // milliseconds
  IntColumn get endTime => integer()();
  IntColumn get stage => integer()(); // 0=awake, 1=rem, 2=light, 3=deep
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class HeartRateSamples extends Table {
  TextColumn get id => text()();
  IntColumn get timestamp => integer()(); // milliseconds
  RealColumn get heartRate => real()(); // bpm
  RealColumn get intensity => real().nullable()(); // 0-1
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class HrvSamples extends Table {
  TextColumn get id => text()();
  IntColumn get timestamp => integer()(); // milliseconds
  RealColumn get hrvRmssd => real()(); // ms
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class StepsDaily extends Table {
  TextColumn get id => text()();
  DateTimeColumn get date => dateTime()();
  IntColumn get steps => integer()();
  IntColumn get goal => integer().withDefault(const Constant(10000))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class Workouts extends Table {
  TextColumn get id => text()();
  TextColumn get type => text()(); // running, cycling, strength, etc.
  IntColumn get startTime => integer()(); // milliseconds
  IntColumn get endTime => integer()();
  IntColumn get durationSeconds => integer()();
  RealColumn get calories => real()();
  RealColumn get avgHeartRate => real().nullable()();
  RealColumn get maxHeartRate => real().nullable()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class DailyMetrics extends Table {
  TextColumn get id => text()();
  DateTimeColumn get date => dateTime()();
  RealColumn get restingHeartRate => real().nullable()(); // bpm
  RealColumn get avgHrv => real().nullable()(); // ms
  IntColumn get sleepScore => integer().nullable()(); // 0-100
  IntColumn get recoveryScore => integer().nullable()(); // 0-100
  RealColumn get strain => real().nullable()(); // 0-21
  IntColumn get steps => integer().nullable()();
  RealColumn get calories => real().nullable()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class SyncMetadata extends Table {
  TextColumn get key => text()(); // e.g., 'last_sync_timestamp'
  TextColumn get value => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {key};
}

@DriftDatabase(tables: [
  SleepSessions,
  SleepStages,
  HeartRateSamples,
  HrvSamples,
  StepsDaily,
  Workouts,
  DailyMetrics,
  SyncMetadata,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
      },
      onUpgrade: (Migrator m, int from, int to) async {
        // Handle future migrations
      },
    );
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'healthpulse.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
