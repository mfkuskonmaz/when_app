import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

/// Galeriden bir görsel seçtirir; seçilen dosyanın yolunu, vazgeçilirse null
/// döner. Testlerde override edilir.
final imagePickerProvider = Provider<Future<String?> Function()>(
  (ref) => () async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 512,
    );
    return file?.path;
  },
);
