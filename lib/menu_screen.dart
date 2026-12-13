import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'main.dart';
import 'premium_ui.dart';

class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});

  final List<Map<String, dynamic>> demoMenu = const [
    {
      'name': 'Ice Americano',
      'price': '85 ₺',
      'category': 'Soğuk Kahve',
      'isAvailable': true,
      'icon': Icons.local_cafe_rounded,
    },
    {
      'name': 'Caffe Latte',
      'price': '90 ₺',
      'category': 'Sıcak Kahve',
      'isAvailable': true,
      'icon': Icons.coffee_rounded,
    },
    {
      'name': 'Tiramisu',
      'price': '160 ₺',
      'category': 'Tatlı',
      'isAvailable': false,
      'icon': Icons.cake_rounded,
    },
    {
      'name': 'İskender',
      'price': '280 ₺',
      'category': 'Ana Yemek',
      'isAvailable': true,
      'icon': Icons.restaurant_rounded,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kDark,
      appBar: AppBar(
        backgroundColor: kDark,
        elevation: 0,
        title: const Text(
          'Menü Vitrini',
          style: TextStyle(color: kCream, fontWeight: FontWeight.w900),
        ),
      ),
      body: PremiumBackground(
        scrollable: true,
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _heroCard().animate().fadeIn(duration: 420.ms).slideY(begin: .08),
            gap(22),
            Row(
              children: [
                premiumChip(label: 'Tümü', selected: true),
                gapW(8),
                premiumChip(label: 'Stokta', selected: false),
                gapW(8),
                premiumChip(label: 'Tükendi', selected: false),
              ],
            ),
            gap(22),
            AppText.title('Öne Çıkan Ürünler', size: 22),
            gap(14),
            ...List.generate(demoMenu.length, (index) {
              return _menuCard(demoMenu[index], index);
            }),
          ],
        ),
      ),
    );
  }

  Widget _heroCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [kGold, kCoffee, kEspresso],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: kGold.withOpacity(.16),
            blurRadius: 30,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            height: 66,
            width: 66,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(.15),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white.withOpacity(.18)),
            ),
            child: const Icon(
              Icons.restaurant_menu_rounded,
              color: Colors.white,
              size: 36,
            ),
          ),
          gapW(16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Canlı Menü',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 25,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -.5,
                  ),
                ),
                gap(6),
                Text(
                  'Ürünlerin anlık stok durumunu modern kartlarla göster.',
                  style: TextStyle(
                    color: Colors.white.withOpacity(.76),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _menuCard(Map<String, dynamic> item, int index) {
    final isAvailable = item['isAvailable'] == true;

    return GlassCard(
      radius: 24,
      padding: const EdgeInsets.all(15),
      color: kCard.withOpacity(isAvailable ? .74 : .52),
      child: Row(
        children: [
          IconBox(
            icon: item['icon'] as IconData,
            color: isAvailable ? kGold : kLatte.withOpacity(.45),
            size: 56,
          ),
          gapW(14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['name'],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: isAvailable ? kCream : kLatte.withOpacity(.48),
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
                gap(5),
                Text(
                  '${item['category']} • ${item['price']}',
                  style: TextStyle(
                    color: isAvailable ? kGold : kLatte.withOpacity(.45),
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          StatusBadge(
            active: isAvailable,
            activeText: 'Hazır',
            passiveText: 'Tükendi',
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(delay: (index * 45).ms)
        .slideX(begin: .06);
  }
}