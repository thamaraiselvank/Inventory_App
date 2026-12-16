import 'package:material_ui/material_ui.dart';

import '../data/adjustment_repository.dart';
import '../data/database.dart';
import '../data/sale_repository.dart';
import '../data/insights_repository.dart';
import '../data/models.dart';
import '../data/product_repository.dart';
import '../data/purchase_repository.dart';
import '../data/report_repository.dart';
import '../data/settings_repository.dart';
import '../data/shop_repository.dart';
import '../data/supplier_repository.dart';

/// Central app state. Screens read data through the repositories and listen
/// to this store; every write bumps [revision] so open lists reload.
class AppStore extends ChangeNotifier {
  AppStore(this.database)
      : settings = SettingsRepository(database.db),
        shops = ShopRepository(database.db),
        products = ProductRepository(database.db),
        suppliers = SupplierRepository(database.db),
        purchases = PurchaseRepository(database.db),
        sales = SaleRepository(database.db),
        adjustments = AdjustmentRepository(database.db),
        insights = InsightsRepository(database.db),
        reports = ReportRepository(database.db);

  final AppDatabase database;
  final SettingsRepository settings;
  final ShopRepository shops;
  final ProductRepository products;
  final SupplierRepository suppliers;
  final PurchaseRepository purchases;
  final SaleRepository sales;
  final AdjustmentRepository adjustments;
  final InsightsRepository insights;
  final ReportRepository reports;

  int _revision = 0;
  int get revision => _revision;

  ThemeMode _themeMode = ThemeMode.system;
  ThemeMode get themeMode => _themeMode;

  Shop? _shop;
  Shop? get shop => _shop;

  bool _ready = false;
  bool get ready => _ready;

  Future<void> load() async {
    final mode = await settings.get('theme_mode');
    _themeMode = ThemeMode.values.firstWhere(
      (m) => m.name == mode,
      orElse: () => ThemeMode.system,
    );
    _shop = await shops.get();
    _ready = true;
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await settings.set('theme_mode', mode.name);
    _themeMode = mode;
    notifyListeners();
  }

  Future<void> saveShop(Shop shop) async {
    await shops.save(shop);
    _shop = await shops.get();
    changed();
  }

  /// Runs a write and then refreshes listening screens.
  Future<T> write<T>(Future<T> Function() action) async {
    final result = await action();
    changed();
    return result;
  }

  /// Call after any data change so screens refresh.
  void changed() {
    _revision++;
    notifyListeners();
  }
}
