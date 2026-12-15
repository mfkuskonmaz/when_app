import 'package:material_ui/material_ui.dart';

import '../../app/app_colors.dart';
import '../utils/formatters.dart';

/// Kalan günü aciliyet rengiyle gösteren küçük etiket.
class DaysChip extends StatelessWidget {
  const DaysChip({super.key, required this.daysLeft});

  final int daysLeft;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final urgency = urgencyFor(daysLeft);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: colors.urgencyBg(urgency),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        daysLeftLabel(daysLeft),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: colors.urgencyFg(urgency),
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}
