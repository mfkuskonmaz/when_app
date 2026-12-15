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

  // Bu oturumda denenen "id|alanAdı" çiftleri; web sitesi değişirse yeniden denenir.
  final Set<String> _attempted = {};
  bool _running = false;
  List<Subscription>? _pending;

  /// Çalışan bir senkron varken gelen çağrı yalnızca son listeyi bırakır;
  /// mevcut tur bitince o liste için bir tur daha çalışır.
  Future<void> syncMissing(
    List<Subscription> subs, {
    bool Function()? isAllowed,
  }) async {
    if (_running) {
      _pending = subs;
      return;
    }
    _running = true;
    try {
      List<Subscription>? current = subs;
      while (current != null) {
        await _pass(current, isAllowed);
        current = _pending;
        _pending = null;
      }
    } finally {
      _running = false;
      _pending = null;
    }
  }

  Future<void> _pass(List<Subscription> subs, bool Function()? isAllowed) async {
    for (final s in subs) {
      final id = s.id;
      if (id == null || s.iconPath != null) continue;
      if (matchBrand(s.name) != null) continue;
      final domain = s.website ?? guessDomain(s.name);
      if (domain == null || _attempted.contains('$id|$domain')) continue;
      if (!(isAllowed?.call() ?? true)) return;
      _attempted.add('$id|$domain');
      String? path;
      try {
        final bytes = await fetcher.fetch(domain);
        if (bytes == null) continue;
        path = await storage.saveBytes(id, bytes, ext: 'png');
        final saved = await repo.setIconIfEmpty(
          id,
          path: path,
          source: IconSource.downloaded,
        );
        // İndirme sürerken görsel atandıysa (ör. galeri fotoğrafı) dosya atılır.
        if (!saved) await storage.delete(path);
      } catch (_) {
        await storage.delete(path).catchError((_) {});
      }
    }
  }
}
