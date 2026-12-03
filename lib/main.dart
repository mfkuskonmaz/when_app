import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app/app.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'features/settings/data/settings_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('tr_TR');
  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides : [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const WhenApp(),
    ),
  );
}