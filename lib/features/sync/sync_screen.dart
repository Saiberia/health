import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../../core/sync/sync_service.dart';
import '../../core/sync/export_import.dart';
import '../../core/database/app_database.dart';

class SyncScreen extends StatefulWidget {
  const SyncScreen({super.key});

  @override
  State<SyncScreen> createState() => _SyncScreenState();
}

class _SyncScreenState extends State<SyncScreen> {
  final SyncClient _client = SyncClient();
  bool _isDiscovering = false;
  bool _isSyncing = false;
  double _syncProgress = 0;
  String? _lastSyncTime;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Синхронизация')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Local network sync section
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Локальная сеть', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    Text('Синхронизация через Wi-Fi без интернета', style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: 16),
                    
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _isDiscovering ? null : _discoverDevices,
                            icon: _isDiscovering 
                                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                                : const Icon(Icons.search),
                            label: Text(_isDiscovering ? 'Поиск...' : 'Найти устройства'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _isSyncing ? null : _syncNow,
                            icon: _isSyncing 
                                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                                : const Icon(Icons.sync),
                            label: Text(_isSyncing ? 'Синхронизация...' : 'Синхронизировать'),
                          ),
                        ),
                      ],
                    ),
                    
                    if (_isSyncing) ...[
                      const SizedBox(height: 16),
                      LinearProgressIndicator(value: _syncProgress),
                      const SizedBox(height: 8),
                      Text('${(_syncProgress * 100).round()}%', textAlign: TextAlign.center),
                    ],
                    
                    const SizedBox(height: 16),
                    Text('Найденные устройства:', style: Theme.of(context).textTheme.titleSmall),
                    const SizedBox(height: 8),
                    if (_client.discoveredServices.isEmpty)
                      Text('Устройства не найдены', style: Theme.of(context).textTheme.bodySmall)
                    else
                      ..._client.discoveredServices.map((service) => ListTile(
                        leading: const Icon(Icons.devices),
                        title: Text(service.serviceName ?? 'Unknown'),
                        subtitle: Text('Port: ${service.port}'),
                        trailing: IconButton(
                          icon: const Icon(Icons.download),
                          onPressed: () => _pullFromDevice(service),
                        ),
                      )),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Export/Import section
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Экспорт / Импорт', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    Text('Зашифрованный файл (AES-256)', style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: 16),
                    
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _exportData,
                            icon: const Icon(Icons.upload_file),
                            label: const Text('Экспорт'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _importData,
                            icon: const Icon(Icons.download_file),
                            label: const Text('Импорт'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Last sync info
            if (_lastSyncTime != null)
              Center(
                child: Text(
                  'Последняя синхронизация: $_lastSyncTime',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _discoverDevices() async {
    setState(() => _isDiscovering = true);
    
    try {
      await _client.discoverServices(timeout: const Duration(seconds: 5));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка поиска: $e')),
        );
      }
    }
    
    setState(() => _isDiscovering = false);
  }

  Future<void> _syncNow() async {
    if (_client.discoveredServices.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Сначала найдите устройства')),
      );
      return;
    }
    
    setState(() {
      _isSyncing = true;
      _syncProgress = 0;
    });
    
    try {
      final service = _client.discoveredServices.first;
      await _pullFromDevice(service);
      
      setState(() {
        _syncProgress = 1.0;
        _lastSyncTime = 'Только что';
      });
      
      await Future.delayed(const Duration(milliseconds: 500));
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Синхронизация завершена')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка синхронизации: $e')),
        );
      }
    }
    
    setState(() {
      _isSyncing = false;
      _syncProgress = 0;
    });
  }

  Future<void> _pullFromDevice(dynamic service) async {
    // Simulated sync progress
    for (int i = 1; i <= 10; i++) {
      await Future.delayed(const Duration(milliseconds: 200));
      setState(() => _syncProgress = i / 10);
    }
    
    final data = await _client.fetchData(
      host: service.host?.host ?? 'localhost',
      port: service.port,
    );
    
    if (data != null) {
      final db = AppDatabase();
      await EncryptedExportImport._applyImportData(db, data);
    }
  }

  Future<void> _exportData() async {
    try {
      final db = AppDatabase();
      final file = await EncryptedExportImport.exportData(db: db);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Экспорт сохранён: ${file.path}')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка экспорта: $e')),
        );
      }
    }
  }

  Future<void> _importData() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['enc'],
      );
      
      if (result != null && result.files.single.path != null) {
        final db = AppDatabase();
        final file = File(result.files.single.path!);
        final success = await EncryptedExportImport.importData(db: db, file: file);
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(success ? 'Импорт успешен' : 'Ошибка импорта')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка импорта: $e')),
        );
      }
    }
  }
}
