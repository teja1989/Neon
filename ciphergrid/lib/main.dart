import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme.dart';
import 'ui/screens/hub_screen.dart';

void main() {
  runApp(
    const ProviderScope(
      child: CipherGridApp(),
    ),
  );
}

/// Root application widget.
final class CipherGridApp extends StatelessWidget {
  const CipherGridApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CipherGrid',
      debugShowCheckedModeBanner: false,
      theme: cipherTheme,
      home: const HubScreen(),
    );
  }
}
