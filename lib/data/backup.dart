import 'dart:convert';

import 'package:sqflite/sqflite.dart';

import 'app_exception.dart';
import 'database.dart';
import 'stock_ledger.dart';

/// What a backup file contains, shown before restoring it.
class BackupInfo {
  const BackupInfo({
    required this.createdAt,
    required this.shopName,
    required this.products,
    required this.purchases,
    required this.sales,
  });

  final DateTime createdAt;
  final String? shopName;
  final int products;
  final int purchases;
  final int sales;
}

/// A parsed, checked backup, ready to restore.
class Backup {
  Backup._(this.info, this._tables);

  final BackupInfo info;
  final Map<String, List<Map<String, Object?>>> _tables;
}

/// Saves all shop data to one JSON file and restores it.
///
/// The file holds every row of the data tables. Device settings (theme,
/// language, app lock) are not included, so a restore never locks anyone
/// out or changes how the phone is set up.
class BackupService {
  BackupService(this._db);

  final Database _db;

  // The app's old name; kept so backups from earlier versions still restore.
  static const String appId = 'shop-stock';
  static const int formatVersion = 1;

  /// Data tables, parents before children (insert order). Deleting runs in
  /// reverse so foreign keys always hold.
  static const List<String> tables = [
    'shop',
    'products',
    'suppliers',
    'purchases',
    'purchase_lines',
    'sales',
    'sale_lines',
    'adjustments',
  ];

  /// The whole shop as JSON text.
  Future<String> export() async {
    final data = <String, Object?>{
      'app': appId,
      'format': formatVersion,
      'schemaVersion': AppDatabase.schemaVersion,
      'createdAt': DateTime.now().toIso8601String(),
      'tables': {
        for (final t in tables) t: await _db.query(t, orderBy: t == 'shop' ? null : 'id'),
      },
    };
    return const JsonEncoder.withIndent(' ').convert(data);
  }

  /// Reads and checks a backup file. Throws [AppException] if it is not a
  /// backup from this app, or is from a newer version of the app.
  Future<Backup> parse(String text) async {
    Object? json;
    try {
      json = jsonDecode(text);
    } on FormatException {
      throw AppException((t) => t.errNotABackup);
    }
    if (json is! Map || json['app'] != appId || json['tables'] is! Map) {
      throw AppException((t) => t.errNotABackup);
    }
    final format = json['format'];
    final schema = json['schemaVersion'];
    if (format is! int || schema is! int || format > formatVersion || schema > AppDatabase.schemaVersion) {
      throw AppException((t) => t.errBackupTooNew);
    }
    final rawTables = json['tables'] as Map;
    final result = <String, List<Map<String, Object?>>>{};
    for (final table in tables) {
      final columns = await _columns(table);
      final rows = rawTables[table] ?? const [];
      if (rows is! List) throw AppException((t) => t.errNotABackup);
      result[table] = [
        for (final r in rows)
          if (r is Map)
            // Keep only known columns, so a damaged or edited file can't
            // inject anything into the SQL.
            {for (final c in columns) if (r.containsKey(c)) c: r[c] as Object?}
          else
            throw AppException((t) => t.errNotABackup),
      ];
    }
    final shop = result['shop']!;
    return Backup._(
      BackupInfo(
        createdAt: DateTime.tryParse('${json['createdAt']}') ?? DateTime.fromMillisecondsSinceEpoch(0),
        shopName: shop.isEmpty ? null : shop.first['name'] as String?,
        products: result['products']!.length,
        purchases: result['purchases']!.length,
        sales: result['sales']!.length,
      ),
      result,
    );
  }

  /// Replaces all shop data with [backup], in one transaction: if anything
  /// in the file is inconsistent, nothing on the phone changes.
  Future<void> restore(Backup backup) async {
    try {
      await _db.transaction((tx) async {
        for (final table in tables.reversed) {
          await tx.delete(table);
        }
        for (final table in tables) {
          for (final row in backup._tables[table]!) {
            await tx.insert(table, row);
          }
        }
        // The restored history must explain every stock number.
        final ids = await tx.query('products', columns: ['id']);
        await StockLedger.ensureNeverNegative(tx, ids.map((r) => r['id'] as int));
      });
    } on AppException {
      rethrow;
    } on DatabaseException {
      // Missing required values, broken links between rows, and so on.
      throw AppException((t) => t.errBackupDamaged);
    }
  }

  Future<List<String>> _columns(String table) async {
    final rows = await _db.rawQuery('PRAGMA table_info($table)');
    return rows.map((r) => r['name'] as String).toList();
  }
}
