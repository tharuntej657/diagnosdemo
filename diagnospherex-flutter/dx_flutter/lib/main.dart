import 'package:flutter/material.dart';
import 'glass.dart';
import 'screens/auth.dart';
import 'screens/shell.dart';
import 'screens/welcome.dart';
import 'state.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  Tilt.start();
  runApp(const DxApp());
}

class DxApp extends StatelessWidget {
  const DxApp({super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: app,
        builder: (_, __) => MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'DiagnoSphereX',
          theme: buildTheme(Brightness.light),
          darkTheme: buildTheme(Brightness.dark),
          themeMode: app.theme,
          builder: (c, child) => Backdrop(child: child),
          home: AnimatedSwitcher(
            duration: const Duration(milliseconds: 600),
            switchInCurve: Curves.easeOutCubic,
            child: [const Welcome(key: ValueKey(0)), const AuthScreen(key: ValueKey(1)), const Shell(key: ValueKey(2))][app.stage],
          ),
        ),
      );
}
