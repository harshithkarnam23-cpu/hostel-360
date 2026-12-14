import 'package:hostel_360/pages/app_shell.dart';
import 'package:hostel_360/pages/netid_page.dart';
import 'package:hostel_360/services/ad_service.dart';
import 'package:hostel_360/services/screen_security.dart';
import 'package:hostel_360/services/session_service.dart';
import 'package:material_ui/material_ui.dart';

/// App-wide theme mode controller updated from [ProfilePage].
final ValueNotifier<ThemeMode> appThemeMode = ValueNotifier(ThemeMode.system);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  ScreenSecurity.initListener();
  final savedNetId = await SessionService.getLoggedInNetId();
  appThemeMode.value = await SessionService.getThemeMode();
  runApp(MyApp(initialNetId: savedNetId));
  AdService.init();
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.initialNetId});

  final String? initialNetId;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: appThemeMode,
      builder: (context, mode, _) {
        return MaterialApp(
          title: 'Hostel 360',
          debugShowCheckedModeBanner: false,
          scrollBehavior: const _NoStretchScrollBehavior(),
          themeMode: mode,
          theme: ThemeData(
            useMaterial3: false,
            brightness: Brightness.light,
            scaffoldBackgroundColor: const Color(0xFFF4F1EA),
            cardColor: const Color(0xFFFFFDF8),
            dividerColor: const Color(0xFFDAD2C4),
            splashFactory: InkRipple.splashFactory,
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF1F1D1A),
              onPrimary: Color(0xFFFFFDF8),
              secondary: Color(0xFF282570),
              onSecondary: Colors.white,
              surface: Color(0xFFFFFDF8),
              onSurface: Color(0xFF1C1917),
            ),
            appBarTheme: const AppBarTheme(
              elevation: 2,
              shadowColor: Colors.black26,
              backgroundColor: Color(0xFFFFFDF8),
              foregroundColor: Color(0xFF1C1917),
            ),
            cardTheme: const CardThemeData(
              elevation: 2,
              color: Color(0xFFFFFDF8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(2)),
                side: BorderSide(color: Color(0xFFDAD2C4)),
              ),
            ),
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                elevation: 2,
                backgroundColor: const Color(0xFF1F1D1A),
                foregroundColor: const Color(0xFFFFFDF8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            filledButtonTheme: FilledButtonThemeData(
              style: FilledButton.styleFrom(
                elevation: 2,
                backgroundColor: const Color(0xFF1F1D1A),
                foregroundColor: const Color(0xFFFFFDF8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ),
          darkTheme: ThemeData(
            useMaterial3: false,
            brightness: Brightness.dark,
            scaffoldBackgroundColor: const Color(0xFF11100F),
            cardColor: const Color(0xFF1B1917),
            dividerColor: const Color(0xFF2E2A26),
            splashFactory: InkRipple.splashFactory,
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFFF5F2EB),
              onPrimary: Color(0xFF141210),
              secondary: Color(0xFF6366F1),
              onSecondary: Colors.white,
              surface: Color(0xFF1B1917),
              onSurface: Color(0xFFF5F2EB),
            ),
            appBarTheme: const AppBarTheme(
              elevation: 2,
              shadowColor: Colors.black54,
              backgroundColor: Color(0xFF1A1816),
              foregroundColor: Color(0xFFF5F2EB),
            ),
            cardTheme: const CardThemeData(
              elevation: 2,
              color: Color(0xFF1B1917),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(2)),
                side: BorderSide(color: Color(0xFF2E2A26)),
              ),
            ),
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                elevation: 2,
                backgroundColor: const Color(0xFFF5F2EB),
                foregroundColor: const Color(0xFF141210),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            filledButtonTheme: FilledButtonThemeData(
              style: FilledButton.styleFrom(
                elevation: 2,
                backgroundColor: const Color(0xFFF5F2EB),
                foregroundColor: const Color(0xFF141210),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ),
          home: initialNetId != null
              ? AppShell(netId: initialNetId!)
              : const NetIdPage(),
          routes: {
            '/netid': (_) => const NetIdPage(),
          },
        );
      },
    );
  }
}

class _NoStretchScrollBehavior extends MaterialScrollBehavior {
  const _NoStretchScrollBehavior();

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    return child;
  }

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    return const ClampingScrollPhysics();
  }
}
