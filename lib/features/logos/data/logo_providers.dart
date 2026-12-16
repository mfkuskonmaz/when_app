import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import '../../settings/data/settings_providers.dart';
import '../../subscriptions/data/providers.dart';
import 'icon_storage.dart';
import 'logo_fetcher.dart';
import 'logo_sync_service.dart';

final logoFetcherProvider = Provider<LogoFetcher>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return HttpLogoFetcher(client);
});

final iconStorageProvider = Provider<IconStorage>(
  (ref) => IconStorage(getApplicationDocumentsDirectory),
);

// autoDispose değil: başarısız denemeler oturum boyunca hatırlanır.
final logoSyncServiceProvider = Provider<LogoSyncService>((ref) {
  return LogoSyncService(
    fetcher: ref.watch(logoFetcherProvider),
    storage: ref.watch(iconStorageProvider),
    repo: ref.watch(subscriptionRepositoryProvider),
  );
});

/// İzin verildiyse eksik logoları arka planda indirir.
final logoSyncProvider = Provider<void>((ref) {
  if (ref.watch(logoLookupProvider) != true) return;
  final service = ref.watch(logoSyncServiceProvider);

  ref.listen(subscriptionsProvider, (previous, next) {
    next.whenData(
      (list) => service.syncMissing(list, isAllowed: () {
        try {
          return ref.read(logoLookupProvider) == true;
        } catch (_) {
          return false; // ref atıldı
        }
      }),
    );
  }, fireImmediately: true);
});
