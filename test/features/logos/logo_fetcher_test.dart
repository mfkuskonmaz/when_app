import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:when_app/features/logos/data/logo_fetcher.dart';

void main() {
  test('alan adı temizlenip sorgu parametresi olarak gönderilir', () async {
    Uri? requested;
    final fetcher = HttpLogoFetcher(MockClient((request) async {
      requested = request.url;
      return http.Response.bytes([1, 2, 3], 200);
    }));

    final bytes = await fetcher.fetch('https://Servis.io/plan');

    expect(bytes, Uint8List.fromList([1, 2, 3]));
    expect(requested!.scheme, 'https');
    expect(requested!.host, 'www.google.com');
    expect(requested!.queryParameters, {'domain': 'servis.io', 'sz': '128'});
  });

  test('geçersiz alan adında istek atılmaz', () async {
    var calls = 0;
    final fetcher = HttpLogoFetcher(MockClient((request) async {
      calls++;
      return http.Response('', 200);
    }));

    expect(await fetcher.fetch('a.com&sz=1'), isNull);
    expect(calls, 0);
  });
}
