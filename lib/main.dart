import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'glass.dart';
import 'screens/auth.dart';
import 'screens/shell.dart';
import 'screens/welcome.dart';
import 'state.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Edge-to-edge: the liquid backdrop runs behind the status and navigation bars.
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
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
      builder: (c, child) {
        final dark = Theme.of(c).brightness == Brightness.dark;
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: (dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
              .copyWith(
                statusBarColor: Colors.transparent,
                systemNavigationBarColor: Colors.transparent,
                systemNavigationBarContrastEnforced: false,
              ),
          child: Backdrop(child: child),
        );
      },
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 600),
        switchInCurve: Curves.easeOutCubic,
        transitionBuilder: (child, animation) => SlideTransition(
          position:
              Tween<Offset>(
                begin: const Offset(0, .035),
                end: Offset.zero,
              ).animate(
                CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
              ),
          child: child,
        ),
        child: [
          const Welcome(key: ValueKey(0)),
          const AuthScreen(key: ValueKey(1)),
          const Shell(key: ValueKey(2)),
        ][app.stage],
      ),
    ),
  );
}
