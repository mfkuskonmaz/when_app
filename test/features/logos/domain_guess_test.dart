import 'package:flutter_test/flutter_test.dart';
import 'package:when_app/features/logos/domain/domain_guess.dart';

void main() {
  test('guessDomain', () {
    expect(guessDomain('Exxen'), 'exxen.com');
    expect(guessDomain('Tod TV'), 'todtv.com');
    expect(guessDomain('Şahin Çiçek'), 'sahincicek.com');
    expect(guessDomain('  !! '), isNull);
  });

  test('cleanDomain kullanıcının yazdığı adresten alan adını çıkarır', () {
    expect(cleanDomain('Netflix.com'), 'netflix.com');
    expect(cleanDomain('  https://www.Servis.io/tr/plan?x=1#a '), 'www.servis.io');
    expect(cleanDomain('http://user@servis.com:8080/'), 'servis.com');
    expect(cleanDomain('servis.com.tr/'), 'servis.com.tr');
  });

  test('cleanDomain geçersiz girdide null döner', () {
    expect(cleanDomain(''), isNull);
    expect(cleanDomain('servis'), isNull);
    expect(cleanDomain('a.com&sz=1'), isNull);
    expect(cleanDomain('kötü alan.com'), isNull);
  });
}
