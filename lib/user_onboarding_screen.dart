import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'main.dart';
import 'premium_ui.dart';
import 'main_screen.dart';

class UserOnboardingScreen extends StatefulWidget {
  const UserOnboardingScreen({super.key});

  @override
  State<UserOnboardingScreen> createState() => _UserOnboardingScreenState();
}

class _UserOnboardingScreenState extends State<UserOnboardingScreen> {
  final List<String> selectedMoods = [];
  String selectedDiet = 'Yok';

  final List<String> moods = [
    'Sessiz Sakin',
    'Canlı Müzik',
    'Deniz Manzaralı',
    'Loş Işık',
    'Ders Çalışmaya Uygun',
    'Arkadaş Grubu',
    'Evcil Hayvan Dostu',
    'Hızlı Servis',
  ];

  final List<String> diets = ['Yok', 'Vegan', 'Vejetaryen', 'Glutensiz'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kDark,
      body: PremiumBackground(
        safeArea: true,
        child: Column(
          children: [
            _topBar(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(22, 10, 22, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _introCard().animate().fadeIn(duration: 420.ms).slideY(begin: .08),
                    gap(24),
                    const SectionHeader(
                      icon: Icons.tune_rounded,
                      title: 'Nasıl ortamları seversin?',
                      subtitle: 'Seçimlerine göre sana daha uygun mekanları öne çıkaracağız.',
                    ),
                    gap(16),
                    _moodWrap(),
                    gap(34),
                    const SectionHeader(
                      icon: Icons.eco_rounded,
                      title: 'Diyet tercihin var mı?',
                      subtitle: 'Menü önerilerinde bu tercihini dikkate alabiliriz.',
                    ),
                    gap(16),
                    ...diets.map((diet) => _dietTile(diet)),
                  ],
                ),
              ),
            ),
            _bottomButton(),
          ],
        ),
      ),
    );
  }

  Widget _topBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 14, 22, 8),
      child: Row(
        children: [
          Expanded(
            child: AppText.title(
              'Seni Tanıyalım',
              size: 27,
            ).animate().fadeIn(duration: 420.ms).slideX(begin: -.08),
          ),
          TextButton(
            onPressed: _finishOnboarding,
            child: const Text(
              'Geç',
              style: TextStyle(
                color: kGold,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _introCard() {
    return GlassCard(
      padding: const EdgeInsets.all(22),
      child: Row(
        children: [
          const IconBox(
            icon: Icons.auto_awesome_rounded,
            color: kGold,
            size: 68,
            iconSize: 34,
          ),
          gapW(16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText.title('Akıllı mekan önerileri', size: 18),
                gap(5),
                AppText.body(
                  'Uygulama senin tarzını öğrendikçe keşif ekranın daha iyi hale gelir.',
                  size: 12,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _moodWrap() {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: List.generate(moods.length, (index) {
        final mood = moods[index];
        final selected = selectedMoods.contains(mood);

        return premiumChip(
          label: mood,
          selected: selected,
          icon: selected ? Icons.check_rounded : null,
          onTap: () {
            setState(() {
              selected ? selectedMoods.remove(mood) : selectedMoods.add(mood);
            });
          },
        ).animate().fadeIn(delay: (index * 35).ms).slideY(begin: .10);
      }),
    );
  }

  Widget _dietTile(String diet) {
    final selected = selectedDiet == diet;

    return GestureDetector(
      onTap: () => setState(() => selectedDiet = diet),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: selected
              ? const LinearGradient(colors: [kGold, kCoffee])
              : null,
          color: selected ? null : kCard.withOpacity(.72),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: selected ? kGold.withOpacity(.28) : Colors.white.withOpacity(.07),
          ),
        ),
        child: Row(
          children: [
            Icon(
              selected ? Icons.check_circle_rounded : Icons.circle_outlined,
              color: selected ? Colors.white : kLatte.withOpacity(.62),
            ),
            gapW(12),
            Expanded(
              child: Text(
                diet,
                style: TextStyle(
                  color: selected ? Colors.white : kCream,
                  fontWeight: FontWeight.w900,
                  fontSize: 14,
                ),
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 14,
              color: selected ? Colors.white70 : kLatte.withOpacity(.45),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bottomButton() {
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 14, 22, 22),
      decoration: BoxDecoration(
        color: kDark.withOpacity(.88),
        border: Border(
          top: BorderSide(color: Colors.white.withOpacity(.06)),
        ),
      ),
      child: PremiumButton(
        text: 'Tercihlerimi Kaydet ve Başla',
        icon: Icons.arrow_forward_rounded,
        onTap: _finishOnboarding,
      ),
    );
  }

  void _finishOnboarding() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const MainScreen()),
      (route) => false,
    );
  }
}

Widget gap(double h) => SizedBox(height: h);
Widget gapW(double w) => SizedBox(width: w);