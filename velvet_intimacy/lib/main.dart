import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/age_gate_screen.dart';
import 'screens/intro_screen.dart';
import 'screens/main_shell.dart';
import 'screens/pin_lock_screen.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  final appState = AppState();
  await appState.init();

  runApp(VelvetApp(appState: appState));
}

class VelvetApp extends StatelessWidget {
  final AppState appState;

  const VelvetApp({super.key, required this.appState});

  @override
  Widget build(BuildContext context) {
    return AppStateScope(
      state: appState,
      child: AnimatedBuilder(
        animation: appState,
        builder: (context, _) {
          Widget home;
          if (!appState.hasSeenIntro) {
            home = const IntroScreen();
          } else if (!appState.isAgeVerified) {
            home = const AgeGateScreen();
          } else if (!appState.isUnlocked) {
            home = const PinLockScreen();
          } else {
            home = const MainShell();
          }

          return MaterialApp(
            title: appState.appDisplayTitle,
            debugShowCheckedModeBanner: false,
            theme: VelvetTheme.build(),
            builder: (context, child) {
              return Directionality(
                textDirection:
                    appState.isRtl ? TextDirection.rtl : TextDirection.ltr,
                child: child ?? const SizedBox.shrink(),
              );
            },
            home: AnimatedSwitcher(
              duration: const Duration(milliseconds: 350),
              child: KeyedSubtree(
                key: ValueKey('${home.runtimeType}_${appState.languageCode}'),
                child: home,
              ),
            ),
          );
        },
      ),
    );
  }
}