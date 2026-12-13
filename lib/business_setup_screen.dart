import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'main.dart';
import 'premium_ui.dart';
import 'business_dashboard_screen.dart';

class BusinessSetupScreen extends StatefulWidget {
  const BusinessSetupScreen({super.key});

  @override
  State<BusinessSetupScreen> createState() => _BusinessSetupScreenState();
}

class _BusinessSetupScreenState extends State<BusinessSetupScreen> {
  String selectedType = 'cafe';

  final _nameController = TextEditingController();

  bool isLiveMatch = false;
  bool isOkey = false;
  String okeyFee = 'Yok';
  bool isHookah = false;
  bool isStudyArea = false;
  bool isSmokingArea = false;

  bool isAlcohol = false;
  bool isKidsArea = false;
  bool isValet = false;
  bool isLiveMusic = false;
  bool isVegan = false;

  String? selectedCity;
  String? selectedDistrict;
  String? selectedNeighborhood;

  final Map<String, Map<String, List<String>>> locationData = {
    'İstanbul': {
      'Tuzla': [
        'Aydınlı Mah.',
        'Postane Mah.',
        'Tepeören Mah.',
        'Evliya Çelebi Mah.',
      ],
      'Kadıköy': [
        'Caferağa Mah.',
        'Osmanağa Mah.',
        'Moda Mah.',
        'Hasanpaşa Mah.',
      ],
      'Beşiktaş': [
        'Bebek Mah.',
        'Etiler Mah.',
        'Levent Mah.',
        'Ortaköy Mah.',
      ],
    },
    'Kocaeli': {
      'Gebze': [
        'Osman Yılmaz Mah.',
        'Hacıhalil Mah.',
        'Sultan Orhan Mah.',
        'Arapçeşme Mah.',
      ],
      'Darıca': [
        'Osmangazi Mah.',
        'Kazımkarabekir Mah.',
        'Yalı Mah.',
        'Bağlarbaşı Mah.',
      ],
      'İzmit': [
        'Yahya Kaptan Mah.',
        'Tepeköy Mah.',
        'Kadıköy Mah.',
        'Yenişehir Mah.',
      ],
    },
    'Ankara': {
      'Çankaya': ['Kızılay Mah.', 'Bahçelievler Mah.', 'Balgat Mah.'],
      'Yenimahalle': ['Batıkent Mah.', 'Demetevler Mah.'],
    },
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kDark,
      appBar: AppBar(
        backgroundColor: kDark,
        elevation: 0,
        foregroundColor: kCream,
        centerTitle: true,
        title: const Text(
          'İşletme Kaydı',
          style: TextStyle(
            color: kCream,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
      body: PremiumBackground(
        scrollable: true,
        padding: const EdgeInsets.fromLTRB(22, 12, 22, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _introCard().animate().fadeIn(duration: 430.ms).slideY(begin: .08),
            gap(24),
            const SectionHeader(
              title: 'İşletme Türünüzü Seçin',
              subtitle: 'Haritada nasıl görüneceğinizi belirler.',
              icon: Icons.category_rounded,
            ),
            gap(16),
            Row(
              children: [
                Expanded(
                  child: _typeCard(
                    title: 'Cafe',
                    value: 'cafe',
                    icon: Icons.local_cafe_rounded,
                    subtitle: 'Kahve, tatlı ve çalışma alanları',
                  ),
                ),
                gapW(14),
                Expanded(
                  child: _typeCard(
                    title: 'Restoran',
                    value: 'restaurant',
                    icon: Icons.restaurant_rounded,
                    subtitle: 'Yemek, servis ve canlı menü',
                  ),
                ),
              ],
            ),
            gap(28),
            const SectionHeader(
              title: 'İşletme Bilgileri',
              subtitle: 'Müşterilere gösterilecek temel bilgiler.',
              icon: Icons.storefront_rounded,
            ),
            gap(16),
            PremiumInput(
              controller: _nameController,
              hint: 'İşletme Adı',
              icon: Icons.store_rounded,
            ),
            gap(24),
            const SectionHeader(
              title: 'Adres Bilgileri',
              subtitle: 'Şehir ve ilçe bilgisi keşif ekranında kullanılır.',
              icon: Icons.location_on_rounded,
            ),
            gap(16),
            GlassCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _dropdown(
                    hint: 'İl Seçin',
                    value: selectedCity,
                    items: locationData.keys.toList(),
                    onChanged: (v) {
                      setState(() {
                        selectedCity = v;
                        selectedDistrict = null;
                        selectedNeighborhood = null;
                      });
                    },
                  ),
                  gap(12),
                  _dropdown(
                    hint: 'İlçe Seçin',
                    value: selectedDistrict,
                    items: selectedCity != null
                        ? locationData[selectedCity]!.keys.toList()
                        : [],
                    onChanged: (v) {
                      setState(() {
                        selectedDistrict = v;
                        selectedNeighborhood = null;
                      });
                    },
                  ),
                ],
              ),
            ),
            gap(30),
            const SectionHeader(
              title: 'Öne Çıkan Özellikler',
              subtitle: 'Filtrelerde öne çıkmak için özellikleri seçin.',
              icon: Icons.auto_awesome_rounded,
            ),
            gap(16),
            ..._featureTiles(),
            gap(34),
            PremiumButton(
              text: 'Kayıt Ol ve Panele Git',
              icon: Icons.arrow_forward_rounded,
              onTap: _saveBusiness,
            ),
          ],
        ),
      ),
    );
  }

  Widget _introCard() {
    return GlassCard(
      padding: const EdgeInsets.all(22),
      child: Row(
        children: [
          const IconBox(
            icon: Icons.rocket_launch_rounded,
            color: kGold,
            size: 68,
            iconSize: 33,
          ),
          gapW(16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText.title('İşletmeni yayına al', size: 20),
                gap(5),
                AppText.body(
                  'Birkaç bilgiyle müşterilerin haritasında canlı stoklu olarak görün.',
                  size: 12,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _typeCard({
    required String title,
    required String value,
    required IconData icon,
    required String subtitle,
  }) {
    final selected = selectedType == value;

    return GestureDetector(
      onTap: () => setState(() => selectedType = value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 230),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: selected
              ? const LinearGradient(colors: [kGold, kCoffee])
              : null,
          color: selected ? null : kCard.withOpacity(.72),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(
            color: selected ? kGold.withOpacity(.28) : Colors.white.withOpacity(.07),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconBox(
              icon: icon,
              color: selected ? Colors.white : kGold,
              size: 46,
            ),
            gap(12),
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w900,
                color: selected ? Colors.white : kCream,
              ),
            ),
            gap(5),
            Text(
              subtitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: selected ? Colors.white70 : kLatte.withOpacity(.62),
                fontSize: 11,
                fontWeight: FontWeight.w600,
                height: 1.25,
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _featureTiles() {
    final cafeFeatures = [
      _FeatureData('Canlı Maç Yayını', isLiveMatch, (v) => isLiveMatch = v),
      _FeatureData('Okey', isOkey, (v) => isOkey = v),
      _FeatureData('Nargile', isHookah, (v) => isHookah = v),
      _FeatureData('Ders Çalışma Alanı', isStudyArea, (v) => isStudyArea = v),
      _FeatureData('Açık / Sigara Alanı', isSmokingArea, (v) => isSmokingArea = v),
    ];

    final restaurantFeatures = [
      _FeatureData('Alkol Var', isAlcohol, (v) => isAlcohol = v),
      _FeatureData('Çocuk Oyun Alanı', isKidsArea, (v) => isKidsArea = v),
      _FeatureData('Vale Hizmeti', isValet, (v) => isValet = v),
      _FeatureData('Canlı Müzik', isLiveMusic, (v) => isLiveMusic = v),
      _FeatureData('Vegan Seçenekler', isVegan, (v) => isVegan = v),
    ];

    final features = selectedType == 'cafe' ? cafeFeatures : restaurantFeatures;

    return features.map((item) {
      return _featureSwitch(
        title: item.title,
        value: item.value,
        onChanged: (v) {
          setState(() => item.onChanged(v));
        },
      );
    }).toList();
  }

  Widget _featureSwitch({
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        radius: 22,
        padding: EdgeInsets.zero,
        child: SwitchListTile(
          value: value,
          activeColor: kGold,
          activeTrackColor: kGold.withOpacity(.25),
          inactiveThumbColor: kLatte.withOpacity(.72),
          title: Text(
            title,
            style: const TextStyle(
              color: kCream,
              fontWeight: FontWeight.w900,
              fontSize: 14,
            ),
          ),
          subtitle: Text(
            value ? 'Aktif olarak gösterilecek' : 'Pasif',
            style: TextStyle(
              color: kLatte.withOpacity(.56),
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _dropdown({
    required String hint,
    required String? value,
    required List<String> items,
    required void Function(String?)? onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: kCardSoft.withOpacity(.72),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(.07)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          hint: Text(
            hint,
            style: TextStyle(
              color: kLatte.withOpacity(.60),
              fontWeight: FontWeight.w700,
            ),
          ),
          isExpanded: true,
          dropdownColor: kCardSoft,
          icon: const Icon(Icons.keyboard_arrow_down_rounded, color: kGold),
          style: const TextStyle(
            color: kCream,
            fontWeight: FontWeight.w800,
          ),
          items: items.map((e) {
            return DropdownMenuItem(
              value: e,
              child: Text(e),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Future<void> _saveBusiness() async {
    if (_nameController.text.isEmpty) return;

    try {
      final docRef = await FirebaseFirestore.instance.collection('businesses').add({
        'name': _nameController.text,
        'type': selectedType,
        'city': selectedCity ?? 'Bilinmiyor',
        'district': selectedDistrict ?? 'Bilinmiyor',
        'isLiveMatch': isLiveMatch,
        'isOkey': isOkey,
        'isHookah': isHookah,
        'isStudyArea': isStudyArea,
        'isSmokingArea': isSmokingArea,
        'isAlcohol': isAlcohol,
        'isKidsArea': isKidsArea,
        'hasValet': isValet,
        'isLiveMusic': isLiveMusic,
        'isVegan': isVegan,
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (_) => BusinessDashboardScreen(
              businessId: docRef.id,
              businessName: _nameController.text,
            ),
          ),
          (route) => false,
        );
      }
    } catch (e) {
      debugPrint('Hata: $e');
    }
  }
}

class _FeatureData {
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _FeatureData(this.title, this.value, this.onChanged);
}

Widget gap(double h) => SizedBox(height: h);
Widget gapW(double w) => SizedBox(width: w);