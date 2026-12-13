import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'main.dart';
import 'premium_ui.dart';
import 'entry_screen.dart';
import 'turkey_geo_data.dart';

class BusinessDashboardScreen extends StatefulWidget {
  final String businessName;
  final String businessId;

  const BusinessDashboardScreen({
    super.key,
    this.businessName = 'İşletmem',
    required this.businessId,
  });

  @override
  State<BusinessDashboardScreen> createState() => _BusinessDashboardScreenState();
}

class _BusinessDashboardScreenState extends State<BusinessDashboardScreen> {
  int _currentIndex = 0;
  bool _isEditMode = false;
  bool _isUploading = false;
  String _businessType = 'cafe'; 

  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _descController = TextEditingController(); 
  String? _selectedCategory;

  @override
  void initState() {
    super.initState();
    _fetchBusinessType();
    _solidifyGhostDocument();
  }

  Future<void> _fetchBusinessType() async {
    final doc = await FirebaseFirestore.instance.collection('businesses').doc(widget.businessId).get();
    if (doc.exists && doc.data() != null) {
      if (mounted) {
        setState(() {
          _businessType = doc.data()!['type'] ?? 'cafe';
        });
      }
    }
  }

  Future<void> _solidifyGhostDocument() async {
    await FirebaseFirestore.instance.collection('businesses').doc(widget.businessId).set({
      'name': widget.businessName,
      'lat': 40.7630,
      'lng': 29.4000,
      'city': 'Kocaeli',
      'district': 'Darıca',
    }, SetOptions(merge: true));
  }

