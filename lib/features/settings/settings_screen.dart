import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _isDarkMode = false;
  String _language = 'ru';
  int _stepsGoal = 10000;
  String? _aiApiKey;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Настройки')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Health Connect permissions (Android only)
          Card(
            child: ListTile(
              leading: const Icon(Icons.health_and_safety),
              title: const Text('Health Connect'),
              subtitle: const Text('Разрешения на доступ к данным о здоровье'),
              trailing: ElevatedButton(
                onPressed: () async {
                  // Request permissions
                },
                child: const Text('Разрешить'),
              ),
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Appearance
          Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text('Внешний вид', style: Theme.of(context).textTheme.titleMedium),
                ),
                SwitchListTile(
                  leading: const Icon(Icons.dark_mode),
                  title: const Text('Тёмная тема'),
                  subtitle: const Text('Использовать тёмную тему оформления'),
                  value: _isDarkMode,
                  onChanged: (value) => setState(() => _isDarkMode = value),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Language
          Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text('Язык / Language', style: Theme.of(context).textTheme.titleMedium),
                ),
                ListTile(
                  leading: const Icon(Icons.language),
                  title: const Text('Русский'),
                  trailing: Radio<String>(
                    value: 'ru',
                    groupValue: _language,
                    onChanged: (value) => setState(() => _language = value!),
                  ),
                ),
                ListTile(
                  title: const Text('English'),
                  trailing: Radio<String>(
                    value: 'en',
                    groupValue: _language,
                    onChanged: (value) => setState(() => _language = value!),
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Goals
          Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text('Цели', style: Theme.of(context).textTheme.titleMedium),
                ),
                ListTile(
                  leading: const Icon(Icons.directions_walk),
                  title: const Text('Цель по шагам'),
                  subtitle: Text('$_stepsGoal шагов в день'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove),
                        onPressed: () => setState(() => _stepsGoal = (_stepsGoal - 1000).clamp(1000, 50000)),
                      ),
                      IconButton(
                        icon: const Icon(Icons.add),
                        onPressed: () => setState(() => _stepsGoal = (_stepsGoal + 1000).clamp(1000, 50000)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 16),
          
          // AI Coach
          Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text('AI Коуч', style: Theme.of(context).textTheme.titleMedium),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Text('Ваш ключ API для получения персональных рекомендаций. Данные никогда не покидают устройство, кроме агрегированных метрик.', style: TextStyle(fontSize: 12)),
                ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: TextField(
                    decoration: InputDecoration(
                      labelText: 'OpenAI API Key',
                      hintText: 'sk-...',
                      border: const OutlineInputBorder(),
                      suffixIcon: _aiApiKey != null 
                          ? const Icon(Icons.check, color: Colors.green)
                          : null,
                    ),
                    obscureText: true,
                    onChanged: (value) => setState(() => _aiApiKey = value.isEmpty ? null : value),
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 16),
          
          // About
          Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text('О приложении', style: Theme.of(context).textTheme.titleMedium),
                ),
                const ListTile(
                  leading: Icon(Icons.info_outline),
                  title: Text('HealthPulse'),
                  subtitle: Text('Версия 1.0.0'),
                ),
                ListTile(
                  leading: const Icon(Icons.privacy_tip),
                  title: const Text('Политика конфиденциальности'),
                  onTap: () => _showPrivacyDialog(context),
                ),
                ListTile(
                  leading: const Icon(Icons.code),
                  title: const Text('Исходный код (GitHub)'),
                  onTap: () {},
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  void _showPrivacyDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Политика конфиденциальности'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('• Все данные хранятся только на вашем устройстве'),
              const SizedBox(height: 8),
              const Text('• Нет облачной синхронизации по умолчанию'),
              const SizedBox(height: 8),
              const Text('• Локальная синхронизация через Wi-Fi не использует интернет'),
              const SizedBox(height: 8),
              const Text('• Экспорт файлов зашифрован AES-256'),
              const SizedBox(height: 8),
              const Text('• AI коуч получает только агрегированные дневные метрики'),
              const SizedBox(height: 8),
              const Text('• Нет аналитики или отслеживания'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}
