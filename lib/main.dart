import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'screens.dart';

const night = Color(0xFF0B1D3A);
const panel = Color(0xFF15294D);
const ivory = Color(0xFFF3F6FF);
const gold = Color(0xFFE9B949);
const grass = Color(0xFF1F8A5B);

void main() => runApp(const FootballApp());

class FootballApp extends StatelessWidget {
  const FootballApp({super.key});
  @override
  Widget build(BuildContext context) {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
          seedColor: gold, brightness: Brightness.dark, primary: gold, surface: night),
      scaffoldBackgroundColor: night,
    );
    return MaterialApp(
      title: 'تاریخ فوتبال',
      debugShowCheckedModeBanner: false,
      locale: const Locale('fa'),
      supportedLocales: const [Locale('fa')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: base.copyWith(textTheme: GoogleFonts.vazirmatnTextTheme(base.textTheme)),
      home: const Home(),
    );
  }
}

class Home extends StatelessWidget {
  const Home({super.key});
  @override
  Widget build(BuildContext context) => DefaultTabController(
        length: 2,
        child: Scaffold(
          appBar: AppBar(
            backgroundColor: night,
            title: const Text('تاریخ فوتبال',
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 28)),
            bottom: const TabBar(
              indicatorColor: gold,
              indicatorWeight: 4,
              tabs: [Tab(text: 'ستاره‌ها'), Tab(text: 'شب‌های ماندگار')],
            ),
          ),
          body: const TabBarView(children: [PlayersGrid(), MatchList()]),
        ),
      );
}
