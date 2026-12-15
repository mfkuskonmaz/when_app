import 'package:material_ui/material_ui.dart';

/// Basılı tutulurken çocuğunu hafifçe küçültür.
///
/// Dokunuşu dinlemekle yetinir, içerideki düğme/InkWell'in jestini engellemez.
/// [onTap] verilirse dokunma bu widget tarafından da yakalanır.
class PressableScale extends StatefulWidget {
  const PressableScale({super.key, required this.child, this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final instant = MediaQuery.of(context).disableAnimations;
    Widget result = Listener(
      onPointerDown: (_) => _setPressed(true),
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: AnimatedScale(
        scale: _pressed ? 0.96 : 1,
        duration: instant ? Duration.zero : const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
    if (widget.onTap != null) {
      result = GestureDetector(onTap: widget.onTap, child: result);
    }
    return result;
  }
}
