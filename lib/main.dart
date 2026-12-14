import 'package:flutter/material.dart';

import 'umkm_app.dart';
import 'umkm_theme.dart';

void main() {
  runApp(const UmkmGoApp());
}

class UmkmGoApp extends StatelessWidget {
  const UmkmGoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'UMKM.go',
      debugShowCheckedModeBanner: false,
      theme: UmkmTheme.light,
      home: const UmkmApp(),
    );
  }
}
