import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'main.dart';
import 'premium_ui.dart';
import 'entry_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  @override
  void initState() {
    super.initState();

    Timer(const Duration(milliseconds: 3300), () {
      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 700),
          pageBuilder: (_, animation, __) {
            return FadeTransition(
              opacity: animation,
              child: const EntryScreen(),
            );
          },
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kDark,
      body: PremiumBackground(
        safeArea: false,
        child: Stack(
          children: [
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0, -0.25),
                    radius: 1.1,
                    colors: [
                      kCoffee.withOpacity(.34),
                      kEspresso.withOpacity(.96),
                      kDark,
                    ],
                  ),
                ),
              ),
            ),

            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _coffeeAnimation(), // FarkEtmez ismiyle özdeşleşen efsanevi kahve animasyonu
                  gap(34),
                  _brandText(),
                  gap(14),
                  _tagline(),
                  gap(42),
                  _loadingBar(),
                ],
              ),
            ),

            Positioned(
              bottom: 34,
              left: 0,
              right: 0,
              child: Text(
                'Powered by EBM Studio', // STÜDYO ADI GÜNCELLENDİ
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: kLatte.withOpacity(.45),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: .5,
                ),
              ).animate().fadeIn(delay: 900.ms, duration: 700.ms),
            ),
          ],
        ),
      ),
    );
  }

  Widget _coffeeAnimation() {
    return SizedBox(
      height: 190,
      width: 190,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            height: 172,
            width: 172,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: kGold.withOpacity(.08),
              border: Border.all(
                color: kGold.withOpacity(.12),
                width: 1.4,
              ),
            ),
          )
              .animate(onPlay: (controller) => controller.repeat(reverse: true))
              .scale(
                begin: const Offset(.94, .94),
                end: const Offset(1.04, 1.04),
                duration: 1700.ms,
                curve: Curves.easeInOut,
              ),

          _steam(left: 68, delay: 0),
          _steam(left: 92, delay: 180),
          _steam(left: 116, delay: 360),

          Container(
            height: 104,
            width: 104,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [kGold, kCoffee, Color(0xFF6B3F28)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(34),
              boxShadow: [
                BoxShadow(
                  color: kGold.withOpacity(.24),
                  blurRadius: 36,
                  offset: const Offset(0, 18),
                ),
              ],
            ),
            child: const Icon(
              Icons.local_cafe_rounded,
              color: Colors.white,
              size: 58,
            ),
          )
              .animate()
              .fadeIn(duration: 550.ms)
              .scale(
                begin: const Offset(.72, .72),
                end: const Offset(1, 1),
                duration: 650.ms,
                curve: Curves.easeOutBack,
              )
              .then()
              .shimmer(
                duration: 1300.ms,
                color: Colors.white.withOpacity(.26),
              ),

          Positioned(
            bottom: 22,
            child: Container(
              height: 8,
              width: 94,
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(.28),
                borderRadius: BorderRadius.circular(99),
              ),
            )
                .animate()
                .fadeIn(delay: 350.ms, duration: 400.ms)
                .scaleX(begin: .55, end: 1),
          ),
        ],
      ),
    );
  }

  Widget _steam({
    required double left,
    required int delay,
  }) {
    return Positioned(
      top: 22,
      left: left,
      child: Container(
        height: 48,
        width: 10,
        decoration: BoxDecoration(
          color: kCream.withOpacity(.42),
          borderRadius: BorderRadius.circular(99),
        ),
      )
          .animate(onPlay: (controller) => controller.repeat())
          .fadeIn(delay: delay.ms, duration: 350.ms)
          .moveY(
            begin: 24,
            end: -20,
            delay: delay.ms,
            duration: 1550.ms,
            curve: Curves.easeOut,
          )
          .fadeOut(
            delay: (delay + 650).ms,
            duration: 700.ms,
          )
          .scaleX(
            begin: .7,
            end: 1.6,
            delay: delay.ms,
            duration: 1550.ms,
          ),
    );
  }

  Widget _brandText() {
    return Column(
      children: [
        Text(
          'FarkEtmez', // UYGULAMA ADI GÜNCELLENDİ
          textAlign: TextAlign.center,
          style: TextStyle(
            color: kCream,
            fontSize: 36, // Yeni font ile daha çarpıcı durması için hafif büyütüldü
            fontWeight: FontWeight.w900,
            letterSpacing: -.8,
            shadows: [
              Shadow(
                color: kGold.withOpacity(.28),
                blurRadius: 22,
              ),
            ],
          ),
        )
            .animate()
            .fadeIn(delay: 450.ms, duration: 650.ms)
            .slideY(begin: .18, curve: Curves.easeOutCubic),

        gap(6),

        Container(
          height: 3,
          width: 94,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [kGold, kCoffee],
            ),
            borderRadius: BorderRadius.circular(99),
          ),
        )
            .animate()
            .fadeIn(delay: 720.ms, duration: 500.ms)
            .scaleX(begin: .2, end: 1),
      ],
    );
  }

  Widget _tagline() {
    return Text(
      'Canlı Stok & Mekan Radarı', // Slogan yeni isme uygun olarak güçlendirildi
      textAlign: TextAlign.center,
      style: TextStyle(
        color: kLatte.withOpacity(.78),
        fontSize: 14,
        fontWeight: FontWeight.w700,
        letterSpacing: .4,
      ),
    )
        .animate()
        .fadeIn(delay: 850.ms, duration: 650.ms)
        .slideY(begin: .20);
  }

  Widget _loadingBar() {
    return Column(
      children: [
        SizedBox(
          width: 150,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              minHeight: 5,
              backgroundColor: Colors.white.withOpacity(.08),
              valueColor: const AlwaysStoppedAnimation<Color>(kGold),
            ),
          ),
        ),
        gap(12),
        Text(
          'Canlı stok sistemi hazırlanıyor...',
          style: TextStyle(
            color: kLatte.withOpacity(.54),
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    )
        .animate()
        .fadeIn(delay: 1100.ms, duration: 600.ms);
  }
}

Widget gap(double h) => SizedBox(height: h);
Widget gapW(double w) => SizedBox(width: w);