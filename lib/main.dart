// Borsiyab entry point: RTL Dari/Pashto app with light/dark themes.
import 'package:material_ui/material_ui.dart';

import 'detail_wizard.dart';
import 'screens.dart';
import 'store.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final state = AppState();
  runApp(BorsiyabApp(state: state));
  await state.init();
}

class BorsiyabApp extends StatelessWidget {
  final AppState state;
  const BorsiyabApp({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final themeMode = switch (state.themeModeName) {
          'light' => ThemeMode.light,
          'dark' => ThemeMode.dark,
          _ => ThemeMode.system,
        };
        return AppScope(
          state: state,
          child: MaterialApp(
            title: 'بورسیه‌یاب',
            debugShowCheckedModeBanner: false,
            locale: Locale(state.lang),
            supportedLocales: const [Locale('fa'), Locale('ps')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            theme: lightTheme(),
            darkTheme: darkTheme(),
            themeMode: themeMode,
            home: !state.ready
                ? const Scaffold(
                    body: Center(child: CircularProgressIndicator()))
                : state.onboardingDone
                    ? const ShellScreen()
                    : const OnboardingScreen(),
          ),
        );
      },
    );
  }
}
