import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';

/// PDF dosyası şifreyle korunuyorsa veya girilen şifre yanlışsa fırlatılır.
class PdfPasswordRequiredException implements Exception {
  const PdfPasswordRequiredException();
}

/// Cihazdan bir PDF dosyası seçtirir ve baytlarını döndürür; vazgeçilirse null.
/// Dosya kalıcı olarak kopyalanmaz. Testlerde override edilir.
final pdfFilePickerProvider = Provider<Future<Uint8List?> Function()>(
  (ref) => () async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf'],
    );
    if (files.isEmpty) return null;
    return files.single.xFile.readAsBytes();
  },
);

/// PDF baytlarındaki metni tamamen cihaz üzerinde çıkarır.
/// Şifreli PDF'te şifre yoksa veya hatalıysa [PdfPasswordRequiredException] atar.
/// Testlerde override edilir.
final pdfTextExtractorProvider =
    Provider<Future<String> Function(Uint8List bytes, {String? password})>(
  (ref) => (bytes, {String? password}) async {
    PdfDocument document;
    try {
      document = PdfDocument(inputBytes: bytes, password: password);
    } on ArgumentError catch (e) {
      final msg = e.toString().toLowerCase();
      if (msg.contains('password') || msg.contains('encrypt')) {
        throw const PdfPasswordRequiredException();
      }
      rethrow;
    } catch (e) {
      final msg = e.toString().toLowerCase();
      if (msg.contains('password') || msg.contains('encrypt')) {
        throw const PdfPasswordRequiredException();
      }
      rethrow;
    }
    try {
      return PdfTextExtractor(document).extractText(layoutText: true);
    } finally {
      document.dispose();
    }
  },
);
