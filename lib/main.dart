import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'views/home_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final primaryPink = const Color(0xFFFF6FA3);
    final softYellow = const Color(0xFFFFF3C4);

    final colorScheme = ColorScheme.fromSeed(
      seedColor: primaryPink,
      primary: primaryPink,
      secondary: softYellow,
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MyTasks',
      theme: ThemeData(
        colorScheme: colorScheme,
        scaffoldBackgroundColor: const Color(0xFFFFF8FB),
        appBarTheme: AppBarTheme(
          backgroundColor: primaryPink,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
        ),
        textTheme: GoogleFonts.poppinsTextTheme(Theme.of(context).textTheme).apply(
          bodyColor: Colors.black87,
          displayColor: Colors.black87,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryPink,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
      ),
      home: const HomePage(),
    );
  }
}
