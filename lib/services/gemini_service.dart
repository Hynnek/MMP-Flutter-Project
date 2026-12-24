import 'dart:convert';

import 'package:bungkus_lagi/models/food.dart';
import 'package:http/http.dart' as http;

class GeminiService {
  GeminiService({
    http.Client? client,
    String? apiKey,
    this.model = 'gemini-3.5-flash-lite',
  })  : _client = client ?? http.Client(),
        _apiKey = apiKey ?? const String.fromEnvironment('GEMINI_API_KEY');

  final http.Client _client;
  final String _apiKey;
  final String model;

  bool get hasApiKey => _apiKey.trim().isNotEmpty;

  Future<String> getStorageAndSafetyTips(Food food) {
    final prompt = '''
Kamu adalah asisten keamanan pangan ramah di aplikasi BungkusLagi (aplikasi berbagi makanan berlebih di Indonesia).
Berikan jawaban singkat, praktis, dalam Bahasa Indonesia menggunakan bullet points (maksimal 5 poin) untuk makanan berikut:
- Nama makanan: ${food.title}
- Kategori: ${food.category}
- Penjual/Donatur: ${food.sellerName}
- Batas ambil: pukul ${food.pickupDeadline}
- Deskripsi: ${food.description.isEmpty ? '-' : food.description}

Sertakan:
1. Cara penyimpanan yang aman agar tetap segar.
2. Tips memanaskan ulang / penyajian.
3. Tanda makanan sudah tidak layak dikonsumsi.
4. Ide olahan cepat jika tidak langsung habis.
''';
    return generateText(prompt);
  }

  Future<String> askFoodAssistant(
    String userQuestion, {
    List<String> availableFoods = const [],
  }) {
    final contextInfo = availableFoods.isEmpty
        ? ''
        : '\nMakanan tersedia saat ini di sekitar pengguna: ${availableFoods.take(5).join(', ')}.';
    final prompt = '''
Kamu adalah asisten AI aplikasi BungkusLagi yang membantu mengurangi food waste di Indonesia.
Jawab pertanyaan pengguna secara ramah, ringkas, dan praktis dalam Bahasa Indonesia.$contextInfo

Pertanyaan: $userQuestion
''';
    return generateText(prompt);
  }

  Future<String> generateText(String prompt) async {
    if (!hasApiKey) {
      throw Exception(
        'GEMINI_API_KEY belum diset. Jalankan aplikasi dengan:\n'
        'flutter run --dart-define=GEMINI_API_KEY=API_KEY_ANDA',
      );
    }

    final uri = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent?key=$_apiKey',
    );

    final response = await _client.post(
      uri,
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode({
        'contents': [
          {
            'parts': [
              {'text': prompt},
            ],
          },
        ],
        'generationConfig': {
          'temperature': 0.7,
          'maxOutputTokens': 600,
        },
      }),
    );

    if (response.statusCode != 200) {
      String message = 'Gagal menghubungi Gemini API (${response.statusCode}).';
      try {
        final decoded = jsonDecode(response.body) as Map<String, dynamic>;
        final errorMsg = (decoded['error'] as Map<String, dynamic>?)?['message'];
        if (errorMsg is String && errorMsg.isNotEmpty) {
          message = errorMsg;
        }
      } catch (_) {}
      throw Exception(message);
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final candidates = decoded['candidates'] as List?;
    if (candidates == null || candidates.isEmpty) {
      throw Exception('Gemini tidak memberikan respons.');
    }

    final firstCandidate = candidates.first as Map<String, dynamic>;
    final content = firstCandidate['content'] as Map<String, dynamic>?;
    final parts = content?['parts'] as List?;
    final text = parts
            ?.whereType<Map<String, dynamic>>()
            .map((part) => part['text']?.toString() ?? '')
            .join('\n')
            .trim() ??
        '';

    if (text.isEmpty) {
      throw Exception('Respons Gemini kosong.');
    }
    return text;
  }
}
