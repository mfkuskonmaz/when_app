// table_calendar henüz material_ui'ye geçmedi; eski Material widget'ı gerekiyor.
// ignore: deprecated_member_use
import 'package:flutter/material.dart' as legacy;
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
        .where((s) => s.isActive && occursOn(s.startDate, s.period, day))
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

  @override
  Widget build(BuildContext context) {
    final subscriptions = ref.watch(subscriptionsProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Takvim')),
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
              legacy.Material(
                type: legacy.MaterialType.transparency,
                child: TableCalendar<Subscription>(
                  locale: 'tr_TR',
                  firstDay: DateTime(2000),
                  lastDay: DateTime(2100),
                  focusedDay: _focusedDay,
                  startingDayOfWeek: StartingDayOfWeek.monday,
                  calendarFormat: CalendarFormat.month,
                  availableCalendarFormats: const {CalendarFormat.month: 'Ay'},
                  headerStyle: const HeaderStyle(
                    formatButtonVisible: false,
                    titleCentered: true,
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