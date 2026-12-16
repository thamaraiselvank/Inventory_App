import 'package:flutter_test/flutter_test.dart';
import 'package:inventory_app/data/settings_repository.dart';

import 'helpers.dart';

void main() {
  test('creates all tables', () async {
    final db = await openTestDatabase();
    final rows = await db.db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'table' ORDER BY name",
    );
    final names = rows.map((r) => r['name']).toSet();
    expect(
      names,
      containsAll([
        'settings',
        'shop',
        'products',
        'suppliers',
        'purchases',
        'purchase_lines',
        'sales',
        'sale_lines',
        'adjustments',
      ]),
    );
    await db.close();
  });

  test('settings store and overwrite values', () async {
    final db = await openTestDatabase();
    final settings = SettingsRepository(db.db);
    expect(await settings.get('theme_mode'), isNull);
    await settings.set('theme_mode', 'dark');
    await settings.set('theme_mode', 'light');
    expect(await settings.get('theme_mode'), 'light');
    await db.close();
  });
}
