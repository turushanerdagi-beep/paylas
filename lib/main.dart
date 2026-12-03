import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'editor.dart';
import 'home.dart';
import 'manage.dart';
import 'reklam.dart';
import 'state.dart';
import 'templates.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await app.load();
  Reklam.baslat();
  runApp(const PaylasApp());
}

ThemeData _theme(Brightness b) => ThemeData(
      useMaterial3: true,
      brightness: b,
      fontFamily: GoogleFonts.poppins().fontFamily,
      colorScheme: ColorScheme.fromSeed(seedColor: mor, brightness: b),
      scaffoldBackgroundColor:
          b == Brightness.light ? krem : const Color(0xFF131B2E),
    );

class PaylasApp extends StatelessWidget {
  const PaylasApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) => MaterialApp(
        title: 'PAYLAŞ',
        debugShowCheckedModeBanner: false,
        themeMode: app.dark ? ThemeMode.dark : ThemeMode.light,
        theme: _theme(Brightness.light),
        darkTheme: _theme(Brightness.dark),
        builder: (ctx, child) => MediaQuery(
          data: MediaQuery.of(ctx)
              .copyWith(textScaler: TextScaler.linear(app.scale)),
          child: child!,
        ),
        home: const Shell(),
      ),
    );
  }
}

class Shell extends StatefulWidget {
  const Shell({super.key});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int index = 0;

  void _select(int i) {
    if (i == 2) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => EditorPage(design: blankDesign()),
        ),
      );
      return;
    }
    setState(() => index = i);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: index,
        children: const [
          HomePage(),
          TemplatesPage(),
          SizedBox.shrink(),
          DesignsPage(),
          SettingsPage(),
        ],
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const ReklamSeridi(),
          NavigationBar(
        selectedIndex: index,
        onDestinationSelected: _select,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Ana Sayfa'),
          NavigationDestination(icon: Icon(Icons.grid_view_outlined), label: 'Şablonlar'),
          NavigationDestination(icon: Icon(Icons.add_circle, size: 34), label: 'Oluştur'),
          NavigationDestination(icon: Icon(Icons.folder_outlined), label: 'Tasarımlar'),
          NavigationDestination(icon: Icon(Icons.settings_outlined), label: 'Ayarlar'),
        ],
      ),
        ],
      ),
    );
  }
}
