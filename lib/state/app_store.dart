import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:material_ui/material_ui.dart';

import '../data/adjustment_repository.dart';
import '../data/backup.dart';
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
import 'biometrics.dart';

/// Central app state. Screens read data through the repositories and listen
/// to this store; every write bumps [revision] so open lists reload.
class AppStore extends ChangeNotifier {
  AppStore(this.database, {this.biometrics = const Biometrics()})
    : settings = SettingsRepository(database.db),
      shops = ShopRepository(database.db),
      products = ProductRepository(database.db),
      suppliers = SupplierRepository(database.db),
      purchases = PurchaseRepository(database.db),
      sales = SaleRepository(database.db),
      adjustments = AdjustmentRepository(database.db),
      insights = InsightsRepository(database.db),
      reports = ReportRepository(database.db),
      backup = BackupService(database.db);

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
  final BackupService backup;
  final Biometrics biometrics;

  int _revision = 0;
  int get revision => _revision;

  ThemeMode _themeMode = ThemeMode.system;
  ThemeMode get themeMode => _themeMode;

  /// App language: 'en' or 'ta'. Only the app's own labels change; names
  /// typed by the user are always shown as typed.
  String _language = 'en';
  String get language => _language;

  Shop? _shop;
  Shop? get shop => _shop;

  bool _ready = false;
  bool get ready => _ready;

  // App lock. The PIN is kept only as a salted hash, in settings, which are
  // not part of backups: a restored phone starts without a lock.
  String? _pinHash;
  bool _fingerprint = false;
  bool _locked = false;

  /// Whether a PIN has been set.
  bool get lockEnabled => _pinHash != null;

  /// Whether the lock screen also offers fingerprint unlock.
  bool get fingerprintUnlock => lockEnabled && _fingerprint;

  /// Whether the lock screen is showing.
  bool get locked => _locked;

  Future<void> load() async {
    final mode = await settings.get('theme_mode');
    _themeMode = ThemeMode.values.firstWhere(
      (m) => m.name == mode,
      orElse: () => ThemeMode.system,
    );
    final lang = await settings.get('language');
    _language = lang == 'ta' ? 'ta' : 'en';
    _shop = await shops.get();
    _pinHash = await settings.get('lock_pin');
    _fingerprint = await settings.get('lock_fingerprint') == '1';
    _locked = lockEnabled;
    _ready = true;
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await settings.set('theme_mode', mode.name);
    _themeMode = mode;
    notifyListeners();
  }

  Future<void> setLanguage(String language) async {
    await settings.set('language', language);
    _language = language;
    // Bump the revision too, so lists that format dates reload in the new language.
    changed();
  }

  Future<void> saveShop(Shop shop) async {
    await shops.save(shop);
    _shop = await shops.get();
    changed();
  }

  /// Replaces all data with a backup, then reloads the shop and every screen.
  Future<void> restoreBackup(Backup b) async {
    await backup.restore(b);
    _shop = await shops.get();
    changed();
  }

  static String _hashPin(String pin, String salt) =>
      '$salt:${sha256.convert(utf8.encode('$salt$pin'))}';

  bool checkPin(String pin) {
    final hash = _pinHash;
    if (hash == null) return true;
    return _hashPin(pin, hash.substring(0, hash.indexOf(':'))) == hash;
  }

  /// Sets or changes the PIN; turns the lock on. Does not lock right away.
  Future<void> setPin(String pin) async {
    final random = Random.secure();
    final salt = base64Url.encode([for (var i = 0; i < 12; i++) random.nextInt(256)]);
    final hash = _hashPin(pin, salt);
    await settings.set('lock_pin', hash);
    _pinHash = hash;
    notifyListeners();
  }

  Future<void> turnOffLock() async {
    await settings.remove('lock_pin');
    await settings.remove('lock_fingerprint');
    _pinHash = null;
    _fingerprint = false;
    _locked = false;
    notifyListeners();
  }

  Future<void> setFingerprintUnlock(bool on) async {
    await settings.set('lock_fingerprint', on ? '1' : '0');
    _fingerprint = on;
    notifyListeners();
  }

  /// Shows the lock screen, if a PIN is set.
  void lock() {
    if (!lockEnabled || _locked) return;
    _locked = true;
    notifyListeners();
  }

  /// Unlocks if [pin] is right.
  bool unlockWithPin(String pin) {
    if (!checkPin(pin)) return false;
    _unlock();
    return true;
  }

  /// Unlocks with the phone's fingerprint or, unless [biometricOnly], its
  /// screen lock (for a forgotten PIN).
  Future<bool> unlockWithPhone(String reason, {required bool biometricOnly}) async {
    final ok = await biometrics.authenticate(reason, biometricOnly: biometricOnly);
    if (ok) _unlock();
    return ok;
  }

  void _unlock() {
    if (!_locked) return;
    _locked = false;
    notifyListeners();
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
