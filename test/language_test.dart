import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:inventory_app/app.dart';
import 'package:inventory_app/core/dates.dart';
import 'package:inventory_app/core/qty.dart';
import 'package:inventory_app/data/database.dart';
import 'package:inventory_app/data/models.dart';
import 'package:inventory_app/l10n/l10n.dart';
import 'package:inventory_app/state/app_store.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'app_flow_test.dart' show enter, scrollTo, settle;
import 'helpers.dart';

Map<String, dynamic> _arb(String lang) =>
    jsonDecode(File('lib/l10n/app_$lang.arb').readAsStringSync())
        as Map<String, dynamic>;

/// Placeholder names used in a message, e.g. {product}, {count, plural, ...}.
Set<String> _placeholders(String message) =>
    RegExp(r'(?<![=\w])\{(\w+)[},]')
        .allMatches(message)
        .map((m) => m.group(1)!)
        .toSet();

void main() {
  test(
    'every English string has a Tamil translation with the same placeholders',
    () {
      final en = _arb('en')..removeWhere((k, _) => k.startsWith('@'));
      final ta = _arb('ta')..removeWhere((k, _) => k.startsWith('@'));
      expect(ta.keys.toSet(), en.keys.toSet());
      for (final key in en.keys) {
        expect(
          _placeholders(ta[key] as String),
          _placeholders(en[key] as String),
          reason: key,
        );
        expect((ta[key] as String).trim(), isNotEmpty, reason: key);
      }
    },
  );

  test('messages with several values put each value in the right place', () {
    // gen-l10n orders placeholders alphabetically, not by position in the
    // text, so every multi-value message is checked with its real output.
    final l = english;
    expect(l.errCodeUsed('TB-01', 'Tiffin Box'),
        'Code TB-01 is already used by Tiffin Box. Each product needs a unique code.');
    expect(l.errNotEnoughStock('12 Dec 2026', 'Tiffin Box', '-2 pcs'),
        'Not enough stock of Tiffin Box on 12 Dec 2026. Stock would go to -2 pcs.');
    expect(l.marginPer('₹70', 'per piece'), 'Margin ₹70 per piece');
    expect(l.lastBoughtAt('per piece', '₹180'), 'Last bought at ₹180 per piece');
    expect(l.lastSoldAgo('12 Dec', 40), 'Last sold 12 Dec (40 days ago)');
    expect(l.backupFrom('17 Dec 2026', 'Lakshmi Vessels'), 'Lakshmi Vessels, saved on 17 Dec 2026.');
    expect(l.backupContents(5, 3, 2), '5 products, 3 purchases, 2 sales.');
    expect(l.pageOf(2, 5), 'Page 2 of 5');
    expect(l.purchaseRateValue('per kg', '₹450'), '₹450 per kg');
    expect(l.purchaseCostEach('per piece', '₹180'), 'That is ₹180 per piece');

    final arb = _arb('en')..removeWhere((k, _) => k.startsWith('@'));
    final multi = arb.entries.where((e) => _placeholders(e.value as String).length > 1).map((e) => e.key);
    expect(multi.toSet(), {
      'errCodeUsed', 'errNotEnoughStock', 'marginPer', 'lastBoughtAt',
      'lastSoldAgo', 'backupFrom', 'backupContents', 'pageOf',
      'purchaseRateValue', 'purchaseCostEach',
    }, reason: 'add a check above for every new message with several values');
  });

  group('Tamil interface', () {
    late AppDatabase db;
    late AppStore store;

    tearDown(() => db.close());

    /// A shop with one product named in Tamil, bought and partly sold.
    Future<void> pumpTamilApp(WidgetTester tester) async {
      await tester.runAsync(() async {
        db = await openTestDatabase();
        store = AppStore(db);
        await store.load();
        await store.saveShop(const Shop(name: 'ஸ்ரீ லட்சுமி பாத்திரக் கடை'));
        final productId = await store.products.insert(
          const Product(
            code: 'TB-01',
            name: 'டிபன் பாக்ஸ்',
            size: '3 அடுக்கு',
            sellingPricePaise: 25000,
            lowStockMilli: 50000,
          ),
        );
        await store.products.insert(
          const Product(code: 'PL-01', name: 'Plate'),
        );
        final supplierId = await store.suppliers.insert(
          const Supplier(name: 'முருகன் ஸ்டீல்ஸ்'),
        );
        final today = Dates.today();
        await store.purchases.create(
          Purchase(
            date: today,
            supplierId: supplierId,
            lines: [
              PurchaseLine(
                productId: productId,
                qtyMilli: Qty.fromWhole(20),
                ratePaise: 18000,
                totalPaise: 360000,
              ),
            ],
          ),
        );
        await store.sales.create(
          Sale(
            date: today,
            lines: [
              SaleLine(
                productId: productId,
                qtyMilli: Qty.fromWhole(2),
                ratePaise: 25000,
                totalPaise: 50000,
              ),
            ],
          ),
        );
        await store.setLanguage('ta');
      });
      // A small 360x640dp phone, where longer Tamil labels are most likely to overflow.
      tester.view.physicalSize = const Size(720, 1280);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ChangeNotifierProvider.value(value: store, child: const InventoryApp()),
      );
      await settle(tester);
    }

    testWidgets(
      'labels are Tamil, typed names stay as typed, every tab renders',
      (tester) async {
        await pumpTamilApp(tester);

        // Tabs and stock screen in Tamil; the product name is shown as typed.
        for (final tab in [
          'இருப்பு',
          'கொள்முதல்',
          'விற்பனை',
          'அறிக்கை',
          'மேலும்',
        ]) {
          expect(find.text(tab), findsWidgets, reason: tab);
        }
        expect(find.text('டிபன் பாக்ஸ் (3 அடுக்கு)'), findsOneWidget);
        expect(
          find.text('Plate'),
          findsOneWidget,
          reason: 'English names are not translated',
        );
        expect(find.text('குறைந்த இருப்பு'), findsWidgets);

        // Search works with Tamil text.
        await tester.enterText(find.byType(TextField).first, 'பாக்ஸ்');
        await settle(tester);
        expect(find.text('டிபன் பாக்ஸ் (3 அடுக்கு)'), findsOneWidget);
        expect(find.text('Plate'), findsNothing);
        await tester.enterText(find.byType(TextField).first, '');
        await settle(tester);

        // Product detail, with Tamil dates and history.
        await tester.tap(find.text('டிபன் பாக்ஸ் (3 அடுக்கு)'));
        await settle(tester);
        expect(find.text('இருப்பில்'), findsOneWidget);
        await scrollTo(tester, find.text('முருகன் ஸ்டீல்ஸ் இடம் வாங்கியது'));
        await goBack(tester);
        await settle(tester);

        // A duplicate code is refused with a Tamil message.
        await tester.tap(find.text('பொருள் சேர்'));
        await settle(tester);
        await enter(tester, 'பொருள் குறியீடு *', 'tb-01');
        await enter(tester, 'பொருளின் பெயர் *', 'வேறு');
        await scrollTo(
          tester,
          find.widgetWithText(FilledButton, 'பொருள் சேர்'),
        );
        await tester.tap(find.widgetWithText(FilledButton, 'பொருள் சேர்'));
        await settle(tester);
        expect(
          find.text(
            'ஏற்கனவே டிபன் பாக்ஸ் (3 அடுக்கு) க்குப் பயன்படுத்தப்பட்டுள்ளது',
          ),
          findsOneWidget,
        );
        await goBack(tester);
        await settle(tester);

        // Purchase and sale tabs, and the new-sale form.
        await tester.tap(find.text('கொள்முதல்').last);
        await settle(tester);
        expect(find.text('முருகன் ஸ்டீல்ஸ்'), findsOneWidget);
        await tester.tap(find.text('விற்பனை').last);
        await settle(tester);
        expect(find.text('இன்றைய விற்பனை'), findsNothing);
        await tester.tap(find.text('புதிய விற்பனை'));
        await settle(tester);
        expect(find.text('விற்ற பொருட்கள்'), findsOneWidget);
        await goBack(tester);
        await settle(tester);

        // Reports.
        await tester.tap(find.text('அறிக்கை').last);
        await settle(tester);
        expect(find.text('லாபம்'), findsOneWidget);
        await scrollTo(tester, find.text('சப்ளையர்வாரியான கொள்முதல்'));

        // Switch back to English from More: labels change, names do not.
        await tester.tap(find.text('மேலும்').last);
        await settle(tester);
        await scrollTo(tester, find.text('English'));
        await tester.tap(find.text('English'));
        await settle(tester);
        expect(store.language, 'en');
        await tester.tap(find.text('Stock').last);
        await settle(tester);
        expect(find.text('டிபன் பாக்ஸ் (3 அடுக்கு)'), findsOneWidget);
        expect(find.text("Today's sales\n1 bill"), findsOneWidget);
      },
    );

    testWidgets('language choice is saved', (tester) async {
      await pumpTamilApp(tester);
      final again = AppStore(db);
      await tester.runAsync(again.load);
      expect(again.language, 'ta');
    });
  });
}

/// Taps the app bar back arrow. ([WidgetTester.pageBack] looks for the
/// English "Back" tooltip, which is in Tamil here.)
Future<void> goBack(WidgetTester tester) async {
  await tester.tap(find.byType(BackButton));
  await settle(tester);
}
