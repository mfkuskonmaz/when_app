import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../domain/domain_guess.dart';

abstract class LogoFetcher {
  /// Alan adının logosunu döndürür; alınamazsa ya da alan adı geçersizse null.
  Future<Uint8List?> fetch(String domain);
}

class HttpLogoFetcher implements LogoFetcher {
  HttpLogoFetcher(this._client);

  final http.Client _client;

  @override
  Future<Uint8List?> fetch(String domain) async {
    final host = cleanDomain(domain);
    if (host == null) return null;
    try {
      final uri = Uri.https('www.google.com', '/s2/favicons', {
        'domain': host,
        'sz': '128',
      });
      final res = await _client.get(uri).timeout(const Duration(seconds: 10));
      if (res.statusCode != 200 || res.bodyBytes.isEmpty) return null;
      return res.bodyBytes;
    } catch (_) {
      return null;
    }
  }
}
