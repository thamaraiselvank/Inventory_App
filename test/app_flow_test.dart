import 'package:flutter_test/flutter_test.dart';
import 'package:inventory_app/app.dart';
import 'package:inventory_app/data/database.dart';
import 'package:inventory_app/state/app_store.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'helpers.dart';

/// Drives the real screens end to end: shop setup, add product, purchase,
/// sale. Fails on any exception, including layout overflows.
void main() {
  late AppDatabase db;
  late AppStore store;

  tearDown(() => db.close());

  Future<void> pumpApp(WidgetTester tester, {ThemeMode mode = ThemeMode.light}) async {
    await tester.runAsync(() async {
      db = await openTestDatabase();
      store = AppStore(db);
      await store.load();
      await store.setThemeMode(mode);
    });
    // Light: a typical 392dp-wide phone. Dark: a small 360x640dp phone.
    tester.view.physicalSize = mode == ThemeMode.dark ? const Size(720, 1280) : const Size(1080, 2340);
    tester.view.devicePixelRatio = mode == ThemeMode.dark ? 2.0 : 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ChangeNotifierProvider.value(value: store, child: const InventoryApp()));
    await settle(tester);
  }

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('full flow in ${mode.name} mode', (tester) async {
      await pumpApp(tester, mode: mode);

      // First run: shop setup.
      expect(find.text('Welcome!'), findsOneWidget);
      await enter(tester, 'Shop name *', 'Sri Lakshmi Vessels');
      await tester.tap(find.text('Start using the app'));
      await settle(tester);
      expect(find.text('Sri Lakshmi Vessels'), findsOneWidget);
      expect(find.text('No products yet'), findsOneWidget);

      // Add a product.
      await tester.tap(find.text('Add product'));
      await settle(tester);
      await enter(tester, 'Product code *', 'TB-01');
      await enter(tester, 'Product name *', 'Tiffin Box');
      await enter(tester, 'Size / variant', '3 tier');
      await enter(tester, 'Selling price', '250');
      await scrollTo(tester, find.widgetWithText(FilledButton, 'Add product'));
      await tester.tap(find.widgetWithText(FilledButton, 'Add product'));
      await settle(tester);
      expect(find.text('Tiffin Box (3 tier)'), findsOneWidget);

      // Duplicate code is refused with an inline message.
      await tester.tap(find.text('Add product'));
      await settle(tester);
      await enter(tester, 'Product code *', 'tb-01');
      await enter(tester, 'Product name *', 'Other');
      await scrollTo(tester, find.widgetWithText(FilledButton, 'Add product'));
      await tester.tap(find.widgetWithText(FilledButton, 'Add product'));
      await settle(tester);
      expect(find.text('Already used by Tiffin Box (3 tier)'), findsOneWidget);
      await tester.pageBack();
      await settle(tester);

      // Record a purchase of 20.
      await tester.tap(find.text('Purchase'));
      await settle(tester);
      await tester.tap(find.text('New purchase'));
      await settle(tester);
      await tester.tap(find.text('Supplier *'));
      await settle(tester);
      await tester.tap(find.text('Add new supplier'));
      await settle(tester);
      await enter(tester, 'Supplier name *', 'Sri Murugan Steels');
      await tester.tap(find.widgetWithText(FilledButton, 'Add supplier'));
      await settle(tester);
      expect(find.text('Sri Murugan Steels'), findsOneWidget);
      await tester.tap(find.text('Add item'));
      await settle(tester);
      await tester.tap(find.text('Tiffin Box (3 tier)'));
      await settle(tester);
      await enter(tester, 'Quantity bought *', '20');
      await enter(tester, 'Rate *', '180');
      await settle(tester);
      expect(find.text('3600'), findsOneWidget, reason: 'total is calculated');
      await scrollTo(tester, find.text('Add to purchase'));
      await tester.tap(find.text('Add to purchase'));
      await settle(tester);
      await tester.tap(find.text('Save purchase'));
      await settle(tester);
      expect(find.text('Sri Murugan Steels'), findsOneWidget);
      expect(find.text('₹3,600'), findsWidgets);

      // Sell 2.
      await tester.tap(find.text('Sale'));
      await settle(tester);
      await tester.tap(find.text('New sale'));
      await settle(tester);
      await tester.tap(find.text('Add item'));
      await settle(tester);
      await tester.tap(find.text('Tiffin Box (3 tier)'));
      await settle(tester);
      expect(find.text('20 pcs'), findsOneWidget, reason: 'available stock is shown');
      await enter(tester, 'Quantity sold *', '25');
      await scrollTo(tester, find.text('Add to sale'));
      await tester.tap(find.text('Add to sale'));
      await settle(tester);
      expect(find.text('Only 20 pcs in stock'), findsOneWidget);
      await enter(tester, 'Quantity sold *', '2');
      // The product has no number yet: type it here, and it is kept.
      await enter(tester, 'Number', '12');
      await scrollTo(tester, find.text('Add to sale'));
      await tester.tap(find.text('Add to sale'));
      await settle(tester);
      await tester.tap(find.text('Tiffin Box (3 tier)'));
      await settle(tester);
      expect(find.widgetWithText(TextFormField, '12'), findsOneWidget);
      await scrollTo(tester, find.text('Update item'));
      await tester.tap(find.text('Update item'));
      await settle(tester);
      await tester.tap(find.text('Add customer details (optional)'));
      await settle(tester);
      await tester.tap(find.text('Save sale'));
      await settle(tester);
      expect(find.text('₹500'), findsWidgets);

      // Stock is now 18.
      await tester.tap(find.text('Stock').last);
      await settle(tester);
      expect(find.text('18'), findsOneWidget);
      expect(find.text('No. 12'), findsOneWidget, reason: 'number typed on the sale is saved on the product');
      expect(find.text("Today's sales\n1 bill"), findsOneWidget);
      expect(find.text('₹500'), findsNWidgets(2), reason: 'today and this month');

      // Product detail and More tab render.
      await tester.tap(find.text('Tiffin Box (3 tier)'));
      await settle(tester);
      expect(find.text('In stock'), findsOneWidget);
      expect(find.text('₹180 / piece'), findsWidgets, reason: 'average and last cost');
      await scrollTo(tester, find.text('Bought from Sri Murugan Steels'));
      expect(find.text('Sold'), findsOneWidget);
      expect(find.text('Stock 18'), findsOneWidget);
      expect(find.text('Stock 20'), findsOneWidget);
      await tester.pageBack();
      await settle(tester);
      // Reports tab: sales, profit and top seller for this month.
      await tester.tap(find.text('Reports'));
      await settle(tester);
      expect(find.text('₹500'), findsWidgets, reason: 'sales this month');
      expect(find.text('₹140'), findsOneWidget, reason: 'profit = 500 - 2 x 180');
      await scrollTo(tester, find.text('All products: bought, sold, profit'));
      expect(find.text('2 pcs sold'), findsOneWidget);
      await tester.tap(find.text('All products: bought, sold, profit'));
      await settle(tester);
      expect(find.text('Product report'), findsOneWidget);
      await tester.pageBack();
      await settle(tester);

      await tester.tap(find.text('More'));
      await settle(tester);
      await tester.tap(find.text('Suppliers'));
      await settle(tester);
      await tester.tap(find.text('Sri Murugan Steels'));
      await settle(tester);
      expect(find.text('Total ₹3,600'), findsOneWidget);
      await tester.pageBack();
      await settle(tester);
      await tester.pageBack();
      await settle(tester);
      await tester.ensureVisible(find.text('Stock adjustments'));
      await settle(tester);
      await tester.tap(find.text('Stock adjustments'));
      await settle(tester);
      expect(find.text('No adjustments'), findsOneWidget);

    });
  }
}

/// Scrolls a labelled form field into view, then types into it.
Future<void> enter(WidgetTester tester, String label, String text) async {
  final field = find.widgetWithText(TextFormField, label);
  await scrollTo(tester, field);
  await tester.enterText(field, text);
}

/// Scrolls the top-most list until [finder] is built and visible.
Future<void> scrollTo(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    // Scroll the page's list, not the Scrollable inside a text field.
    final lists = find.byWidgetPredicate((w) => w is ListView || w is SingleChildScrollView);
    final scrollable = find.descendant(of: lists.last, matching: find.byType(Scrollable)).first;
    await tester.scrollUntilVisible(finder, 150, scrollable: scrollable);
  }
  // Centre it, so a snack bar at the bottom edge can't cover it.
  await Scrollable.ensureVisible(tester.element(finder.first), alignment: 0.5);
  await tester.pumpAndSettle();
}

/// Lets real database futures complete, then settles animations.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump(const Duration(milliseconds: 50));
  }
  await tester.pumpAndSettle();
}
