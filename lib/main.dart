import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/colors.dart';
import 'core/theme.dart';
import 'screens/auth/pin_login_screen.dart';
import 'screens/auth/pin_setup_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/welcome/welcome_screen.dart';
import 'state/auth_controller.dart';
import 'state/settings_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const PoojaChantApp(),
    ),
  );
}

class PoojaChantApp extends ConsumerStatefulWidget {
  const PoojaChantApp({super.key});

  @override
  ConsumerState<PoojaChantApp> createState() => _PoojaChantAppState();
}

class _PoojaChantAppState extends ConsumerState<PoojaChantApp> {
  bool _enteredWelcome = false;

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(settingsProvider.select((s) => s.themeMode));
    final autoLock = ref.watch(settingsProvider.select((s) => s.autoLock));
    final auth = ref.watch(authProvider);
    ref.read(authProvider.notifier).autoLockEnabled = autoLock;

    if (!auth.isLoggedIn && _enteredWelcome) {
      _enteredWelcome = false;
    }

    Widget home;
    if (!auth.initialized) {
      home = const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    } else if (auth.needsSetup) {
      home = const PinSetupScreen();
    } else if (!auth.isLoggedIn) {
      home = const PinLoginScreen();
    } else if (!_enteredWelcome) {
      home = WelcomeScreen(
        onEnter: () => setState(() => _enteredWelcome = true),
      );
    } else {
      home = const HomeScreen();
    }

    return MaterialApp(
      title: 'Sharanam',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      builder: (context, child) {
        final bg = context.appColors.background;
        return ColoredBox(
          color: bg,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: child ?? const SizedBox.shrink(),
            ),
          ),
        );
      },
      home: home,
    );
  }
}
