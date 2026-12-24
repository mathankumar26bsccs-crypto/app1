import 'package:flutter/foundation.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class OcrResult {
  const OcrResult({
    required this.text,
    required this.available,
    this.errorMessage,
    this.blockCount = 0,
  });

  final String text;
  final bool available;
  final String? errorMessage;
  final int blockCount;

  bool get hasReadableText => text.trim().length >= 8;

  factory OcrResult.unavailable(String reason) =>
      OcrResult(text: '', available: false, errorMessage: reason);
}

/// On-device OCR service backed by Google ML Kit (Latin script) on Android/iOS.
/// Gracefully reports unavailability on unsupported platforms without inventing text.
class OcrService {
  TextRecognizer? _recognizer;

  bool get isSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  Future<OcrResult> extractTextFromPath(String imagePath) async {
    if (!isSupported) {
      return OcrResult.unavailable(
        'On-device OCR is available on Android and iOS devices. Use manual entry on this platform.',
      );
    }

    try {
      _recognizer ??= TextRecognizer(script: TextRecognitionScript.latin);
      final inputImage = InputImage.fromFilePath(imagePath);
      final recognized = await _recognizer!.processImage(inputImage);
      final buffer = StringBuffer();
      for (final block in recognized.blocks) {
        for (final line in block.lines) {
          buffer.writeln(line.text);
        }
      }
      final text = buffer.toString().trim();
      if (text.isEmpty) {
        return const OcrResult(
          text: '',
          available: true,
          errorMessage:
              'No readable text detected. Try better lighting, hold steady, or enter text manually.',
        );
      }
      return OcrResult(
        text: text,
        available: true,
        blockCount: recognized.blocks.length,
      );
    } catch (e) {
      return OcrResult(
        text: '',
        available: false,
        errorMessage:
            'Could not process this image (${e.runtimeType}). Try retaking the photo or enter the label manually.',
      );
    }
  }

  Future<void> dispose() async {
    await _recognizer?.close();
    _recognizer = null;
  }
}
