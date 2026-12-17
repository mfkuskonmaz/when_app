import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../../app/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_card.dart';
import '../../logos/presentation/subscription_avatar.dart';
import '../../subscriptions/data/providers.dart';
import '../../subscriptions/domain/payment_schedule.dart';
import '../../subscriptions/domain/subscription.dart';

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
        title: const Text('Takvim'),
        automaticallyImplyLeading: false,
      ),
      body: subscriptions.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Bir hata oluştu: $error')),
        data: (all) {
          final selectedPayments = _paymentsOn(all, _selectedDay);
          final totals = _monthTotals(all, _focusedDay);
          final totalsText = totals.isEmpty
              ? 'Ödeme yok'
              : totals.entries
              .map((e) => formatMoney(e.value, e.key))
              .join(' · ');

          final colors = context.appColors;
          final scheme = theme.colorScheme;
          const onGradient = Colors.white;

          return Column(
            children: [
              // table_calendar'ın kendi başlığı eski Material gerektirdiği
              // için başlığı ve ay toplamını gradyan kartta çiziyoruz.
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: colors.primaryGradient,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(4, 4, 4, 14),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            IconButton(
                              tooltip: 'Önceki ay',
                              color: onGradient,
                              icon: const Icon(Icons.chevron_left),
                              onPressed: () => _changeMonth(-1),
                            ),
                            Expanded(
                              child: Text(
                                formatMonth(_focusedDay),
                                textAlign: TextAlign.center,
                                style: theme.textTheme.titleMedium
                                    ?.copyWith(color: onGradient),
                              ),
                            ),
                            IconButton(
                              tooltip: 'Sonraki ay',
                              color: onGradient,
                              icon: const Icon(Icons.chevron_right),
                              onPressed: () => _changeMonth(1),
                            ),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            totalsText,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: onGradient,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              TableCalendar<Subscription>(
                locale: 'tr_TR',
                firstDay: _firstDay,
                lastDay: _lastDay,
                focusedDay: _focusedDay,
                startingDayOfWeek: StartingDayOfWeek.monday,
                calendarFormat: CalendarFormat.month,
                availableCalendarFormats: const {CalendarFormat.month: 'Ay'},
                headerVisible: false,
                calendarStyle: CalendarStyle(
                  selectedDecoration: BoxDecoration(
                    color: scheme.primary,
                    shape: BoxShape.circle,
                  ),
                  todayDecoration: BoxDecoration(
                    color: scheme.primary.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  todayTextStyle: TextStyle(
                    color: scheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                  markerDecoration: const BoxDecoration(
                    color: Color(0xFF8B5CF6),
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
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    formatDate(_selectedDay),
                    style: theme.textTheme.labelLarge,
                  ),
                ),
              ),
              Expanded(
                child: selectedPayments.isEmpty
                    ? const Center(child: Text('Bu gün ödeme yok'))
                    : ListView.separated(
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
                                        s.period.label,
                                        style: theme.textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  formatMoney(s.amount, s.currency),
                                  style: theme.textTheme.titleMedium,
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}