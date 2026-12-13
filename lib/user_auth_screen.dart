import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'main.dart';
import 'premium_ui.dart';
import 'main_screen.dart';
import 'user_onboarding_screen.dart';

class UserAuthScreen extends StatefulWidget {
  const UserAuthScreen({super.key});

  @override
  State<UserAuthScreen> createState() => _UserAuthScreenState();
}

class _UserAuthScreenState extends State<UserAuthScreen> {
  bool isLogin = true;
  final _formKey = GlobalKey<FormState>();

  String fullName = '';
  String email = '';
  String password = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kDark,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: kCream,
        centerTitle: true,
        title: Text(
          isLogin ? 'Giriş Yap' : 'Kayıt Ol',
          style: const TextStyle(
            color: kCream,
            fontWeight: FontWeight.w900,
            fontSize: 18,
          ),
        ),
      ),
      body: PremiumBackground(
        scrollable: true,
        padding: const EdgeInsets.fromLTRB(22, 12, 22, 28),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _brandHeader().animate().fadeIn(duration: 420.ms).slideY(begin: .08),
              gap(26),
              GlassCard(
                animated: true,
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _formHeader(),
                    gap(22),
                    _fields(),
                    gap(24),
                    PremiumButton(
                      text: isLogin ? 'Giriş Yap' : 'Kayıt Ol',
                      icon: Icons.arrow_forward_rounded,
                      onTap: _submit,
                    ),
                    gap(14),
                    _toggleMode(),
                    gap(20),
                    premiumDivider('veya şununla devam et'),
                    gap(20),
                    Row(
                      children: [
                        Expanded(
                          child: _socialButton(
                            label: 'Google',
                            icon: Icons.g_mobiledata_rounded,
                            iconColor: Colors.redAccent,
                          ),
                        ),
                        gapW(14),
                        Expanded(
                          child: _socialButton(
                            label: 'Apple',
                            icon: Icons.apple_rounded,
                            iconColor: kCream,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _brandHeader() {
    return Column(
      children: [
        appLogoBox(size: 84),
        gap(18),
        AppText.title(
          isLogin ? 'Tekrar Hoş Geldiniz' : 'Aramıza Katılın',
          size: 27,
          align: TextAlign.center,
        ),
        gap(8),
        AppText.body(
          isLogin
              ? 'Favori mekanlarınızı keşfetmeye devam edin.'
              : 'Kişisel zevklerinize göre mekan önerileri alın.',
          align: TextAlign.center,
        ),
      ],
    );
  }

  Widget _formHeader() {
    return Row(
      children: [
        IconBox(
          icon: isLogin ? Icons.login_rounded : Icons.person_add_alt_1_rounded,
          color: kGold,
          size: 50,
        ),
        gapW(12),
        Expanded(
          child: AppText.title(
            isLogin ? 'Hesabına giriş yap' : 'Yeni hesap oluştur',
            size: 19,
          ),
        ),
      ],
    );
  }

  Widget _fields() {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      child: Column(
        key: ValueKey<bool>(isLogin),
        children: [
          if (!isLogin) ...[
            PremiumFormField(
              hint: 'Ad Soyad',
              icon: Icons.person_rounded,
              onSaved: (val) => fullName = val!,
              validator: (val) {
                if (val == null || val.trim().isEmpty) {
                  return 'Ad Soyad boş bırakılamaz';
                }
                if (!RegExp(r'^[a-zA-ZğüşıöçĞÜŞİÖÇ\s]+$').hasMatch(val)) {
                  return 'Lütfen sadece harf kullanın';
                }
                if (val.trim().length < 3) {
                  return 'Çok kısa bir isim girdiniz';
                }
                return null;
              },
            ),
            gap(14),
          ],
          PremiumFormField(
            hint: 'E-posta Adresi',
            icon: Icons.email_rounded,
            keyboardType: TextInputType.emailAddress,
            onSaved: (val) => email = val!,
            validator: (val) {
              if (val == null || val.trim().isEmpty) {
                return 'E-posta boş bırakılamaz';
              }
              if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(val)) {
                return 'Geçerli bir e-posta adresi girin';
              }
              return null;
            },
          ),
          gap(14),
          PremiumFormField(
            hint: 'Şifre',
            icon: Icons.lock_rounded,
            obscureText: true,
            onSaved: (val) => password = val!,
            validator: (val) {
              if (val == null || val.isEmpty) {
                return 'Şifre boş bırakılamaz';
              }
              if (val.length < 6) {
                return 'Şifre en az 6 karakter olmalıdır';
              }
              return null;
            },
          ),
        ],
      ),
    );
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => isLogin ? const MainScreen() : const UserOnboardingScreen(),
        ),
        (route) => false,
      );
    }
  }

  Widget _toggleMode() {
    return TextButton(
      onPressed: () {
        setState(() {
          isLogin = !isLogin;
          _formKey.currentState?.reset();
        });
      },
      child: RichText(
        textAlign: TextAlign.center,
        text: TextSpan(
          style: TextStyle(
            color: kLatte.withOpacity(.70),
            fontSize: 13,
          ),
          children: [
            TextSpan(
              text: isLogin ? 'Hesabınız yok mu? ' : 'Zaten hesabınız var mı? ',
            ),
            TextSpan(
              text: isLogin ? 'Hemen kayıt olun' : 'Giriş yapın',
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                color: kGold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _socialButton({
    required String label,
    required IconData icon,
    required Color iconColor,
  }) {
    return OutlinedButton.icon(
      onPressed: () {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const MainScreen()),
          (route) => false,
        );
      },
      icon: Icon(icon, color: iconColor, size: 24),
      label: Text(
        label,
        style: const TextStyle(
          color: kCream,
          fontWeight: FontWeight.w900,
          fontSize: 13,
        ),
      ),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 14),
        side: BorderSide(color: Colors.white.withOpacity(.08)),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        backgroundColor: kCardSoft.withOpacity(.72),
      ),
    );
  }
}

Widget gap(double h) => SizedBox(height: h);
Widget gapW(double w) => SizedBox(width: w);