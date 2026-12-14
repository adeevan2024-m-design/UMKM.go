import 'package:flutter/material.dart';

import 'backend/app_config.dart';
import 'umkm_app.dart';
import 'umkm_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  String? backendStartupError;
  try {
    await AppConfig.initializeSupabase();
  } on Exception catch (error) {
    backendStartupError =
        'Supabase gagal diinisialisasi (${error.runtimeType}).';
  }
  runApp(UmkmGoApp(backendStartupError: backendStartupError));
}

class UmkmGoApp extends StatelessWidget {
  const UmkmGoApp({super.key, this.backendStartupError});

  final String? backendStartupError;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'UMKM.go',
      debugShowCheckedModeBanner: false,
      theme: UmkmTheme.light,
      home: UmkmApp(backendStartupError: backendStartupError),
    );
  }
}
