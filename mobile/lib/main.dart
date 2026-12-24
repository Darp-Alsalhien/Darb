import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'app/app.dart';
import 'app/di.dart';
import 'app/theme/darb_fonts.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  DarbFonts.registerLicenses();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  await configureDependencies();
  runApp(const DarbApp());
}
