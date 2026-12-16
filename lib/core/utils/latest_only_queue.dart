import 'dart:async';

/// İşleri sırayla çalıştırır; biri sürerken gelenlerden yalnızca en sonuncusu
/// tutulur. Her seferinde durumu baştan kuran işler (ör. tüm bildirimleri
/// yeniden planlamak) için: aradaki istekler zaten eskimiştir.
class LatestOnlyQueue {
  bool _running = false;
  Future<void> Function()? _pending;
  Completer<void>? _pendingDone;

  /// [task] çalışınca ya da yerine daha yeni bir iş çalışınca tamamlanır.
  Future<void> run(Future<void> Function() task) {
    if (!_running) return _start(task);

    // Bekleyen eski iş atlanır; onu bekleyenler yeni işle birlikte tamamlanır.
    _pending = task;
    return (_pendingDone ??= Completer<void>()).future;
  }

  Future<void> _start(Future<void> Function() task) async {
    _running = true;
    try {
      await task();
    } finally {
      _running = false;
      _drain();
    }
  }

  void _drain() {
    final next = _pending;
    final done = _pendingDone;
    if (next == null || done == null) return;
    _pending = null;
    _pendingDone = null;
    done.complete(_start(next));
  }
}
