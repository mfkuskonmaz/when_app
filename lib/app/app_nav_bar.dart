import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import '../l10n/l10n.dart';

/// Seçili öğenin arkasındaki hapın yaylanarak kaydığı alt menü.
class AppNavBar extends StatelessWidget {
  const AppNavBar({super.key, required this.currentIndex, required this.onTap});

  final int currentIndex;
  final ValueChanged<int> onTap;

  static const _pillSize = Size(64, 32);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final items = [
      (icon: Icons.home_rounded, label: l10n.navHome),
      (icon: Icons.calendar_month_rounded, label: l10n.navCalendar),
      (icon: Icons.pie_chart_rounded, label: l10n.navStats),
      (icon: Icons.settings_rounded, label: l10n.navSettings),
    ];
    final scheme = Theme.of(context).colorScheme;
    final navTheme = NavigationBarTheme.of(context);
    final instant = MediaQuery.of(context).disableAnimations;
    final lastIndex = items.length - 1;
    // Etiket yüksekliği yazı ölçeğiyle büyür; menü taşmasın diye yükseklik buna göre hesaplanır.
    final labelHeight = MediaQuery.textScalerOf(context).scale(12) * 1.4;
    final barHeight = math.max(56.0, _pillSize.height + 4 + labelHeight);

    return Material(
      color: navTheme.backgroundColor ?? scheme.surface,
      elevation: 0,
      shape: Border(top: BorderSide(color: scheme.outlineVariant)),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 10, 8, 10),
          child: SizedBox(
            height: barHeight,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final itemWidth = constraints.maxWidth / items.length;
                return Stack(
                  children: [
                    AnimatedAlign(
                      alignment: Alignment(
                        -1 + 2 * currentIndex / lastIndex,
                        -1,
                      ),
                      duration: instant
                          ? Duration.zero
                          : const Duration(milliseconds: 350),
                      curve: Curves.easeOutBack,
                      child: SizedBox(
                        width: itemWidth,
                        height: _pillSize.height,
                        child: Center(
                          child: Container(
                            width: _pillSize.width,
                            height: _pillSize.height,
                            decoration: BoxDecoration(
                              color: navTheme.indicatorColor ??
                                  scheme.secondaryContainer,
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        for (var i = 0; i < items.length; i++)
                          Expanded(
                            child: _NavItem(
                              icon: items[i].icon,
                              label: items[i].label,
                              selected: i == currentIndex,
                              instant: instant,
                              pillHeight: _pillSize.height,
                              onTap: () => onTap(i),
                            ),
                          ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.instant,
    required this.pillHeight,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final bool instant;
  final double pillHeight;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final duration = instant ? Duration.zero : const Duration(milliseconds: 250);

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: ExcludeSemantics(
          child: Column(
            children: [
              SizedBox(
                height: pillHeight,
                child: Center(
                  child: AnimatedScale(
                    scale: selected ? 1.15 : 1,
                    duration: duration,
                    curve: Curves.easeOut,
                    child: Icon(
                      icon,
                      size: 24,
                      color: selected ? scheme.primary : scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              AnimatedDefaultTextStyle(
                duration: duration,
                style: Theme.of(context).textTheme.labelMedium!.copyWith(
                  fontSize: 12,
                  letterSpacing: 0,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? scheme.onSurface : scheme.onSurfaceVariant,
                ),
                child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
