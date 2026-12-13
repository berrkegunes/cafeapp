import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_fonts/google_fonts.dart';
import 'firebase_options.dart';
import 'splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const CafeApp());
}

// Dark Espresso Premium Theme
const kDark = Color(0xFF120B09);
const kEspresso = Color(0xFF1C100D);
const kCoffee = Color(0xFF8B5E3C);
const kMocha = Color(0xFFB5896B);
const kLatte = Color(0xFFD7BFAF);
const kCream = Color(0xFFF5E9DD);
const kCard = Color(0xFF241713);
const kCardSoft = Color(0xFF2D1D18);
const kGold = Color(0xFFD6A354);
const kMint = Color(0xFF35D07F);
const kSoftRed = Color(0xFFFF6B6B);

class CafeApp extends StatelessWidget {
  const CafeApp({super.key});

  @override
  Widget build(BuildContext context) {
    final baseTheme = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: kCoffee,
        brightness: Brightness.dark,
        primary: kCoffee,
        secondary: kGold,
        surface: kCard,
        background: kDark,
      ),
    );

    return MaterialApp(
      title: 'Cafe & Restoran Finder',
      debugShowCheckedModeBanner: false,
      theme: baseTheme.copyWith(
        scaffoldBackgroundColor: kDark,
        // BURASI DEĞİŞTİ: Poppins yerine çok daha elit ve modern olan Outfit fontuna geçtik
        textTheme: GoogleFonts.outfitTextTheme(baseTheme.textTheme).apply(
          bodyColor: kCream,
          displayColor: kCream,
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.transparent,
          foregroundColor: kCream,
          elevation: 0,
          centerTitle: false,
          titleTextStyle: GoogleFonts.outfit(
            color: kCream,
            fontSize: 20,
            fontWeight: FontWeight.w900,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: kCoffee,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            textStyle: GoogleFonts.outfit(
              fontWeight: FontWeight.w900,
              fontSize: 15,
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: kCardSoft.withOpacity(.92),
          hintStyle: TextStyle(
            color: kLatte.withOpacity(.58),
            fontWeight: FontWeight.w500,
          ),
          labelStyle: TextStyle(
            color: kLatte.withOpacity(.75),
            fontWeight: FontWeight.w600,
          ),
          prefixIconColor: kGold,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide(color: Colors.white.withOpacity(.06)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: kGold, width: 1.3),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: kSoftRed, width: 1.2),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: kSoftRed, width: 1.2),
          ),
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: kCard.withOpacity(.86),
          indicatorColor: kGold.withOpacity(.16),
          elevation: 0,
          height: 72,
          labelTextStyle: WidgetStateProperty.resolveWith(
            (states) => GoogleFonts.outfit(
              fontSize: 12,
              fontWeight: states.contains(WidgetState.selected)
                  ? FontWeight.w900
                  : FontWeight.w600,
              color: states.contains(WidgetState.selected)
                  ? kCream
                  : kLatte.withOpacity(.62),
            ),
          ),
          iconTheme: WidgetStateProperty.resolveWith(
            (states) => IconThemeData(
              size: states.contains(WidgetState.selected) ? 26 : 24,
              color: states.contains(WidgetState.selected)
                  ? kGold
                  : kLatte.withOpacity(.62),
            ),
          ),
        ),
        snackBarTheme: SnackBarThemeData(
          backgroundColor: kCardSoft,
          behavior: SnackBarBehavior.floating,
          contentTextStyle: GoogleFonts.outfit(
            color: kCream,
            fontWeight: FontWeight.w700,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      home: const SplashScreen(),
    );
  }
}