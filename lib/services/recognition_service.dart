import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

class RecognisedFood {
  final String label;
  final List<String> candidates;
  final double grams, gramsLow, gramsHigh, confidence;
  const RecognisedFood({
    required this.label,
    this.candidates = const [],
    required this.grams,
    required this.gramsLow,
    required this.gramsHigh,
    required this.confidence,
  });

  factory RecognisedFood.fromJson(Map<String, dynamic> j) {
    final g = (j['grams'] as num).toDouble();
    if (g <= 0) throw const FormatException('Portion must be above 0');
    return RecognisedFood(
      label: j['label'] as String,
      candidates: [for (final c in j['candidates'] as List? ?? const []) '$c'],
      grams: g,
      gramsLow: (j['grams_low'] as num?)?.toDouble() ?? g,
      gramsHigh: (j['grams_high'] as num?)?.toDouble() ?? g,
      confidence: (j['confidence'] as num).toDouble().clamp(0, 1).toDouble(),
    );
  }

  /// 3 high, 2 medium, 1 low. Starting points, to be tuned on real photos.
  int get level => confidence >= 0.8 ? 3 : (confidence >= 0.5 ? 2 : 1);
}

class RecognitionException implements Exception {
  final String message;
  const RecognitionException(this.message);
}

/// Finds foods and portions in a photo. It never returns nutrition: the app
/// calculates that from its own food list.
abstract class FoodRecognitionService {
  bool get isConfigured;
  Future<List<RecognisedFood>> recognise(Uint8List jpeg, String draftId);

  factory FoodRecognitionService.fromEnvironment() =>
      HttpRecognitionService(const String.fromEnvironment('FOOD_API_URL'));
}

class HttpRecognitionService implements FoodRecognitionService {
  final String baseUrl;
  final http.Client _client;
  HttpRecognitionService(this.baseUrl, [http.Client? client]) : _client = client ?? http.Client();

  @override
  bool get isConfigured => baseUrl.startsWith('https://');

  @override
  Future<List<RecognisedFood>> recognise(Uint8List jpeg, String draftId) async {
    if (!isConfigured) throw const RecognitionException('Photo recognition is not set up yet.');
    final req = http.MultipartRequest('POST', Uri.parse('$baseUrl/v1/food-recognition'))
      ..headers['Idempotency-Key'] = draftId
      ..fields['locale'] = 'en-IN'
      ..files.add(
        http.MultipartFile.fromBytes('image', stripJpegMetadata(jpeg), filename: 'meal.jpg'),
      );
    final http.Response res;
    try {
      res = await http.Response.fromStream(
        await _client.send(req).timeout(const Duration(seconds: 40)),
      );
    } catch (_) {
      throw const RecognitionException('Could not reach the service. Check your connection.');
    }
    if (res.statusCode != 200) {
      throw RecognitionException(switch (res.statusCode) {
        413 => 'That photo is too large. Try another one.',
        429 => 'Too many photos right now. Try again in a few minutes.',
        _ => 'The photo could not be read. Try again later.',
      });
    }
    try {
      final items = (jsonDecode(utf8.decode(res.bodyBytes)) as Map)['items'] as List;
      return [for (final i in items) RecognisedFood.fromJson(i as Map<String, dynamic>)];
    } catch (_) {
      throw const RecognitionException('The service sent a reply the app could not read.');
    }
  }
}

/// Removes EXIF, including location, and other metadata from a JPEG.
Uint8List stripJpegMetadata(Uint8List b) {
  if (b.length < 4 || b[0] != 0xFF || b[1] != 0xD8) return b;
  final out = BytesBuilder()..add([0xFF, 0xD8]);
  var i = 2;
  while (i + 4 <= b.length && b[i] == 0xFF) {
    final marker = b[i + 1];
    if (marker == 0xDA) break; // image data starts here
    final end = i + 2 + (b[i + 2] << 8 | b[i + 3]);
    if (end > b.length) return b;
    final metadata = marker >= 0xE1 && marker <= 0xEF && marker != 0xEE || marker == 0xFE;
    if (!metadata) out.add(Uint8List.sublistView(b, i, end));
    i = end;
  }
  out.add(Uint8List.sublistView(b, i));
  return out.toBytes();
}
