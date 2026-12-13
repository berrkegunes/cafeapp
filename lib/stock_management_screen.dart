import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'main.dart';
import 'premium_ui.dart';

class StockManagementScreen extends StatefulWidget {
  const StockManagementScreen({super.key});

  @override
  State<StockManagementScreen> createState() => _StockManagementScreenState();
}

class _StockManagementScreenState extends State<StockManagementScreen> {
  List<Map<String, dynamic>> menuItems = [
    {'name': 'Americano', 'price': '75', 'category': 'Kahve', 'isAvailable': true},
    {'name': 'Caffe Latte', 'price': '85', 'category': 'Kahve', 'isAvailable': true},
    {'name': 'Su', 'price': '15', 'category': 'İçecek', 'isAvailable': true},
    {'name': 'Tiramisu', 'price': '200', 'category': 'Tatlı', 'isAvailable': false},
  ];

  void _showModernAddProductModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return GlassCard(
          radius: 32,
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
            left: 22,
            right: 22,
            top: 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 50,
                height: 5,
                decoration: BoxDecoration(
                  color: kLatte.withOpacity(.45),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              gap(24),
              const SectionHeader(
                icon: Icons.add_rounded,
                title: 'Yeni Ürün Ekle',
                subtitle: 'Menünüzü genişletin ve detayları girin.',
              ),
              gap(20),
              TextField(
                style: const TextStyle(color: kCream, fontWeight: FontWeight.w700),
                decoration: const InputDecoration(
                  labelText: 'Ürün Adı',
                  prefixIcon: Icon(Icons.fastfood_rounded),
                ),
              ),
              gap(14),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      keyboardType: TextInputType.number,
                      style: const TextStyle(color: kCream, fontWeight: FontWeight.w700),
                      decoration: const InputDecoration(
                        labelText: 'Fiyat (₺)',
                        prefixIcon: Icon(Icons.attach_money_rounded),
                      ),
                    ),
                  ),
                  gapW(12),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      dropdownColor: kCardSoft,
                      style: const TextStyle(color: kCream, fontWeight: FontWeight.w700),
                      decoration: const InputDecoration(labelText: 'Kategori'),
                      items: ['Kahve', 'Tatlı', 'İçecek', 'Yemek']
                          .map((val) => DropdownMenuItem(value: val, child: Text(val)))
                          .toList(),
                      onChanged: (val) {},
                    ),
                  ),
                ],
              ),
              gap(24),
              PremiumButton(
                text: 'Ürünü Menüye Ekle',
                icon: Icons.check_rounded,
                onTap: () => Navigator.pop(context),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final availableCount = menuItems.where((e) => e['isAvailable'] == true).length;

    return Scaffold(
      backgroundColor: kDark,
      appBar: AppBar(
        title: const Text(
          'Stok Yönetimi',
          style: TextStyle(color: kCream, fontWeight: FontWeight.w900),
        ),
        backgroundColor: kDark,
        foregroundColor: kCream,
        elevation: 0,
      ),
      body: PremiumBackground(
        scrollable: true,
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _heroCard().animate().fadeIn(duration: 420.ms).slideY(begin: .08),
            gap(20),
            Row(
              children: [
                _smallStatCard(
                  title: 'Toplam',
                  value: '${menuItems.length}',
                  icon: Icons.restaurant_menu_rounded,
                  color: kGold,
                ),
                gapW(12),
                _smallStatCard(
                  title: 'Stokta',
                  value: '$availableCount',
                  icon: Icons.check_circle_rounded,
                  color: kMint,
                ),
              ],
            ),
            gap(22),
            AppText.title('Ürünler', size: 22),
            gap(14),
            ...List.generate(menuItems.length, (index) {
              return _stockCard(menuItems[index], index);
            }),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showModernAddProductModal(context),
        backgroundColor: kGold,
        foregroundColor: Colors.white,
        elevation: 0,
        child: const Icon(Icons.add_rounded, size: 30),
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
            height: 64,
            width: 64,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(.15),
              borderRadius: BorderRadius.circular(23),
              border: Border.all(color: Colors.white.withOpacity(.18)),
            ),
            child: const Icon(
              Icons.inventory_2_rounded,
              color: Colors.white,
              size: 34,
            ),
          ),
          gapW(16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Canlı Stok Paneli',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -.5,
                  ),
                ),
                gap(6),
                Text(
                  'Ürünlerin stok durumunu tek dokunuşla güncelle.',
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

  Widget _smallStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Expanded(
      child: GlassCard(
        radius: 24,
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            IconBox(icon: icon, color: color, size: 44),
            gapW(12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText.title(value, size: 20),
                AppText.body(title, size: 12),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _stockCard(Map<String, dynamic> item, int index) {
    final isAvailable = item['isAvailable'] == true;

    return GlassCard(
      radius: 24,
      padding: const EdgeInsets.all(15),
      color: kCard.withOpacity(isAvailable ? .74 : .52),
      child: Row(
        children: [
          IconBox(
            icon: _categoryIcon(item['category']),
            color: isAvailable ? kGold : kLatte.withOpacity(.45),
            size: 54,
          ),
          gapW(14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['name'],
                  style: TextStyle(
                    color: isAvailable ? kCream : kLatte.withOpacity(.48),
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
                gap(5),
                Text(
                  '${item['category']}  •  ${item['price']} ₺',
                  style: TextStyle(
                    fontSize: 13,
                    color: isAvailable ? kGold : kLatte.withOpacity(.45),
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () {
              setState(() {
                menuItems[index]['isAvailable'] = !isAvailable;
              });
            },
            child: StatusBadge(
              active: isAvailable,
              activeText: 'Stokta',
              passiveText: 'Tükendi',
            ),
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(delay: (index * 45).ms)
        .slideX(begin: .06);
  }

  IconData _categoryIcon(String category) {
    switch (category) {
      case 'Kahve':
        return Icons.local_cafe_rounded;
      case 'Tatlı':
        return Icons.cake_rounded;
      case 'İçecek':
        return Icons.local_drink_rounded;
      case 'Yemek':
        return Icons.restaurant_rounded;
      default:
        return Icons.fastfood_rounded;
    }
  }
}