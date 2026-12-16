import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/theme.dart';
import 'state/app_store.dart';
import 'ui/home_shell.dart';

class InventoryApp extends StatelessWidget {
  const InventoryApp({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    return MaterialApp(
      title: 'Shop Stock',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: store.themeMode,
      home: store.ready
          ? const HomeShell()
          : const Scaffold(body: Center(child: CircularProgressIndicator())),
    );
  }
}
