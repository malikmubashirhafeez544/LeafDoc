import 'package:material_ui/material_ui.dart';

import 'data/scan_store.dart';
import 'screens/main_shell.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ScanStore.instance.initialize();
  runApp(const LeafDocApp());
}

class LeafDocApp extends StatelessWidget {
  const LeafDocApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LeafDoc',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const MainShell(),
    );
  }
}
