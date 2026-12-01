import 'package:material_ui/material_ui.dart';

import 'brand.dart';
import 'screens/home_shell.dart';
import 'theme.dart';

class GymDeskApp extends StatelessWidget {
  const GymDeskApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: Brand.appName,
      debugShowCheckedModeBanner: false,
      theme: buildDeskTheme(),
      home: const HomeShell(),
    );
  }
}
