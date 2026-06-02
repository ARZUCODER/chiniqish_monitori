import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class GatewayMedia {
  final String mime;
  final List<int> bytes;
  GatewayMedia(this.mime, this.bytes);
}

class GatewayException implements Exception {
  final String message;
  GatewayException(this.message);
  @override
  String toString() => message;
}

class IlmAiGateway {
  static const String _appId = 'chiniqish';
  static const String _appSecret =
      '74efaa6e26482488de512631a93f41fc58ffc173dba4688c57f87134dbf93225';
  static const String _url =
      'https://core.arzucoder.uz/api/v1/gateway/generate';

  static Future<String> _deviceId() async {
    final prefs = await SharedPreferences.getInstance();
    var id = prefs.getString('ilmai_device_id');
    if (id == null || id.isEmpty) {
      final r = Random.secure();
      id = List.generate(
        16,
        (_) => r.nextInt(256).toRadixString(16).padLeft(2, '0'),
      ).join();
      await prefs.setString('ilmai_device_id', id);
    }
    return id;
  }

  static Future<String> generate({
    required String prompt,
    String model = 'flash',
    String? system,
    List<GatewayMedia> media = const [],
    double temperature = 0.4,
  }) async {
    final deviceId = await _deviceId();
    final payload = <String, dynamic>{
      'device_id': deviceId,
      'model': model,
      'prompt': prompt,
      'temperature': temperature,
    };
    if (system != null && system.isNotEmpty) payload['system'] = system;
    if (media.isNotEmpty) {
      payload['media'] = media
          .map((m) => {'mime': m.mime, 'data': base64Encode(m.bytes)})
          .toList();
    }

    final body = jsonEncode(payload);
    final ts = (DateTime.now().millisecondsSinceEpoch ~/ 1000).toString();
    final mac = Hmac(sha256, utf8.encode(_appSecret));
    final sig = mac.convert(utf8.encode('$_appId\n$ts\n$body')).toString();

    final resp = await http
        .post(
          Uri.parse(_url),
          headers: {
            'Content-Type': 'application/json',
            'X-App-Id': _appId,
            'X-Timestamp': ts,
            'X-Signature': sig,
          },
          body: body,
        )
        .timeout(const Duration(seconds: 90));

    if (resp.statusCode == 200) {
      final data = jsonDecode(utf8.decode(resp.bodyBytes)) as Map<String, dynamic>;
      return (data['text'] as String?) ?? '';
    }
    if (resp.statusCode == 429) {
      throw GatewayException(
        "AI xizmatining limitiga yetdingiz yoki so'rovlar juda tez. Birozdan so'ng urinib ko'ring.",
      );
    }
    if (resp.statusCode == 401) {
      throw GatewayException("Avtorizatsiya xatosi. Iltimos ilovani yangilang.");
    }
    throw GatewayException(
      "AI xizmatida vaqtincha xatolik yuz berdi. Birozdan so'ng urinib ko'ring.",
    );
  }
}
