import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'main.dart';
import 'premium_ui.dart';
import 'main_screen.dart';
import 'business_dashboard_screen.dart';

class EntryScreen extends StatefulWidget {
  const EntryScreen({super.key});

  @override
  State<EntryScreen> createState() => _EntryScreenState();
}

class _EntryScreenState extends State<EntryScreen> {
  bool isBusiness = false;
  bool isLoginMode = true;
  bool isLoading = false;
  bool rememberMe = true; 

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _ageController = TextEditingController();

  final _ownerNameController = TextEditingController();
  final _businessNameController = TextEditingController();
  final _inviteKeyController = TextEditingController();

  Future<void> _handleAuth() async {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      _showSnackBar('Lütfen e-posta ve şifre alanlarını doldurun.');
      return;
    }

    if (!isLoginMode && !isBusiness) {
      if (_firstNameController.text.isEmpty || _lastNameController.text.isEmpty || _ageController.text.isEmpty) {
        _showSnackBar('Lütfen ad, soyad ve yaş bilgilerinizi eksiksiz girin.');
        return;
      }
    }

    if (!isLoginMode && isBusiness) {
      if (_ownerNameController.text.isEmpty || _businessNameController.text.isEmpty || _inviteKeyController.text.isEmpty) {
        _showSnackBar('Lütfen işletme, sahip ve kayıt anahtarı bilgilerini doldurun.');
        return;
      }
    }

    setState(() => isLoading = true);

    try {
      if (isLoginMode) {
        final userCredential = await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );

        if (isBusiness) {
          final busDoc = await FirebaseFirestore.instance.collection('businesses').doc(userCredential.user!.uid).get();
          if (busDoc.exists) {
            final busData = busDoc.data() as Map<String, dynamic>;
            _navigateTo(BusinessDashboardScreen(businessId: userCredential.user!.uid, businessName: busData['name'] ?? 'İşletmem'));
          } else {
            await FirebaseAuth.instance.signOut();
            _showSnackBar('Bu hesap bir işletmeye ait değil.');
          }
        } else {
          _navigateTo(const MainScreen());
        }
      } else {
        if (isBusiness) {
          final inviteKey = _inviteKeyController.text.trim();
          final keyDoc = await FirebaseFirestore.instance.collection('registration_keys').doc(inviteKey).get();

          if (!keyDoc.exists || keyDoc.data()?['isUsed'] == true) {
            _showSnackBar('Geçersiz veya kullanılmış Kayıt Anahtarı!');
            setState(() => isLoading = false);
            return;
          }

          final userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
            email: _emailController.text.trim(),
            password: _passwordController.text.trim(),
          );

          await FirebaseFirestore.instance.collection('registration_keys').doc(inviteKey).update({
            'isUsed': true,
            'usedBy': userCredential.user!.uid,
            'usedAt': FieldValue.serverTimestamp(),
          });

          await FirebaseFirestore.instance.collection('businesses').doc(userCredential.user!.uid).set({
            'name': _businessNameController.text.trim(),
            'ownerName': _ownerNameController.text.trim(),
            'email': _emailController.text.trim(),
            'type': 'cafe',
            'city': 'Kocaeli',
            'district': 'Darıca',
            'createdAt': FieldValue.serverTimestamp(),
          });

          _navigateTo(BusinessDashboardScreen(businessId: userCredential.user!.uid, businessName: _businessNameController.text.trim()));
        } else {
          final userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
            email: _emailController.text.trim(),
            password: _passwordController.text.trim(),
          );

          await FirebaseFirestore.instance.collection('customers').doc(userCredential.user!.uid).set({
            'firstName': _firstNameController.text.trim(),
            'lastName': _lastNameController.text.trim(),
            'age': _ageController.text.trim(),
            'email': _emailController.text.trim(),
            'createdAt': FieldValue.serverTimestamp(),
          });

