import 'package:flutter_test/flutter_test.dart';
import 'package:inventory_app/core/money.dart';
import 'package:inventory_app/core/qty.dart';

void main() {
  group('Money', () {
    test('parses rupees into paise', () {
      expect(Money.parse('180'), 18000);
      expect(Money.parse('180.5'), 18050);
      expect(Money.parse('180.05'), 18005);
      expect(Money.parse(' 1,800.50 '), 180050);
      expect(Money.parse('₹99'), 9900);
    });

    test('rejects invalid input', () {
      expect(Money.parse(''), isNull);
      expect(Money.parse('abc'), isNull);
      expect(Money.parse('1.234'), isNull);
      expect(Money.parse('-5'), isNull);
    });

    test('formats paise', () {
      expect(Money.format(18000), '₹180');
      expect(Money.format(18050), '₹180.50');
      expect(Money.format(12345600), '₹1,23,456');
      expect(Money.toInput(18050), '180.50');
      expect(Money.toInput(18000), '180');
    });

    test('multiplies price by milli quantity with rounding', () {
      expect(Money.times(18000, 20000), 360000); // 180 x 20
      expect(Money.times(45000, 2500), 112500); // 450/kg x 2.5 kg
      expect(Money.times(333, 1500), 500); // 3.33 x 1.5 = 4.995 -> 5.00
    });
  });

  group('Qty', () {
    test('parses whole and decimal quantities', () {
      expect(Qty.parse('20'), 20000);
      expect(Qty.parse('2.5'), 2500);
      expect(Qty.parse('0.250'), 250);
      expect(Qty.parse('2.5', allowDecimal: false), isNull);
      expect(Qty.parse('20', allowDecimal: false), 20000);
      expect(Qty.parse('20.0', allowDecimal: false), 20000);
      expect(Qty.parse('1.2345'), isNull);
      expect(Qty.parse(''), isNull);
    });

    test('formats milli quantities', () {
      expect(Qty.format(20000), '20');
      expect(Qty.format(2500), '2.5');
      expect(Qty.format(250), '0.25');
      expect(Qty.format(-3000), '-3');
    });
  });
}
