import 'package:flutter_test/flutter_test.dart';
import 'package:when_app/features/logos/domain/domain_guess.dart';

void main() {
  test('guessDomain', () {
    expect(guessDomain('Exxen'), 'exxen.com');
    expect(guessDomain('Tod TV'), 'todtv.com');
    expect(guessDomain('Şahin Çiçek'), 'sahincicek.com');
    expect(guessDomain('  !! '), isNull);
  });
}
