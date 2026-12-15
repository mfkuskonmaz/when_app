import '../../subscriptions/data/subscription_repository.dart';
import '../../subscriptions/domain/icon_source.dart';
import '../../subscriptions/domain/subscription.dart';
import '../domain/brand_catalog.dart';
import '../domain/domain_guess.dart';
import 'icon_storage.dart';
import 'logo_fetcher.dart';

/// Görseli olmayan abonelikler için logoları sırayla indirir.
class LogoSyncService {
  LogoSyncService({
    required this.fetcher,
    required this.storage,
    required this.repo,
  });

  final LogoFetcher fetcher;
  final IconStorage storage;
  final SubscriptionRepository repo;

  final Set<int> _failed = {};
  bool _running = false;

  Future<void> syncMissing(List<Subscription> subs) async {
    if (_running) return;
    _running = true;
    try {
      for (final s in subs) {
        final id = s.id;
        if (id == null || s.iconPath != null || _failed.contains(id)) continue;
        if (matchBrand(s.name) != null) continue;
        final domain = s.website ?? guessDomain(s.name);
        if (domain == null) continue;
        try {
          final bytes = await fetcher.fetch(domain);
          if (bytes == null) {
            _failed.add(id);
            continue;
          }
          final path = await storage.saveBytes(id, bytes, ext: 'png');
          await repo.setIcon(id, path: path, source: IconSource.downloaded);
        } catch (_) {
          _failed.add(id);
        }
      }
    } finally {
      _running = false;
    }
  }
}