          _navigateTo(const MainScreen());
        }
      }
    } on FirebaseAuthException catch (e) {
      _showSnackBar(e.message ?? 'Bir hata oluştu.');
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  void _showSnackBar(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  void _navigateTo(Widget screen) {
    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => screen), (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kDark,
      body: PremiumBackground(
        scrollable: true,
        padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
        child: Column(
          children: [
            gap(16),
            _brandArea().animate().fadeIn(duration: 420.ms).slideY(begin: .08),
            gap(26),
            GlassCard(
              animated: true,
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _roleSwitcher(),
                  gap(24),
                  _modeHeader(),
                  gap(18),
                  _fields(),
                  
                  if (isLoginMode) ...[
                    gap(20), 
                    _rememberMeCheckbox(),
                    gap(24), 
                  ] else ...[
                    gap(24),
                  ],
                  
                  _mainButton(),
                  gap(14),
                  _modeToggle(),
                  if (!isBusiness) ...[
                    gap(18),
                    premiumDivider('VEYA'),
                    gap(18),
                    _guestButton(),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _brandArea() {
    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            Container(
              height: 128,
              width: 128,
              decoration: BoxDecoration(shape: BoxShape.circle, color: kGold.withOpacity(.08)),
            ),
            appLogoBox(size: 86),
          ],
        ),
        gap(18),
        // DEĞİŞİKLİK: Cafe & Restoran yazısı yepyeni ve premium FarkEtmez tasarımıyla değiştirildi
        Text(
          'FarkEtmez',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: kCream,
            fontSize: 36,
            fontWeight: FontWeight.w900,
            letterSpacing: -.8,
            shadows: [
              Shadow(
                color: kGold.withOpacity(.2),
                blurRadius: 16,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _roleSwitcher() {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(.18),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withOpacity(.06)),
      ),
      child: Row(
        children: [
          Expanded(
            child: _roleTab(
              title: 'Müşteri',
              icon: Icons.explore_rounded,
              active: !isBusiness,
              onTap: () => setState(() => isBusiness = false),
            ),
          ),
          gapW(6),
          Expanded(
            child: _roleTab(
              title: 'İşletme',
              icon: Icons.storefront_rounded,
              active: isBusiness,
              onTap: () => setState(() => isBusiness = true),
            ),
          ),
        ],
      ),
    );
  }

  Widget _roleTab({required String title, required IconData icon, required bool active, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.symmetric(vertical: 13),
        decoration: BoxDecoration(
          gradient: active ? const LinearGradient(colors: [kGold, kCoffee]) : null,
          color: active ? null : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: active ? Colors.white : kLatte.withOpacity(.65), size: 18),
            gapW(7),
            Text(title, style: TextStyle(color: active ? Colors.white : kLatte.withOpacity(.75), fontWeight: FontWeight.w900, fontSize: 13)),
          ],
        ),
      ),
    );
  }

  Widget _modeHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText.title(isLoginMode ? 'Tekrar hoş geldiniz' : 'Yeni hesap oluştur', size: 23),
      ],
    );
  }

  Widget _fields() {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      child: Column(
        key: ValueKey('${isBusiness}_$isLoginMode'),
        children: [
          if (!isLoginMode && isBusiness) ...[
            PremiumInput(controller: _ownerNameController, hint: 'İşletme sahibinin adı soyadı', icon: Icons.person_rounded),
            gap(12),
            PremiumInput(controller: _businessNameController, hint: 'Resmi işletme adı', icon: Icons.storefront_rounded),
            gap(12),
            PremiumInput(controller: _inviteKeyController, hint: 'Özel kayıt anahtarı', icon: Icons.vpn_key_rounded),
            gap(12),
          ],
          
          if (!isLoginMode && !isBusiness) ...[
            Row(
              children: [
                Expanded(child: PremiumInput(controller: _firstNameController, hint: 'Adınız', icon: Icons.person_outline_rounded)),
                gapW(12),
                Expanded(child: PremiumInput(controller: _lastNameController, hint: 'Soyadınız', icon: Icons.badge_rounded)),
              ],
            ),
            gap(12),
            PremiumInput(controller: _ageController, hint: 'Yaşınız', icon: Icons.cake_rounded, keyboardType: TextInputType.number),
            gap(12),
          ],

          PremiumInput(controller: _emailController, hint: 'E-posta adresi', icon: Icons.email_rounded, keyboardType: TextInputType.emailAddress),
          gap(12),
          PremiumInput(controller: _passwordController, hint: 'Şifre', icon: Icons.lock_rounded, obscureText: true),
        ],
      ),
    );
  }

  Widget _rememberMeCheckbox() {
    return GestureDetector(
      onTap: () => setState(() => rememberMe = !rememberMe),
      child: Row(
        children: [
          Container(
            height: 20, width: 20,
            decoration: BoxDecoration(
              color: rememberMe ? kGold : Colors.transparent,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: rememberMe ? kGold : kLatte.withOpacity(.5)),
            ),
            child: rememberMe ? const Icon(Icons.check_rounded, size: 14, color: Colors.white) : null,
          ),
          gapW(10),
          Text('Beni Hatırla', style: TextStyle(color: kCream.withOpacity(.8), fontSize: 13, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _mainButton() {
    return PremiumButton(
      text: isLoading ? 'Bekleyin...' : isLoginMode ? 'Giriş Yap' : 'Kayıt Ol',
      icon: isLoading ? null : Icons.arrow_forward_rounded,
      onTap: isLoading ? null : _handleAuth,
    );
  }

  Widget _modeToggle() {
    return TextButton(
      onPressed: () => setState(() => isLoginMode = !isLoginMode),
      child: Text(
        isLoginMode ? 'Hesabınız yok mu? Şimdi kayıt olun' : 'Zaten hesabınız var mı? Giriş yapın',
        textAlign: TextAlign.center,
        style: const TextStyle(color: kGold, fontWeight: FontWeight.w900, fontSize: 13),
      ),
    );
  }

  Widget _guestButton() {
    return SizedBox(
      height: 56,
      child: OutlinedButton.icon(
        onPressed: () => _navigateTo(const MainScreen()),
        icon: const Icon(Icons.person_search_rounded, color: kGold),
        label: const Text('Misafir Olarak Devam Et', style: TextStyle(color: kCream, fontSize: 14, fontWeight: FontWeight.w900)),
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: Colors.white.withOpacity(.08)),
          backgroundColor: kCardSoft.withOpacity(.72),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(19)),
        ),
      ),
    );
  }
}

Widget gap(double h) => SizedBox(height: h);
Widget gapW(double w) => SizedBox(width: w);