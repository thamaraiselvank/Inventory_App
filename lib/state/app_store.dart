import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/settings_repository.dart';

/// Central app state. Screens read data through the repositories and listen
/// to this store; every write bumps [revision] so open lists reload.
class AppStore extends ChangeNotifier {
  AppStore(this.database) : settings = SettingsRepository(database.db);

  final AppDatabase database;
  final SettingsRepository settings;

  int _revision = 0;
  int get revision => _revision;

  ThemeMode _themeMode = ThemeMode.system;
  ThemeMode get themeMode => _themeMode;

  bool _ready = false;
  bool get ready => _ready;

  Future<void> load() async {
    final mode = await settings.get('theme_mode');
    _themeMode = ThemeMode.values.firstWhere(
      (m) => m.name == mode,
      orElse: () => ThemeMode.system,
    );
    _ready = true;
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await settings.set('theme_mode', mode.name);
    _themeMode = mode;
    notifyListeners();
  }

  /// Call after any data change so screens refresh.
  void changed() {
    _revision++;
    notifyListeners();
  }
}
