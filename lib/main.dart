import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'app.dart';
import 'data/gym_database.dart';
import 'state/gym_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (Platform.isWindows || Platform.isLinux) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  final database = GymDatabase();
  final desk = GymController(database);
  await desk.load();

  runApp(
    ChangeNotifierProvider<GymController>.value(
      value: desk,
      child: const GymDeskApp(),
    ),
  );
}
