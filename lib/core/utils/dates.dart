/// [from] gününden [to] gününe kaç takvim günü olduğunu döndürür.
///
/// Saatler yok sayılır. Hesap UTC'de yapılır: yerel saatte yaz saati geçişi
/// olan gün 23 ya da 25 saat sürdüğü için `difference().inDays` bir gün
/// eksik sayabilir.
int daysBetween(DateTime from, DateTime to) {
  final a = DateTime.utc(from.year, from.month, from.day);
  final b = DateTime.utc(to.year, to.month, to.day);
  return b.difference(a).inDays;
}
