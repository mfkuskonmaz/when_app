import 'package:material_ui/material_ui.dart';

// Renk körlüğünde de ayrışan beş ton; her kategori hep aynı rengi alır.
const _light = {
  'Eğlence': Color(0xFF2563EB),
  'Fatura': Color(0xFFC2410C),
  'Müzik': Color(0xFF2DB5A0),
  'Yazılım': Color(0xFFA21CAF),
  'Eğitim': Color(0xFFE0A100),
};
const _dark = {
  'Eğlence': Color(0xFF4B8DF8),
  'Fatura': Color(0xFFD1491A),
  'Müzik': Color(0xFF2DB5A0),
  'Yazılım': Color(0xFFA93BC4),
  'Eğitim': Color(0xFFC89200),
};

/// "Diğer" ve tanınmayan kategoriler nötr gri olur.
Color categoryColor(String category, Brightness brightness) =>
    brightness == Brightness.light
        ? _light[category] ?? const Color(0xFF64748B)
        : _dark[category] ?? const Color(0xFF94A3B8);
