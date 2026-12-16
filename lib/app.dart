import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/theme.dart';
import 'state/app_store.dart';
import 'ui/home_shell.dart';
import 'ui/setup/shop_form_screen.dart';

class InventoryApp extends StatelessWidget {
  const InventoryApp({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final Widget home;
    if (!store.ready) {
      home = const Scaffold(body: Center(child: CircularProgressIndicator()));
    } else if (store.shop == null) {
      home = const ShopFormScreen(firstRun: true);
    } else {
      home = const HomeShell();
    }
    return MaterialApp(
      title: 'Shop Stock',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: store.themeMode,
      home: home,
    );
  }
}
