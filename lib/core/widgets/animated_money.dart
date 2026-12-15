import 'package:material_ui/material_ui.dart';

import '../utils/formatters.dart';

/// Tutarı sıfırdan, değer değişince de eskisinden yenisine sayarak gösterir.
class AnimatedMoney extends StatelessWidget {
  const AnimatedMoney({
    super.key,
    required this.value,
    required this.currency,
    this.style,
  });

  final double value;
  final String currency;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.of(context).disableAnimations) {
      return Text(formatMoney(value, currency), style: style);
    }
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value),
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
      builder: (context, v, _) => Text(formatMoney(v, currency), style: style),
    );
  }
}
