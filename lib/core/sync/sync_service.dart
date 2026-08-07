import 'dart:convert';
import 'dart:io';

import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;
import 'package:shelf_router/shelf_router.dart';
import 'package:nsd/nsd.dart';
import 'package:crypto/crypto.dart';
import '../database/app_database.dart';

class SyncServer {
  final AppDatabase db;
  HttpServer? _server;
  NsdServiceInfo? _serviceInfo;
  bool get isRunning => _server != null;
  int get port => _server?.port ?? 0;

  SyncServer(this.db);

  Future<void> start({int port = 0}) async {
    if (isRunning) return;

    final router = Router();
    
    // GET /v1/since?timestamp=... - Get all data updated since timestamp
    router.get('/v1/since', (Request request) async {
      final timestampParam = request.url.queryParameters['timestamp'];
      final timestamp = timestampParam != null 
          ? DateTime.fromMillisecondsSinceEpoch(int.parse(timestampParam))
          : DateTime(2000);

      final data = await _getChangedDataSince(timestamp);
      
      return Response.ok(
        jsonEncode(data),
        headers: {'Content-Type': 'application/json'},
      );
    });

    // POST /v1/sync - Receive sync data from another device
    router.post('/v1/sync', (Request request) async {
      try {
        final body = await request.readAsString();
        final data = jsonDecode(body) as Map<String, dynamic>;
        
        await _applySyncData(data);
        
        return Response.ok(jsonEncode({'status': 'success'}));
      } catch (e) {
        return Response.internalServerError(body: e.toString());
      }
    });

    // GET /v1/info - Server info
    router.get('/v1/info', (Request request) async {
      return Response.ok(
        jsonEncode({
          'name': 'HealthPulse Sync',
          'version': '1.0',
          'platform': Platform.operatingSystem,
        }),
        headers: {'Content-Type': 'application/json'},
      );
    });

    final handler = const Pipeline()
        .addMiddleware(logRequests())
        .addHandler(router.call);

    _server = await shelf_io.serve(handler, InternetAddress.anyIPv4, port);
    
    // Register mDNS service for discovery
    await _registerMdns();
    
    print('Sync server started on port ${_server!.port}');
  }

  Future<void> stop() async {
    if (_server != null) {
      await _server!.close();
      _server = null;
    }
    
    if (_serviceInfo != null) {
      await Nsd().unregisterService(_serviceInfo!);
      _serviceInfo = null;
    }
  }

  Future<void> _registerMdns() async {
    try {
      _serviceInfo = NsdServiceInfo(
        serviceName: 'HealthPulse-Sync-${DateTime.now().millisecondsSinceEpoch}',
        serviceType: '_healthpulse._tcp.',
        port: _server!.port,
      );
      
      await Nsd().registerService(_serviceInfo!);
    } catch (e) {
      print('mDNS registration failed: $e');
    }
  }

  Future<Map<String, dynamic>> _getChangedDataSince(DateTime timestamp) async {
    final ts = timestamp.millisecondsSinceEpoch;
    
    // Get all changed records since timestamp
    final sleepSessions = await db.select(db.sleepSessions)
        .where((t) => t.updatedAt.isBiggerThanValue(timestamp))
        .get();
    
    final sleepStages = await db.select(db.sleepStages)
        .where((t) => t.updatedAt.isBiggerThanValue(timestamp))
        .get();
    
    final heartRateSamples = await db.select(db.heartRateSamples)
        .where((t) => t.updatedAt.isBiggerThanValue(timestamp))
        .get();
    
    final hrvSamples = await db.select(db.hrvSamples)
        .where((t) => t.updatedAt.isBiggerThanValue(timestamp))
        .get();
    
    final stepsDaily = await db.select(db.stepsDaily)
        .where((t) => t.updatedAt.isBiggerThanValue(timestamp))
        .get();
    
    final workouts = await db.select(db.workouts)
        .where((t) => t.updatedAt.isBiggerThanValue(timestamp))
        .get();
    
    final dailyMetrics = await db.select(db.dailyMetrics)
        .where((t) => t.updatedAt.isBiggerThanValue(timestamp))
        .get();

    return {
      'timestamp': DateTime.now().millisecondsSinceEpoch,
      'sleepSessions': sleepSessions.map((s) => s.toData()).toList(),
      'sleepStages': sleepStages.map((s) => s.toData()).toList(),
      'heartRateSamples': heartRateSamples.map((h) => h.toData()).toList(),
      'hrvSamples': hrvSamples.map((h) => h.toData()).toList(),
      'stepsDaily': stepsDaily.map((s) => s.toData()).toList(),
      'workouts': workouts.map((w) => w.toData()).toList(),
      'dailyMetrics': dailyMetrics.map((d) => d.toData()).toList(),
    };
  }

  Future<void> _applySyncData(Map<String, dynamic> data) async {
    await db.transaction(() async {
      // Apply sleep sessions (last-write-wins by UUID)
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

/// Sync Client for discovering and connecting to sync servers
class SyncClient {
  List<NsdServiceInfo> _discoveredServices = [];
  
  List<NsdServiceInfo> get discoveredServices => _discoveredServices;

  Future<void> discoverServices({Duration timeout = const Duration(seconds: 5)}) async {
    _discoveredServices.clear();
    
    final nsd = Nsd();
    final completer = Completer<void>();
    var discoveryTimeout = false;
    
    // Set timeout
    Future.delayed(timeout, () {
      discoveryTimeout = true;
      nsd.stopServiceDiscovery();
      if (!completer.isCompleted) completer.complete();
    });

    await nsd.discoverServices('_healthpulse._tcp.', (result) {
      if (result is NsdDiscoveryResult) {
        for (var service in result.services) {
          _discoveredServices.add(service);
        }
      }
      
      if (discoveryTimeout && !completer.isCompleted) {
        completer.complete();
      }
    });

    if (!completer.isCompleted) {
      completer.complete();
    }
    
    await completer.future;
  }

  Future<Map<String, dynamic>?> fetchData({
    required String host,
    required int port,
    DateTime? lastSyncTimestamp,
  }) async {
    try {
      final uri = Uri.http('$host:$port', '/v1/since', {
        if (lastSyncTimestamp != null)
          'timestamp': lastSyncTimestamp.millisecondsSinceEpoch.toString(),
      });

      final response = await HttpClient().getUrl(uri);
      final httpResponse = await response.close();
      
      if (httpResponse.statusCode == 200) {
        final body = await httpResponse.transform(utf8.decoder).join();
        return jsonDecode(body) as Map<String, dynamic>;
      }
    } catch (e) {
      print('Sync client error: $e');
    }
    
    return null;
  }

  Future<bool> pushData({
    required String host,
    required int port,
    required Map<String, dynamic> data,
  }) async {
    try {
      final uri = Uri.http('$host:$port', '/v1/sync');
      final request = await HttpClient().postUrl(uri);
      request.headers.set('Content-Type', 'application/json');
      request.write(jsonEncode(data));
      
      final response = await request.close();
      return response.statusCode == 200;
    } catch (e) {
      print('Sync push error: $e');
      return false;
    }
  }
}
