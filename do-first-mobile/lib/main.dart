import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';

/// 🔥 ROUTE OBSERVER (WAJIB)
final RouteObserver<ModalRoute<void>> routeObserver =
    RouteObserver<ModalRoute<void>>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://mymglxqozigxjktoxcuh.supabase.co',
    anonKey: 'sb_publishable_thYro08AQQCWjk1KhPQeaQ_cknIUEGE',
  );

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );

  runApp(const DoFirstApp());
}

class DoFirstApp extends StatelessWidget {
  const DoFirstApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DoFirst',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,

      /// 🔥 INI FIX NYA
      navigatorObservers: [routeObserver],

      home: const SplashScreen(),
    );
  }
}