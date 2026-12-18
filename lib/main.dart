import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'providers/catalog.dart';
import 'providers/workspace.dart';
import 'screens/home.dart';
import 'screens/welcome.dart';
import 'services/account.dart';
import 'widgets/hardware.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final catalog = Catalog(prefs);
  await Future.wait([catalog.init(), Account.init()]);
  runApp(PCraft(prefs, catalog));
  unawaited(catalog.refresh());
}

class PCraft extends StatelessWidget {
  final SharedPreferences prefs;
  final Catalog catalog;
  const PCraft(this.prefs, this.catalog, {super.key});
  @override
  Widget build(BuildContext context) => MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => Settings(prefs)),
      ChangeNotifierProvider.value(value: catalog),
    ],
    child: Consumer<Settings>(
      builder: (c, s, _) => StreamBuilder(
        stream: Account.auth?.onAuthStateChange,
        builder: (c, snapshot) {
          final user = Account.auth?.currentUser;
          final active = user != null || s.guest;
          final id = user?.id ?? 'guest';
          final dark = s.dark;
          final scheme =
              ColorScheme.fromSeed(
                seedColor: blue,
                brightness: dark ? Brightness.dark : Brightness.light,
              ).copyWith(
                primary: dark
                    ? const Color(0xff7bb4ff)
                    : const Color(0xff125ada),
                surface: dark
                    ? const Color(0xff0a1120)
                    : const Color(0xfff4f7fd),
              );
          return ChangeNotifierProvider(
            key: ValueKey('workspace.$id'),
            create: (_) => Workspace(prefs, owner: id),
            child: MaterialApp(
              title: 'PCraft',
              debugShowCheckedModeBanner: false,
              supportedLocales: const [
                Locale('kk'),
                Locale('ru'),
                Locale('en'),
              ],
              locale: Locale(['kk', 'ru', 'en'][s.lang]),
              localizationsDelegates: GlobalMaterialLocalizations.delegates,
              theme: ThemeData(
                colorScheme: scheme,
                useMaterial3: true,
                scaffoldBackgroundColor: scheme.surface,
                appBarTheme: AppBarTheme(
                  backgroundColor: scheme.surface,
                  surfaceTintColor: Colors.transparent,
                ),
                cardTheme: CardThemeData(
                  color: dark ? const Color(0xff131f33) : Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                navigationBarTheme: NavigationBarThemeData(
                  backgroundColor: dark
                      ? const Color(0xff101b2e)
                      : Colors.white,
                  indicatorColor: blue.withValues(alpha: .24),
                  height: 69,
                  labelTextStyle: const WidgetStatePropertyAll(
                    TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                  ),
                ),
                inputDecorationTheme: InputDecorationTheme(
                  filled: true,
                  fillColor: dark ? const Color(0xff152237) : Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
                filledButtonTheme: FilledButtonThemeData(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xff145bed),
                    foregroundColor: Colors.white,
                    minimumSize: const Size(50, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),
                outlinedButtonTheme: OutlinedButtonThemeData(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(50, 46),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),
              ),
              home: active ? const Home() : const Welcome(),
            ),
          );
        },
      ),
    ),
  );
}
