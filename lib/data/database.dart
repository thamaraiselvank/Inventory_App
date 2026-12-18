import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Opens the on-device SQLite database and owns the schema.
///
/// Conventions:
/// * money columns end in `_paise` (int, exact)
/// * quantity columns end in `_milli` (int, thousandths of the stock unit)
/// * dates are 'yyyy-MM-dd' text; timestamps are ISO-8601 text
class AppDatabase {
  AppDatabase._(this.db);

  final Database db;

  /// 1: first release. 2: product number (`products.item_no`) and the shop
  /// name in Tamil (`shop.name_ta`). 3: purchase price typed on the product
  /// (`products.cost_price_paise`).
  static const int schemaVersion = 3;
  static const String fileName = 'inventory.db';

  /// Opens (and creates or migrates) the database. Tests pass a [factory]
  /// (sqflite_common_ffi) and [path] `inMemoryDatabasePath`.
  static Future<AppDatabase> open({DatabaseFactory? factory, String? path}) async {
    final f = factory ?? databaseFactory;
    final dbPath = path ?? p.join(await f.getDatabasesPath(), fileName);
    final db = await f.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: schemaVersion,
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: (db, version) => _create(db),
        onUpgrade: _upgrade,
      ),
    );
    return AppDatabase._(db);
  }

  Future<void> close() => db.close();

  static Future<void> _upgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE products ADD COLUMN item_no TEXT');
      await db.execute('ALTER TABLE shop ADD COLUMN name_ta TEXT');
    }
    if (oldVersion < 3) {
      await db.execute(
        'ALTER TABLE products ADD COLUMN cost_price_paise INTEGER CHECK (cost_price_paise >= 0)',
      );
    }
  }

  static Future<void> _create(Database db) async {
    final batch = db.batch();

    batch.execute('''
      CREATE TABLE settings (
        key   TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )''');

    batch.execute('''
      CREATE TABLE shop (
        id         INTEGER PRIMARY KEY CHECK (id = 1),
        name       TEXT NOT NULL,
        name_ta    TEXT,
        owner_name TEXT,
        phone      TEXT,
        address    TEXT,
        gst_no     TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )''');

    batch.execute('''
      CREATE TABLE products (
        id                  INTEGER PRIMARY KEY AUTOINCREMENT,
        code                TEXT NOT NULL,
        code_norm           TEXT NOT NULL UNIQUE,
        item_no             TEXT,
        name                TEXT NOT NULL,
        name_norm           TEXT NOT NULL,
        size                TEXT,
        category            TEXT,
        unit                TEXT NOT NULL,
        opening_milli       INTEGER NOT NULL DEFAULT 0 CHECK (opening_milli >= 0),
        selling_price_paise INTEGER CHECK (selling_price_paise >= 0),
        cost_price_paise    INTEGER CHECK (cost_price_paise >= 0),
        low_stock_milli     INTEGER CHECK (low_stock_milli >= 0),
        active              INTEGER NOT NULL DEFAULT 1,
        created_at          TEXT NOT NULL,
        updated_at          TEXT NOT NULL
      )''');
    batch.execute('CREATE INDEX idx_products_name ON products(name_norm)');

    batch.execute('''
      CREATE TABLE suppliers (
        id         INTEGER PRIMARY KEY AUTOINCREMENT,
        name       TEXT NOT NULL,
        name_norm  TEXT NOT NULL UNIQUE,
        phone      TEXT,
        address    TEXT,
        notes      TEXT,
        active     INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )''');

    batch.execute('''
      CREATE TABLE purchases (
        id          INTEGER PRIMARY KEY AUTOINCREMENT,
        date        TEXT NOT NULL,
        supplier_id INTEGER NOT NULL REFERENCES suppliers(id),
        bill_no     TEXT,
        notes       TEXT,
        created_at  TEXT NOT NULL,
        updated_at  TEXT NOT NULL
      )''');
    batch.execute('CREATE INDEX idx_purchases_date ON purchases(date)');

    batch.execute('''
      CREATE TABLE purchase_lines (
        id           INTEGER PRIMARY KEY AUTOINCREMENT,
        purchase_id  INTEGER NOT NULL REFERENCES purchases(id) ON DELETE CASCADE,
        product_id   INTEGER NOT NULL REFERENCES products(id),
        qty_milli    INTEGER NOT NULL CHECK (qty_milli > 0),
        price_basis  TEXT NOT NULL CHECK (price_basis IN ('unit', 'kg')),
        weight_milli INTEGER CHECK (weight_milli > 0),
        rate_paise   INTEGER NOT NULL CHECK (rate_paise >= 0),
        total_paise  INTEGER NOT NULL CHECK (total_paise >= 0)
      )''');
    batch.execute('CREATE INDEX idx_purchase_lines_product ON purchase_lines(product_id)');

    batch.execute('''
      CREATE TABLE sales (
        id             INTEGER PRIMARY KEY AUTOINCREMENT,
        date           TEXT NOT NULL,
        customer_name  TEXT,
        customer_phone TEXT,
        bill_no        TEXT,
        notes          TEXT,
        created_at     TEXT NOT NULL,
        updated_at     TEXT NOT NULL
      )''');
    batch.execute('CREATE INDEX idx_sales_date ON sales(date)');

    batch.execute('''
      CREATE TABLE sale_lines (
        id          INTEGER PRIMARY KEY AUTOINCREMENT,
        sale_id     INTEGER NOT NULL REFERENCES sales(id) ON DELETE CASCADE,
        product_id  INTEGER NOT NULL REFERENCES products(id),
        qty_milli   INTEGER NOT NULL CHECK (qty_milli > 0),
        rate_paise  INTEGER NOT NULL CHECK (rate_paise >= 0),
        total_paise INTEGER NOT NULL CHECK (total_paise >= 0)
      )''');
    batch.execute('CREATE INDEX idx_sale_lines_product ON sale_lines(product_id)');

    batch.execute('''
      CREATE TABLE adjustments (
        id         INTEGER PRIMARY KEY AUTOINCREMENT,
        date       TEXT NOT NULL,
        product_id INTEGER NOT NULL REFERENCES products(id),
        qty_milli  INTEGER NOT NULL CHECK (qty_milli <> 0),
        reason     TEXT NOT NULL,
        notes      TEXT,
        created_at TEXT NOT NULL
      )''');
    batch.execute('CREATE INDEX idx_adjustments_product ON adjustments(product_id)');

    await batch.commit(noResult: true);
  }
}
