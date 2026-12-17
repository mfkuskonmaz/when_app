import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';

enum ScanSource { camera, gallery }

/// Fatura/ekran görüntüsü taraması için kamera ya da galeriden görsel seçtirir.
/// Seçilen dosyanın yolunu, vazgeçilirse null döner. Testlerde override edilir.
final billImagePickerProvider =
    Provider<Future<String?> Function(ScanSource)>(
  (ref) => (source) async {
    final file = await ImagePicker().pickImage(
      source: source == ScanSource.camera
          ? ImageSource.camera
          : ImageSource.gallery,
      maxWidth: 2000,
    );
    return file?.path;
  },
);

/// Görseldeki metni Google ML Kit ile tamamen cihaz üzerinde okur.
/// Testlerde override edilir.
final textRecognizerProvider = Provider<Future<String> Function(String)>(
  (ref) => (imagePath) async {
    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final input = InputImage.fromFilePath(imagePath);
      final recognized = await recognizer.processImage(input);
      return recognized.text;
    } finally {
      await recognizer.close();
    }
  },
);
