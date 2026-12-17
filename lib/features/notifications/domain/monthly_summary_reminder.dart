import '../../../core/utils/formatters.dart';
import '../../subscriptions/domain/payment_schedule.dart';
import '../../subscriptions/domain/subscription.dart';

/// Her ayın 1'inde gönderilecek tek bir aylık özet bildirimi.
class MonthlySummaryReminder {
  const MonthlySummaryReminder({
    required this.remindAt,
    required this.title,
    required this.body,
  });

  final DateTime remindAt;
  final String title;
  final String body;
}

class _MonthBreakdown {
  const _MonthBreakdown({
    required this.totals,
    required this.fixedCount,
    required this.variableCount,
  });

  final Map<String, double> totals;
  final int fixedCount;
  final int variableCount;

  bool get isEmpty => fixedCount == 0 && variableCount == 0;
}

_MonthBreakdown _calculateMonth(
  List<Subscription> active,
  int year,
  int month,
) {
  final totals = <String, double>{};
  var fixedCount = 0;
  var variableCount = 0;
  final daysInMonth = DateTime(year, month + 1, 0).day;

  for (var day = 1; day <= daysInMonth; day++) {
    final date = DateTime(year, month, day);
    for (final s in active) {
      if (!occursOn(s.startDate, s.period, date, trialEnd: s.trialEndDate)) {
        continue;
      }
      if (s.isVariableAmount) {
        variableCount++;
      } else {
        fixedCount++;
        totals[s.currency] = (totals[s.currency] ?? 0) + s.amount;
      }
    }
  }

  final sortedKeys = totals.keys.toList()..sort();
  return _MonthBreakdown(
    totals: {for (final k in sortedKeys) k: totals[k]!},
    fixedCount: fixedCount,
    variableCount: variableCount,
  );
}

String _capitalizeTr(String text) {
  if (text.isEmpty) return text;
  final first = text[0];
  final upper = first == 'i'
      ? 'İ'
      : first == 'ı'
          ? 'I'
          : first.toUpperCase();
  return '$upper${text.substring(1)}';
}

String _buildBody(_MonthBreakdown current, _MonthBreakdown previous) {
  if (current.totals.isEmpty) {
    return 'Bu ay ${current.variableCount} değişken fatura günü var.';
  }

  final amountsText = current.totals.entries
      .map((e) => formatMoney(e.value, e.key))
      .join(' · ');

  final buf = StringBuffer('Bu ay ${current.fixedCount} ödeme: $amountsText');

  if (current.variableCount > 0) {
    buf.write(' (+${current.variableCount} değişken fatura)');
  }

  // Tek para biriminde geçen ayla kıyaslanabiliyorsa farkı ekle.
  if (current.totals.length == 1 &&
      previous.totals.length == 1 &&
      current.totals.keys.single == previous.totals.keys.single) {
    final currency = current.totals.keys.single;
    final diff = current.totals[currency]! - previous.totals[currency]!;
    if (diff.abs() >= 0.01) {
      final sign = diff > 0 ? '+' : '-';
      buf.write(' · Geçen aya göre $sign${formatMoney(diff.abs(), currency)}');
    }
  }

  return buf.toString();
}

/// [now]'dan sonraki [count] ay için, her ayın 1'inde saat [hour]:00'da
/// gönderilecek aylık özet bildirimlerini üretir.
/// O ayda hiçbir aktif ödeme veya değişken fatura günü yoksa o ay atlanır.
List<MonthlySummaryReminder> upcomingMonthlySummaries(
  List<Subscription> subscriptions, {
  required DateTime now,
  int count = 6,
  int hour = 9,
}) {
  final active = subscriptions.where((s) => s.isActive).toList();
  if (active.isEmpty) return const [];

  final result = <MonthlySummaryReminder>[];
  var offset = 0;
  // Başlangıç: bu ayın 1'i saat 09:00 geçmediyse bu ay, geçtiyse gelecek ay.
  final thisMonthRemind = DateTime(now.year, now.month, 1, hour);
  if (!thisMonthRemind.isAfter(now)) {
    offset = 1;
  }

  // En fazla count + 12 ay ileri bak (yıllık abonelikler dahil).
  for (var scanned = 0; scanned < count + 12 && result.length < count; scanned++) {
    final monthDate = DateTime(now.year, now.month + offset + scanned, 1);
    final remindAt = DateTime(monthDate.year, monthDate.month, 1, hour);
    final current = _calculateMonth(active, monthDate.year, monthDate.month);
    if (current.isEmpty) continue;

    final prevDate = DateTime(monthDate.year, monthDate.month - 1, 1);
    final previous = _calculateMonth(active, prevDate.year, prevDate.month);

    result.add(
      MonthlySummaryReminder(
        remindAt: remindAt,
        title: '${_capitalizeTr(formatMonth(monthDate))} özeti',
        body: _buildBody(current, previous),
      ),
    );
  }

  return result;
}
