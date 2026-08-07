import 'dart:convert';
import 'package:http/http.dart' as http;

/// AI Coach Service - BYOK (Bring Your Own Key)
/// Sends only aggregated daily metrics to OpenAI-compatible API
class AiCoachService {
  String? _apiKey;
  String _baseUrl = 'https://api.openai.com/v1';

  bool get hasApiKey => _apiKey != null && _apiKey!.isNotEmpty;

  void setApiKey(String? key) {
    _apiKey = key;
  }

  void setBaseUrl(String url) {
    _baseUrl = url;
  }

  /// Get coaching advice based on aggregated daily metrics
  Future<String?> getCoachingAdvice({
    required int sleepScore,
    required int recoveryScore,
    required double restingHeartRate,
    required double avgHrv,
    required double strain,
    required int steps,
    required String language,
  }) async {
    if (!hasApiKey) return null;

    final prompt = _buildPrompt(
      sleepScore: sleepScore,
      recoveryScore: recoveryScore,
      restingHeartRate: restingHeartRate,
      avgHrv: avgHrv,
      strain: strain,
      steps: steps,
      language: language,
    );

    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/chat/completions'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
        body: jsonEncode({
          'model': 'gpt-3.5-turbo',
          'messages': [
            {
              'role': 'system',
              'content': 'You are a health and fitness coach. Provide brief, actionable advice based on the user\'s health metrics. Keep responses under 100 words. Focus on recovery, sleep, and training recommendations.',
            },
            {'role': 'user', 'content': prompt},
          ],
          'max_tokens': 150,
          'temperature': 0.7,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['choices']?[0]?['message']?['content'];
      } else {
        print('AI API error: ${response.statusCode}');
      }
    } catch (e) {
      print('AI service error: $e');
    }

    return null;
  }

  String _buildPrompt({
    required int sleepScore,
    required int recoveryScore,
    required double restingHeartRate,
    required double avgHrv,
    required double strain,
    required int steps,
    required String language,
  }) {
    String sleepStatus;
    if (sleepScore >= 80) {
      sleepStatus = 'excellent';
    } else if (sleepScore >= 60) {
      sleepStatus = 'good';
    } else if (sleepScore >= 40) {
      sleepStatus = 'fair';
    } else {
      sleepStatus = 'poor';
    }

    String recoveryStatus;
    if (recoveryScore >= 80) {
      recoveryStatus = 'excellent';
    } else if (recoveryScore >= 60) {
      recoveryStatus = 'good';
    } else if (recoveryScore >= 40) {
      recoveryStatus = 'fair';
    } else {
      recoveryStatus = 'poor';
    }

    String strainLevel;
    if (strain >= 14) {
      strainLevel = 'very high';
    } else if (strain >= 10) {
      strainLevel = 'high';
    } else if (strain >= 5) {
      strainLevel = 'moderate';
    } else {
      strainLevel = 'low';
    }

    return '''
My health metrics for today:
- Sleep Score: $sleepScore/100 ($sleepStatus)
- Recovery Score: $recoveryScore/100 ($recoveryStatus)
- Resting Heart Rate: ${restingHeartRate.round()} bpm
- Average HRV: ${avgHrv.round()} ms
- Strain: ${strain.toStringAsFixed(1)}/21 ($strainLevel)
- Steps: $steps

Provide personalized recommendations for today's training and recovery in $language.
''';
  }

  /// Test API key validity
  Future<bool> testApiKey() async {
    if (!hasApiKey) return false;

    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/models'),
        headers: {
          'Authorization': 'Bearer $_apiKey',
        },
      );

      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}
