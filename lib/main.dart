import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'data/database.dart';
import 'state/app_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting();
  final database = await AppDatabase.open();
  final store = AppStore(database);
  await store.load();
  runApp(
    ChangeNotifierProvider.value(value: store, child: const InventoryApp()),
  );
}
