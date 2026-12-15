import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../../core/utils/formatters.dart';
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

          return Column(
            children: [
              // table_calendar'ın kendi başlığı eski Material gerektirdiği
              // için başlığı burada çiziyoruz.
              Row(
                children: [
                  IconButton(
                    tooltip: 'Önceki ay',
                    icon: const Icon(Icons.chevron_left),
                    onPressed: () => _changeMonth(-1),
                  ),
                  Expanded(
                    child: Text(
                      formatMonth(_focusedDay),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Sonraki ay',
                    icon: const Icon(Icons.chevron_right),
                    onPressed: () => _changeMonth(1),
                  ),
                ],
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
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(formatMonth(_focusedDay),
                        style: theme.textTheme.titleMedium),
                    Text(totalsText, style: theme.textTheme.titleMedium),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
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
                    : ListView(
                  children: [
                    for (final s in selectedPayments)
                      ListTile(
                        leading: CircleAvatar(
                          child: Text(s.name.characters.first.toUpperCase()),
                        ),
                        title: Text(s.name),
                        subtitle: Text(s.period.label),
                        trailing: Text(
                          formatMoney(s.amount, s.currency),
                          style: theme.textTheme.titleMedium,
                        ),
                        onTap: () => context.push('/form', extra: s),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}