import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'services/bake_store.dart';
import 'theme/bake_theme.dart';

void main() {
  runApp(const BakeGoApp());
}

class BakeGoApp extends StatefulWidget {
  const BakeGoApp({super.key});

  @override
  State<BakeGoApp> createState() => _BakeGoAppState();
}

class _BakeGoAppState extends State<BakeGoApp> {
  final BakeStore _store = BakeStore();

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _store,
      builder: (_, __) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'BAKE GO',
        theme: buildBakeTheme(),
        home: HomeScreen(store: _store),
      ),
    );
  }
}