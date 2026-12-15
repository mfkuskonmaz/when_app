import 'dart:typed_data';

import 'package:http/http.dart' as http;

abstract class LogoFetcher {
  /// Alan adının logosunu döndürür; alınamazsa null.
  Future<Uint8List?> fetch(String domain);
}

class HttpLogoFetcher implements LogoFetcher {
  HttpLogoFetcher(this._client);

  final http.Client _client;

  @override
  Future<Uint8List?> fetch(String domain) async {
    try {
      final uri = Uri.parse(
        'https://www.google.com/s2/favicons?domain=$domain&sz=128',
      );
      final res = await _client.get(uri).timeout(const Duration(seconds: 10));
      if (res.statusCode != 200 || res.bodyBytes.isEmpty) return null;
      return res.bodyBytes;
    } catch (_) {
      return null;
    }
  }
}
