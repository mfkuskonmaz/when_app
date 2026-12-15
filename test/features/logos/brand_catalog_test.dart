import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:when_app/features/logos/domain/brand_catalog.dart';
import 'package:when_app/features/logos/domain/text_normalize.dart';

void main() {
  test('eşleştirme', () {
    expect(matchBrand('Netflix')?.slug, 'netflix');
    expect(matchBrand('NETFLİX')?.slug, 'netflix');
    expect(matchBrand('YouTube Premium')?.slug, 'youtube');
    expect(matchBrand('YouTube Music')?.slug, 'youtubemusic');
    expect(matchBrand('Paramount+ Plus')?.slug, 'paramountplus');
    expect(matchBrand('Kira'), isNull);
    expect(matchBrand(''), isNull);
  });

  test('kısa takma adlar yalnızca tam eşleşir', () {
    expect(matchBrand('X')?.slug, 'x');
    expect(matchBrand('Twitter')?.slug, 'x');
    expect(matchBrand('Xerox Kira'), isNull);
    expect(matchBrand('Xbox'), isNull);
    expect(matchBrand('Maxi Market'), isNull);
    expect(matchBrand('PSN')?.slug, 'playstation');
    expect(matchBrand('PSNX'), isNull);
  });

  test('önek eşleşmesi yalnızca tam kelimelerde', () {
    for (final n in [
      'Epic Kitchen',
      'Epicurious',
      'Gemini Fitness',
      "Applebee's",
      'Steamboat Kafe',
      'Paramount Hotel',
      'Plexiglass',
      'Zoomer',
    ]) {
      expect(matchBrand(n), isNull, reason: n);
    }
    expect(matchBrand('Apple TV+')?.slug, 'appletv');
    expect(matchBrand('Epic Games')?.slug, 'epicgames');
    expect(matchBrand('Google Gemini Pro')?.slug, 'googlegemini');
  });

  test('katalog 50-60 marka, slug tekil, her asset dosyası var', () {
    expect(brandCatalog.length, inInclusiveRange(50, 60));
    expect(brandCatalog.map((b) => b.slug).toSet().length, brandCatalog.length);
    for (final b in brandCatalog) {
      final f = File(b.asset);
      expect(f.existsSync(), isTrue, reason: b.slug);
      expect(f.readAsStringSync(), contains('<svg'), reason: b.slug);
    }
  });

  test('normalizeName', () {
    expect(normalizeName('Gain Medya Ş.'), 'gainmedyas');
    expect(normalizeName('Apple TV+'), 'appletvplus');
  });
}