  Future<void> _uploadCoverPhoto() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 75,
    );

    if (pickedFile == null) return;

    setState(() => _isUploading = true);

    try {
      final file = File(pickedFile.path);
      final fileName = 'cover_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final ref = FirebaseStorage.instance.ref().child('businesses/${widget.businessId}/$fileName');

      await ref.putFile(file);
      final downloadUrl = await ref.getDownloadURL();

      await FirebaseFirestore.instance
          .collection('businesses')
          .doc(widget.businessId)
          .update({'coverImageUrl': downloadUrl});

      if (mounted) _showSnack('Kapak fotoğrafı başarıyla güncellendi!');
    } catch (e) {
      if (mounted) _showSnack('Fotoğraf yüklenirken bir hata oluştu.');
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  Future<void> _saveProduct({String? oldId}) async {
    if (_nameController.text.isEmpty || _priceController.text.isEmpty || _selectedCategory == null) {
      _showSnack('Lütfen isim, fiyat ve kategori alanlarını doldurun.');
      return;
    }

    if (oldId != null && oldId != _nameController.text) {
      await FirebaseFirestore.instance.collection('businesses').doc(widget.businessId).collection('menu').doc(oldId).delete();
    }

    await FirebaseFirestore.instance
        .collection('businesses')
        .doc(widget.businessId)
        .collection('menu')
        .doc(_nameController.text)
        .set({
      'name': _nameController.text,
      'price': _priceController.text,
      'description': _descController.text, 
      'category': _selectedCategory, 
      'isAvailable': true,
      'updatedAt': FieldValue.serverTimestamp(),
    });

    _nameController.clear();
    _priceController.clear();
    _descController.clear();
    _selectedCategory = null;

    if (mounted) Navigator.pop(context);
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Sıcak Kahve': return Icons.coffee_rounded;
      case 'Soğuk Kahve': return Icons.ac_unit_rounded;
      case 'Çay & İçecek': return Icons.local_drink_rounded;
      case 'Tatlı': return Icons.cake_rounded;
      case 'Ana Yemek': return Icons.dinner_dining_rounded;
      case 'Çorba': return Icons.soup_kitchen_rounded;
      case 'Fast Food': return Icons.fastfood_rounded;
      case 'İçecek': return Icons.local_drink_rounded;
      case 'Diğer (Restoran)': return Icons.restaurant_rounded; 
      case 'Diğer (Cafe)':
      default: return Icons.local_cafe_rounded; 
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _stockPage(),
      _statisticsPage(), 
      _settingsPage(),
    ];

    return Scaffold(
      backgroundColor: kDark,
      extendBody: true,
      appBar: _appBar(),
      body: pages[_currentIndex],
      bottomNavigationBar: _bottomNav(),
      floatingActionButton: _isEditMode && _currentIndex == 0
          ? FloatingActionButton.extended(
              backgroundColor: kGold,
              foregroundColor: Colors.white,
              elevation: 0,
              icon: const Icon(Icons.add_rounded),
              label: const Text(
                'Yeni Ürün',
                style: TextStyle(fontWeight: FontWeight.w900),
              ),
              onPressed: () => _showProductDialog(),
            )
          : null,
    );
  }

  PreferredSizeWidget _appBar() {
    return AppBar(
      backgroundColor: kDark,
      elevation: 0,
      automaticallyImplyLeading: false,
      titleSpacing: 20,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.businessName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: kCream,
              fontWeight: FontWeight.w900,
              fontSize: 20,
              letterSpacing: -.4,
            ),
          ),
          Text(
            _currentIndex == 0
                ? 'Canlı stok paneli'
                : _currentIndex == 1
                    ? 'Performans özeti'
                    : 'İşletme ayarları',
            style: TextStyle(
              color: kLatte.withOpacity(.58),
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ],
      ),
      actions: [
        if (_currentIndex == 0)
          _topButton(
            icon: _isEditMode ? Icons.check_circle_rounded : Icons.edit_rounded,
            color: _isEditMode ? kMint : kGold,
            onTap: () => setState(() => _isEditMode = !_isEditMode),
          ),
        gapW(8),
        _topButton(
          icon: Icons.logout_rounded,
          color: kSoftRed,
          onTap: () => Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const EntryScreen()),
            (route) => false,
          ),
        ),
        gapW(14),
      ],
    );
  }

  Widget _topButton({required IconData icon, required Color color, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 42,
        width: 42,
        decoration: BoxDecoration(
          color: color.withOpacity(.12),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(.18)),
        ),
        child: Icon(icon, color: color, size: 22),
      ),
    );
  }

  Widget _bottomNav() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: NavigationBar(
          selectedIndex: _currentIndex,
          backgroundColor: kCard.withOpacity(.86),
          indicatorColor: kGold.withOpacity(.16),
          elevation: 0,
          height: 68,
          onDestinationSelected: (index) => setState(() => _currentIndex = index),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.inventory_2_outlined), selectedIcon: Icon(Icons.inventory_2_rounded), label: 'Stok'),
            NavigationDestination(icon: Icon(Icons.analytics_outlined), selectedIcon: Icon(Icons.analytics_rounded), label: 'İstatistik'),
            NavigationDestination(icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings_rounded), label: 'Ayarlar'),
          ],
        ),
      ),
    );
  }

  Widget _stockPage() {
    return PremiumBackground(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Column(
        children: [
          StreamBuilder<DocumentSnapshot>(
            stream: FirebaseFirestore.instance.collection('businesses').doc(widget.businessId).snapshots(),
            builder: (context, snapshot) {
              String? coverUrl;
              if (snapshot.hasData && snapshot.data!.data() != null) {
                final data = snapshot.data!.data() as Map<String, dynamic>;
                coverUrl = data['coverImageUrl'];
              }
              return GestureDetector(
                onTap: _isEditMode ? _uploadCoverPhoto : null,
                child: _heroCard(coverUrl),
              );
            },
          ),
          gap(18),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('businesses').doc(widget.businessId).collection('menu').snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator(color: kGold));
                
                final docs = snapshot.data!.docs;
                if (docs.isEmpty) return _emptyMenuState();

                return ListView.builder(
                  padding: const EdgeInsets.only(bottom: 112),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final item = docs[index].data() as Map<String, dynamic>;
                    return _stockItem(item, docs[index].id, index);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _heroCard(String? coverUrl) {
    return Container(
      width: double.infinity,
      height: 172,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        image: coverUrl != null
            ? DecorationImage(
                image: NetworkImage(coverUrl),
                fit: BoxFit.cover,
                colorFilter: ColorFilter.mode(Colors.black.withOpacity(.46), BlendMode.darken),
              )
            : null,
        gradient: coverUrl == null
            ? const LinearGradient(colors: [kEspresso, kCoffee, Color(0xFF6B3F28)], begin: Alignment.topLeft, end: Alignment.bottomRight)
            : null,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(.30), blurRadius: 30, offset: const Offset(0, 16))],
      ),
      child: Stack(
        children: [
          Positioned(top: 18, right: 18, child: _liveStatusPill()),
          Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  _isEditMode ? 'Düzenleme Modu' : 'Stok Yönetimi',
                  style: const TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.w900, letterSpacing: -.5),
                ),
                gap(6),
                Text(
                  _isEditMode ? 'Ürünleri düzenleyin veya kapak fotoğrafı seçin.' : 'Müşterilerin gördüğü anlık stokları buradan yönetin.',
                  style: TextStyle(color: Colors.white.withOpacity(.76), fontSize: 13, fontWeight: FontWeight.w600, height: 1.35),
                ),
              ],
            ),
          ),
          if (_isEditMode)
            Positioned(
              right: 18, bottom: 18,
              child: Container(
                height: 46, width: 46,
                decoration: BoxDecoration(color: Colors.white.withOpacity(.16), shape: BoxShape.circle, border: Border.all(color: Colors.white.withOpacity(.16))),
                child: _isUploading
                    ? const Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.2))
                    : const Icon(Icons.add_a_photo_rounded, color: Colors.white),
              ),
            ),
        ],
      ),
    ).animate().fadeIn(duration: 420.ms).slideY(begin: .08);
  }

  Widget _liveStatusPill() {
    final activeColor = _isEditMode ? kGold : kMint;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: activeColor.withOpacity(.14),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: activeColor.withOpacity(.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_isEditMode ? Icons.edit_rounded : Icons.circle, color: activeColor, size: _isEditMode ? 15 : 8),
          gapW(7),
          Text(_isEditMode ? 'Düzenleme' : 'Canlı', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }

  Widget _stockItem(Map<String, dynamic> item, String id, int index) {
    final isAvailable = item['isAvailable'] ?? true;
    final category = item['category'] ?? 'Diğer (Cafe)';
    final iconData = _getCategoryIcon(category); 

    return GlassCard(
      radius: 24,
      padding: const EdgeInsets.all(15),
      color: kCard.withOpacity(isAvailable ? .74 : .52),
      child: Row(
        children: [
          IconBox(
            icon: iconData, 
            color: isAvailable ? kGold : kLatte.withOpacity(.45),
            size: 54,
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
                  style: TextStyle(color: isAvailable ? kCream : kLatte.withOpacity(.48), fontWeight: FontWeight.w900, fontSize: 16),
                ),
                if (item['description'] != null && item['description'].toString().isNotEmpty) ...[
                  gap(2),
                  Text(
                    item['description'],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: kLatte.withOpacity(.60), fontSize: 11, fontWeight: FontWeight.w500),
                  ),
                ],
                gap(5),
                Text(
                  '${item['category'] ?? ''} • ${item['price']}',
                  style: TextStyle(color: isAvailable ? kGold : kLatte.withOpacity(.45), fontWeight: FontWeight.w900, fontSize: 13),
                ),
              ],
            ),
          ),
          if (_isEditMode)
            _editActions(item, id)
          else
            GestureDetector(
              onTap: () => FirebaseFirestore.instance.collection('businesses').doc(widget.businessId).collection('menu').doc(id).update({'isAvailable': !isAvailable}),
              child: StatusBadge(active: isAvailable, activeText: 'Stokta Var', passiveText: 'Tükendi'),
            ),
        ],
      ),
    ).animate().fadeIn(delay: (index * 45).ms).slideX(begin: .06);
  }

  Widget _editActions(Map<String, dynamic> item, String id) {
    return Row(
      children: [
        _miniButton(icon: Icons.edit_note_rounded, color: Colors.blueAccent, onTap: () => _showProductDialog(item: item, id: id)),
        gapW(6),
        _miniButton(
          icon: Icons.delete_sweep_rounded,
          color: kSoftRed,
          onTap: () => FirebaseFirestore.instance.collection('businesses').doc(widget.businessId).collection('menu').doc(id).delete(),
        ),
      ],
    );
  }

  Widget _miniButton({required IconData icon, required Color color, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 38, width: 38,
        decoration: BoxDecoration(color: color.withOpacity(.12), borderRadius: BorderRadius.circular(14)),
        child: Icon(icon, color: color, size: 21),
      ),
    );
  }

  Widget _emptyMenuState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 112),
        child: GlassCard(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.restaurant_menu_rounded, size: 66, color: kLatte.withOpacity(.36)),
              gap(16),
              AppText.title(_isEditMode ? 'Menünüz şu an boş' : 'Menünüz henüz boş', size: 19, align: TextAlign.center),
              gap(8),
              AppText.body(
                _isEditMode ? 'Sağ alttaki + butonuyla ürün ekleyebilir veya hazır menüyü yükleyebilirsiniz.' : 'Düzenlemek için sağ üstteki kalem ikonuna basın.',
                align: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statisticsPage() {
    return PremiumBackground(
      scrollable: true,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 112),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            title: 'Haftalık Performans',
            subtitle: 'Müşterilerin işletmenizle etkileşim özeti.',
            icon: Icons.analytics_rounded,
          ).animate().fadeIn(duration: 400.ms).slideY(begin: .1),
          gap(20),
          Row(
            children: [
              Expanded(child: _statCard('Profil Görüntüleme', '1,284', Icons.visibility_rounded, kGold, 0)),
              gapW(12),
              Expanded(child: _statCard('Menü İnceleme', '842', Icons.restaurant_menu_rounded, kMint, 1)),
            ],
          ),
          gap(16),
          Row(
            children: [
              Expanded(child: _statCard('Favoriye Eklenme', '156', Icons.favorite_rounded, kSoftRed, 2)),
              gapW(12),
              Expanded(child: _statCard('Yol Tarifi Alma', '43', Icons.directions_car_rounded, Colors.blueAccent, 3)),
            ],
          ),
          gap(32),
          const SectionHeader(
            title: 'Popüler Ürünler',
            subtitle: 'Haritada en çok aratılan ürünleriniz.',
            icon: Icons.local_fire_department_rounded,
            iconColor: kSoftRed,
          ).animate().fadeIn(delay: 200.ms).slideY(begin: .1),
          gap(16),
          _popularItemTile('Ice Americano', '342 Kez Arandı', 1),
          _popularItemTile('Caffe Latte', '215 Kez Arandı', 2),
          _popularItemTile('Tiramisu', '189 Kez Arandı', 3),
        ],
      ),
    );
  }

  Widget _statCard(String title, String value, IconData icon, Color color, int index) {
    return GlassCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconBox(icon: icon, color: color, size: 42, iconSize: 20),
          gap(14),
          Text(value, style: const TextStyle(color: kCream, fontSize: 26, fontWeight: FontWeight.w900)),
          gap(4),
          Text(title, style: TextStyle(color: kLatte.withOpacity(.7), fontSize: 11, fontWeight: FontWeight.w600)),
        ],
      ),
    ).animate().fadeIn(delay: (index * 100).ms).slideX(begin: 0.05);
  }

  Widget _popularItemTile(String name, String stat, int rank) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: kCardSoft.withOpacity(.6), 
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(.04)),
      ),
      child: Row(
        children: [
          Container(
            height: 34, width: 34,
            decoration: BoxDecoration(color: kGold.withOpacity(.15), shape: BoxShape.circle),
            child: Center(child: Text('#$rank', style: const TextStyle(color: kGold, fontWeight: FontWeight.w900))),
          ),
          gapW(14),
          Expanded(child: Text(name, style: const TextStyle(color: kCream, fontWeight: FontWeight.w800, fontSize: 15))),
          Text(stat, style: TextStyle(color: kLatte.withOpacity(.6), fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      )
    ).animate().fadeIn(delay: (rank * 150).ms).slideY(begin: 0.1);
  }

  Widget _settingsPage() {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('businesses').doc(widget.businessId).snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator(color: kGold));

        final data = snapshot.data!.data() as Map<String, dynamic>? ?? {};
        var currentCity = data['city'] ?? 'Kocaeli';
        var currentDistrict = data['district'] ?? 'Darıca';
        final availableDistricts = TurkeyGeoData.getDistricts(currentCity);

        if (!availableDistricts.contains(currentDistrict)) currentDistrict = availableDistricts.first;

        return PremiumBackground(
          scrollable: true,
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 112),
          child: Column(
            children: [
              const SectionHeader(title: 'Konum Bilgileri', subtitle: 'Müşterilerin sizi doğru bölgede bulmasını sağlayın.', icon: Icons.location_on_rounded),
              gap(16),
              _dropdownTile(
                label: 'İl', value: currentCity, items: TurkeyGeoData.cities,
                onChanged: (newCity) {
                  FirebaseFirestore.instance.collection('businesses').doc(widget.businessId).update({'city': newCity, 'district': TurkeyGeoData.getDistricts(newCity!).first});
                },
              ),
              gap(12),
              _dropdownTile(
                label: 'İlçe', value: currentDistrict, items: availableDistricts,
                onChanged: (newDistrict) {
                  FirebaseFirestore.instance.collection('businesses').doc(widget.businessId).update({'district': newDistrict});
                },
              ),
              gap(30),
              // BURASI YENİ: Yoğun Mod Anahtarı eklendi (4. Madde)
              const SectionHeader(title: 'İşletme Durumu', subtitle: 'Müşterileri anlık yoğunluğunuz hakkında bilgilendirin.', icon: Icons.storefront_rounded),
              gap(16),
              _switchTile('Yoğun Mod (Gecikme Uyarısı)', 'isBusy', data['isBusy'] ?? false),
              gap(30),
              const SectionHeader(title: 'Mekan Özellikleri', subtitle: 'Harita ve filtrelerde öne çıkacak özellikleri seçin.', icon: Icons.auto_awesome_rounded),
              gap(16),
              _switchTile('Canlı Maç Yayını', 'isLiveMatch', data['isLiveMatch'] ?? false),
              _switchTile('Okey', 'isOkey', data['isOkey'] ?? false),
              _switchTile('Nargile', 'isHookah', data['isHookah'] ?? false),
              _switchTile('Alkol', 'isAlcohol', data['isAlcohol'] ?? false),
              _switchTile('Çocuk Oyun Alanı', 'isKidsArea', data['isKidsArea'] ?? false),
              _switchTile('Açık Alan', 'isOpenAir', data['isOpenAir'] ?? false),
              _switchTile('Vale Hizmeti', 'hasValet', data['hasValet'] ?? false),
              _switchTile('Yoğun Mod (Gecikme Uyarısı)', 'isBusy', data['isBusy'] ?? false),
            ],
          ),
        );
      },
    );
  }

  Widget _dropdownTile({required String label, required String value, required List<String> items, required Function(String?) onChanged}) {
    return GlassCard(
      radius: 22,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          Text('$label:', style: const TextStyle(fontWeight: FontWeight.w900, color: kCream)),
          gapW(14),
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: value, isExpanded: true, dropdownColor: kCardSoft,
                icon: const Icon(Icons.keyboard_arrow_down_rounded, color: kGold),
                style: const TextStyle(color: kCream, fontWeight: FontWeight.w800),
                items: items.map((item) => DropdownMenuItem(value: item, child: Text(item, overflow: TextOverflow.ellipsis))).toList(),
                onChanged: onChanged,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _switchTile(String title, String firestoreKey, bool currentValue) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        radius: 22, padding: EdgeInsets.zero,
        child: SwitchListTile(
          title: Text(title, style: const TextStyle(color: kCream, fontWeight: FontWeight.w900, fontSize: 14)),
          subtitle: Text(currentValue ? 'Aktif olarak gösteriliyor' : 'Pasif', style: TextStyle(color: kLatte.withOpacity(.56), fontSize: 11, fontWeight: FontWeight.w600)),
          value: currentValue, activeColor: kGold, activeTrackColor: kGold.withOpacity(.25), inactiveThumbColor: kLatte.withOpacity(.72),
          onChanged: (newValue) {
            FirebaseFirestore.instance.collection('businesses').doc(widget.businessId).update({firestoreKey: newValue});
          },
        ),
      ),
    );
  }

  void _showProductDialog({Map<String, dynamic>? item, String? id}) {
    if (item != null) {
      _nameController.text = item['name'];
      _priceController.text = item['price'];
      _descController.text = item['description'] ?? '';
      _selectedCategory = item['category'];
    } else {
      _nameController.clear();
      _priceController.clear();
      _descController.clear();
      _selectedCategory = null;
    }

    final List<String> categories = _businessType == 'cafe' 
      ? ['Sıcak Kahve', 'Soğuk Kahve', 'Çay & İçecek', 'Tatlı', 'Diğer (Cafe)']
      : ['Ana Yemek', 'Çorba', 'Fast Food', 'İçecek', 'Tatlı', 'Diğer (Restoran)'];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return GlassCard(
              radius: 32,
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
                left: 22, right: 22, top: 16,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(width: 50, height: 5, decoration: BoxDecoration(color: kLatte.withOpacity(.45), borderRadius: BorderRadius.circular(10))),
                  gap(24),
                  SectionHeader(
                    icon: item == null ? Icons.add_rounded : Icons.edit_note_rounded,
                    title: item == null ? 'Yeni Ürün Ekle' : 'Ürünü Düzenle',
                    subtitle: 'Ürün bilgilerini ve kategorisini belirleyin.',
                  ),
                  gap(20),
                  PremiumInput(controller: _nameController, hint: 'Ürün Adı', icon: Icons.fastfood_rounded),
                  gap(12),
                  PremiumInput(controller: _priceController, hint: 'Fiyat (Örn: 75 ₺)', icon: Icons.attach_money_rounded),
                  gap(12),
                  PremiumInput(controller: _descController, hint: 'Açıklama (İsteğe bağlı)', icon: Icons.subject_rounded),
                  gap(12),
                  
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    decoration: BoxDecoration(
                      color: kCardSoft.withOpacity(.92),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: Colors.white.withOpacity(.06)),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedCategory,
                        hint: Text('Kategori Seçin', style: TextStyle(color: kLatte.withOpacity(.58), fontWeight: FontWeight.w500)),
                        isExpanded: true,
                        dropdownColor: kCardSoft,
                        icon: const Icon(Icons.keyboard_arrow_down_rounded, color: kGold),
                        style: const TextStyle(color: kCream, fontWeight: FontWeight.w700),
                        items: categories.map((cat) => DropdownMenuItem(value: cat, child: Text(cat))).toList(),
                        onChanged: (val) => setModalState(() => _selectedCategory = val),
                      ),
                    ),
                  ),
                  
                  gap(24),
                  PremiumButton(
                    text: item == null ? 'Menüye Ekle' : 'Değişiklikleri Kaydet',
                    icon: Icons.check_rounded,
                    onTap: () => _saveProduct(oldId: id),
                  ),
                ],
              ),
            );
          }
        );
      },
    );
  }
}

Widget gap(double h) => SizedBox(height: h);
Widget gapW(double w) => SizedBox(width: w);