import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'main.dart';
import 'premium_ui.dart';

class CustomerDetailScreen extends StatefulWidget {
  final String businessId;
  final String businessName;

  const CustomerDetailScreen({
    super.key,
    required this.businessId,
    required this.businessName,
  });

  @override
  State<CustomerDetailScreen> createState() => _CustomerDetailScreenState();
}

class _CustomerDetailScreenState extends State<CustomerDetailScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kDark,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: kCream,
        elevation: 0,
        centerTitle: true,
        title: Text(
          widget.businessName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: kCream,
            fontWeight: FontWeight.w900,
            fontSize: 17,
          ),
        ),
      ),
      body: Stack(
        children: [
          PremiumBackground(
            safeArea: false,
            child: SingleChildScrollView(
              child: Column(
                children: [
                  FutureBuilder<DocumentSnapshot>(
                    future: FirebaseFirestore.instance.collection('businesses').doc(widget.businessId).get(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) return const SizedBox(height: 280, child: Center(child: CircularProgressIndicator(color: kGold)));
                      
                      var data = snapshot.data!.data() as Map<String, dynamic>? ?? {};
                      String? coverUrl = data['coverImageUrl'];
                      bool isBusy = data['isBusy'] ?? false; // YENİ: Yoğun Mod Okuması
                      
                      List<String> features = _extractFeatures(data);

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: double.infinity,
                            height: 280,
                            decoration: BoxDecoration(
                              color: kCoffee,
                              image: coverUrl != null 
                                ? DecorationImage(image: NetworkImage(coverUrl), fit: BoxFit.cover, colorFilter: ColorFilter.mode(Colors.black.withOpacity(0.4), BlendMode.darken))
                                : null,
                            ),
                            child: coverUrl == null 
                              ? const Center(child: Icon(Icons.storefront_rounded, size: 60, color: Colors.white54))
                              : null,
                          ),
                          
                          // YENİ: Eğer işletme yoğun moddaysa gösterilecek uyarı bandı
                          if (isBusy)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                              decoration: BoxDecoration(
                                color: kGold.withOpacity(0.15),
                                border: Border(bottom: BorderSide(color: kGold.withOpacity(0.3))),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.warning_amber_rounded, color: kGold, size: 20),
                                  gapW(10),
                                  const Expanded(
                                    child: Text(
                                      'İşletme şu an yüksek yoğunlukta çalışıyor, sipariş hazırlama süreleri uzayabilir.',
                                      style: TextStyle(color: kGold, fontWeight: FontWeight.w800, fontSize: 12),
                                    ),
                                  ),
                                ],
                              ),
                            ).animate().fadeIn().slideY(begin: -0.2),

                          if (features.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                              child: Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: features.map((f) => premiumChip(label: f, selected: true)).toList(),
                              ),
                            ),
                        ],
                      );
                    }
                  ),

                  gap(30),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: AppText.title('Canlı Menü & Stok', size: 22),
                  ),
                  gap(16),

                  StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('businesses')
                        .doc(widget.businessId)
                        .collection('menu')
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Padding(padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator(color: kGold)));
                      }

                      if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return _emptyMenuState();

                      return ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                        itemCount: snapshot.data!.docs.length,
                        itemBuilder: (context, index) {
                          var item = snapshot.data!.docs[index].data() as Map<String, dynamic>;
                          return _menuItemRow(item, index);
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          
          Positioned(
            bottom: 30, left: 20, right: 20,
            child: PremiumButton(
              text: 'Yol Tarifi Al',
              icon: Icons.directions_rounded,
              onTap: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Yol tarifi hesaplanıyor...'))),
            ),
          )
        ],
      ),
    );
  }

  Widget _menuItemRow(Map<String, dynamic> item, int index) {
    bool isAvailable = item['isAvailable'] ?? false;
    String category = item['category'] ?? 'Diğer';

    return GlassCard(
      radius: 24,
      padding: const EdgeInsets.all(15),
      color: kCard.withOpacity(isAvailable ? .74 : .52),
      child: Row(
        children: [
          IconBox(
            icon: Icons.fastfood_rounded, // Sabit ikon, category sisteminden de alınabilir
            color: isAvailable ? kGold : kLatte.withOpacity(.45),
            size: 56,
          ),
          gapW(14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['name'] ?? '',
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
                  '$category • ${item['price']}',
                  style: TextStyle(
                    color: isAvailable ? kGold : kLatte.withOpacity(.45),
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          
          // YENİ: Gelince Haber Ver (Zil) Butonu (Sadece ürün tükendiyse görünür)
          if (!isAvailable)
            IconButton(
              icon: const Icon(Icons.notifications_active_rounded, color: kGold, size: 24),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text('🔥 ${item['name']} stoklara eklendiğinde anında bildirim alacaksın!'),
                ));
              },
            ).animate().shimmer(duration: 1500.ms, delay: 500.ms),

          if (isAvailable)
            StatusBadge(
              active: isAvailable,
              activeText: 'Hazır',
              passiveText: 'Tükendi',
            ),
        ],
      ),
    ).animate().fadeIn(delay: (index * 45).ms).slideX(begin: .06);
  }

  Widget _emptyMenuState() {
    return GlassCard(
      padding: const EdgeInsets.all(30),
      child: Column(
        children: [
          Icon(Icons.no_meals_rounded, size: 58, color: kLatte.withOpacity(.42)),
          gap(14),
          AppText.title('Menü henüz yüklenmemiş', size: 17, align: TextAlign.center),
          gap(6),
          AppText.body(
            'Bu işletme ürünlerini eklediğinde canlı stok burada görünecek.',
            align: TextAlign.center,
          ),
        ],
      ),
    );
  }

  List<String> _extractFeatures(Map<String, dynamic> data) {
    final features = <String>[];
    if (data['isLiveMatch'] == true) features.add('Canlı Maç');
    if (data['isOpenAir'] == true) features.add('Açık Alan');
    if (data['hasValet'] == true) features.add('Vale Hizmeti');
    if (data['isKidsArea'] == true) features.add('Çocuk Alanı');
    if (data['isAlcohol'] == true) features.add('Alkol Var');
    if (data['isOkey'] == true) features.add('Okey');
    return features;
  }
}