import 'package:material_ui/material_ui.dart';

/// Liste öğesini sırasına göre gecikmeli olarak alttan kayarak belirtir.
///
/// Animasyon yalnızca ilk kurulumda [play] true ise çalışır; sonradan [play]
/// değişse bile yarıda kesilmez ve yeniden oynamaz. [play] false ya da
/// animasyonlar kapalıysa doğrudan [child] gösterilir.
class StaggeredEntrance extends StatefulWidget {
  const StaggeredEntrance({
    super.key,
    required this.index,
    required this.child,
    required this.play,
  });

  final int index;
  final Widget child;
  final bool play;

  @override
  State<StaggeredEntrance> createState() => _StaggeredEntranceState();
}

class _StaggeredEntranceState extends State<StaggeredEntrance>
    with SingleTickerProviderStateMixin {
  static const _duration = Duration(milliseconds: 300);
  static const _step = Duration(milliseconds: 50);
  static const _maxDelayedItems = 8;

  AnimationController? _controller;
  late final Animation<double> _curve;
  late final Animation<Offset> _slide;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller != null || !widget.play) return;
    if (MediaQuery.of(context).disableAnimations) return;

    final delay = _step * widget.index.clamp(0, _maxDelayedItems);
    final total = delay + _duration;
    final controller = AnimationController(vsync: this, duration: total);
    _curve = CurvedAnimation(
      parent: controller,
      curve: Interval(
        delay.inMilliseconds / total.inMilliseconds,
        1,
        curve: Curves.easeOutCubic,
      ),
    );
    _slide = Tween(begin: const Offset(0, 24), end: Offset.zero).animate(_curve);
    _controller = controller..forward();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_controller == null) return widget.child;
    return FadeTransition(
      opacity: _curve,
      // 24 px'lik kayma piksel olarak uygulanır.
      child: AnimatedBuilder(
        animation: _slide,
        builder: (context, child) =>
            Transform.translate(offset: _slide.value, child: child),
        child: widget.child,
      ),
    );
  }
}
