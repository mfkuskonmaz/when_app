import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_card.dart';
import '../../logos/presentation/subscription_avatar.dart';
import '../../subscriptions/data/providers.dart';
import '../../subscriptions/domain/payment_schedule.dart';
import '../../subscriptions/domain/subscription.dart';
import '../../../l10n/l10n.dart';
import '../../currency/data/currency_providers.dart';
import '../../currency/presentation/rate_note.dart';

class CalendarPage extends ConsumerStatefulWidget {
  const CalendarPage({super.key});

  @override
  ConsumerState<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends ConsumerState<CalendarPage> {
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();

  List<Subscription> _paymentsOn(List<Subscription> all, DateTime day) {
    return all
        .where((s) => s.isActive && occursOn(
          s.startDate,
          s.period,
          day,
          trialEnd: s.trialEndDate,
        ))
        .toList();
  }

  Map<String, double> _monthTotals(List<Subscription> all, DateTime month) {
    final totals = <String, double>{};
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    for (var day = 1; day <= daysInMonth; day++) {
      final date = DateTime(month.year, month.month, day);
      for (final s in _paymentsOn(all, date)) {
        if (s.isVariableAmount) continue;
        totals[s.currency] = (totals[s.currency] ?? 0) + s.amount;
      }
    }
    return totals;
  }

  static final _firstDay = DateTime(2000);
  static final _lastDay = DateTime(2100);

  void _changeMonth(int offset) {
    final month = DateTime(_focusedDay.year, _focusedDay.month + offset);
    if (month.isBefore(_firstDay) || month.isAfter(_lastDay)) return;
    setState(() => _focusedDay = month);
  }

  @override
  Widget build(BuildContext context) {
    final subscriptions = ref.watch(subscriptionsProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.navCalendar),
        automaticallyImplyLeading: false,
      ),
      body: subscriptions.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text(context.l10n.genericError('$error'))),
        data: (all) {
          final selectedPayments = _paymentsOn(all, _selectedDay);
          final totals = _monthTotals(
            ref.watch(totalsViewProvider).converted ?? all,
            _focusedDay,
          );
          final totalsText = totals.isEmpty
              ? context.l10n.noPayments
              : totals.entries
              .map((e) => formatMoney(e.value, e.key))
              .join(' · ');

          final scheme = theme.colorScheme;
          final muted = scheme.onSurfaceVariant;
          final dayStyle = theme.textTheme.bodyMedium!;
          final weekdayStyle = theme.textTheme.labelMedium!.copyWith(
            color: muted,
          );
          final weekdayHeight =
              MediaQuery.textScalerOf(context).scale(weekdayStyle.fontSize!) *
                      1.6 +
                  8;

          return SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(
            children: [
              // table_calendar'ın kendi başlığı eski Material gerektirdiği
              // için başlığı ve ay toplamını biz çiziyoruz.
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 8, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            formatMonth(_focusedDay),
                            style: theme.textTheme.bodyMedium
                                ?.copyWith(color: muted),
                          ),
                          Text(
                            totalsText,
                            style: theme.textTheme.headlineMedium,
                          ),
                          const RateNote(),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: context.l10n.previousMonth,
                      icon: const Icon(Icons.chevron_left_rounded),
                      onPressed: () => _changeMonth(-1),
                    ),
                    IconButton(
                      tooltip: context.l10n.nextMonth,
                      icon: const Icon(Icons.chevron_right_rounded),
                      onPressed: () => _changeMonth(1),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: AppCard(
                  padding: const EdgeInsets.all(8),
                  child:
              TableCalendar<Subscription>(
                locale: currentLanguage,
                firstDay: _firstDay,
                lastDay: _lastDay,
                focusedDay: _focusedDay,
                startingDayOfWeek: StartingDayOfWeek.monday,
                calendarFormat: CalendarFormat.month,
                availableCalendarFormats: const {CalendarFormat.month: 'Ay'},
                headerVisible: false,
                // Dikey kaydırma sayfaya kalır, yatay kaydırma ay değiştirir.
                availableGestures: AvailableGestures.horizontalSwipe,
                daysOfWeekHeight: weekdayHeight,
                rowHeight: 48,
                daysOfWeekStyle: DaysOfWeekStyle(
                  weekdayStyle: weekdayStyle,
                  weekendStyle: weekdayStyle,
                ),
                calendarStyle: CalendarStyle(
                  defaultTextStyle: dayStyle,
                  weekendTextStyle: dayStyle,
                  outsideTextStyle: dayStyle.copyWith(
                    color: muted.withValues(alpha: 0.6),
                  ),
                  selectedTextStyle: dayStyle.copyWith(
                    color: scheme.onPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                  selectedDecoration: BoxDecoration(
                    color: scheme.primary,
                    shape: BoxShape.circle,
                  ),
                  todayDecoration: BoxDecoration(
                    color: scheme.secondaryContainer,
                    shape: BoxShape.circle,
                  ),
                  todayTextStyle: dayStyle.copyWith(
                    color: scheme.onSecondaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                  markerDecoration: BoxDecoration(
                    color: scheme.tertiary,
                    shape: BoxShape.circle,
                  ),
                  markersMaxCount: 3,
                ),
                selectedDayPredicate: (day) => isSameDay(day, _selectedDay),
                eventLoader: (day) => _paymentsOn(all, day),
                onDaySelected: (selected, focused) {
                  setState(() {
                    _selectedDay = selected;
                    _focusedDay = focused;
                  });
                },
                onPageChanged: (focused) {
                  setState(() => _focusedDay = focused);
                },
              ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    formatDate(_selectedDay),
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              ),
              selectedPayments.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Text(
                          context.l10n.noPaymentsOnDay,
                          style: theme.textTheme.bodyMedium
                              ?.copyWith(color: muted),
                        ),
                      )
                    : ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        itemCount: selectedPayments.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, i) {
                          final s = selectedPayments[i];
                          return AppCard(
                            padding: const EdgeInsets.all(12),
                            onTap: () => context.push('/form', extra: s),
                            child: Row(
                              children: [
                                SubscriptionAvatar(subscription: s),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        s.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.titleMedium,
                                      ),
                                      Text(
                                        context.l10n.period(s.period),
                                        style: theme.textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  amountLabel(s),
                                  style: theme.textTheme.titleMedium,
                                ),
                              ],
                            ),
                          );
                        },
                      ),
            ],
            ),
          );
        },
      ),
    );
  }
}