import '../../../core/utils/dates.dart';

/// Ana sayfada ödemelerin zamana göre toplandığı gruplar.
enum PaymentGroup {
  thisWeek('Bu hafta'),
  thisMonth('Bu ay'),
  later('Daha sonra');

  const PaymentGroup(this.label);

  final String label;
}

/// Önümüzdeki 7 gün ay sınırını aşsa da "Bu hafta" sayılır; kalanlar aynı
/// takvim ayındaysa "Bu ay", değilse "Daha sonra" olur.
PaymentGroup paymentGroupFor(DateTime today, DateTime next) {
  if (daysBetween(today, next) <= 7) return PaymentGroup.thisWeek;
  if (next.year == today.year && next.month == today.month) {
    return PaymentGroup.thisMonth;
  }
  return PaymentGroup.later;
}
