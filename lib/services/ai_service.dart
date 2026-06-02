import 'dart:io';
import 'ilm_ai_gateway.dart';

class AiService {
  Future<String> analyzeFood(File image) async {
    try {
      final imageBytes = await image.readAsBytes();
      final text = await IlmAiGateway.generate(
        prompt:
            "Sen professional sport diyetologisan. Bu rasmdagi taomni tahlil qil. Javobni O'zbek tilida ber. Quyidagi formatda yoz:\n1. Taom nomi\n2. Taxminiy kaloriya (kkal)\n3. Makronutrientlar (Oqsil, Yog', Uglevod)\n4. Sportchi uchun foydasi yoki zarari haqida qisqa xulosa.",
        media: [GatewayMedia('image/jpeg', imageBytes)],
        temperature: 0.2,
      );
      return text.isEmpty ? "Tahlil natijasi bo'sh keldi." : text;
    } on GatewayException catch (e) {
      return "Xatolik: ${e.message}";
    } catch (e) {
      return "Xatolik: AI xizmatida xatolik yuz berdi.";
    }
  }

  Future<String> analyzeVideo(File videoFile) async {
    try {
      final videoBytes = await videoFile.readAsBytes();
      final text = await IlmAiGateway.generate(
        prompt:
            "Sen professional sport murabbiysisan. Senga sportchi mashq jarayonini yubordi. Ushbu video asosida sportchiga texnika bo'yicha qisqa maslahat ber. Javobni O'zbek tilida yoz.",
        media: [GatewayMedia('video/mp4', videoBytes)],
        temperature: 0.3,
      );
      return text.isEmpty ? "Tahlil natijasi bo'sh." : text;
    } on GatewayException catch (e) {
      return "Xatolik: ${e.message}";
    } catch (e) {
      return "Xatolik: Video tahlilida muammo bo'ldi.";
    }
  }
}
