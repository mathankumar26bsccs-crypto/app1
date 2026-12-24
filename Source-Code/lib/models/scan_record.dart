import 'enums.dart';

class ScanRecord {
  const ScanRecord({
    required this.id,
    required this.productId,
    required this.scannedAt,
    required this.source,
    required this.ocrAvailable,
    this.petId,
    this.imagePath,
    this.rawLabelText = '',
  });

  final String id;
  final String productId;
  final String? petId;
  final DateTime scannedAt;
  final ScanSource source;
  final bool ocrAvailable;
  final String? imagePath;
  final String rawLabelText;

  Map<String, Object?> toMap() => {
    'id': id,
    'product_id': productId,
    'pet_id': petId,
    'scanned_at': scannedAt.toIso8601String(),
    'source': source.name,
    'ocr_available': ocrAvailable ? 1 : 0,
    'image_path': imagePath,
    'raw_label_text': rawLabelText,
  };

  factory ScanRecord.fromMap(Map<String, Object?> map) {
    return ScanRecord(
      id: map['id'] as String,
      productId: map['product_id'] as String,
      petId: map['pet_id'] as String?,
      scannedAt:
          DateTime.tryParse((map['scanned_at'] as String?) ?? '') ??
          DateTime.now(),
      source: ScanSource.tryParse(map['source'] as String?),
      ocrAvailable: (map['ocr_available'] as int? ?? 0) == 1,
      imagePath: map['image_path'] as String?,
      rawLabelText: (map['raw_label_text'] as String?) ?? '',
    );
  }
}
