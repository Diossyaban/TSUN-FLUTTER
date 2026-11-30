import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import 'app.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_effects.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // DateFormat('dd MMM yyyy', 'id') is used across the app; load the symbols
  // before the first frame so no screen can race the localization delegate.
  await initializeDateFormatting('id');
  Intl.defaultLocale = 'id';

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
      systemNavigationBarColor: AppColors.bg,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  await _configureBlurBudget();

  runApp(const ProviderScope(child: EmployeeApp()));
}

/// Risk R1 — devices with less than 3 GB of RAM get the reduced blur budget.
Future<void> _configureBlurBudget() async {
  try {
    final info = DeviceInfoPlugin();
    final android = await info.androidInfo;
    if (android.isLowRamDevice || android.physicalRamSize < 3072) {
      AppEffects.reduceBlur = true;
    }
  } catch (_) {
    // not an Android device (or plugin unavailable) — keep full quality
  }
}
