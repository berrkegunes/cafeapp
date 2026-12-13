import 'dart:ui';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:geolocator/geolocator.dart';
import 'entry_screen.dart';
import 'legal_screens.dart';
import 'main.dart';
import 'premium_ui.dart';
import 'customer_detail_screen.dart';
import 'turkey_geo_data.dart';

class Place {
  final String id;
  final String name, type, subtitle, distance, price, hours;
  final String city, district;
  final double rating, lat, lng;
  final int score;
  final List<String> tags;
  final bool matchedByMenu;
  final String? matchedProductName;
  final String? matchedProductPrice;

  const Place({
    required this.id,
    required this.name,
    required this.type,
    this.subtitle = 'İşletme Detayı',
    required this.distance,
    this.price = '₺₺',
    this.hours = '09:00 - 23:00',
    this.rating = 4.5,
    this.score = 90,
    required this.lat,
    required this.lng,
    this.tags = const ['Wi-Fi', 'Yeni'],
    this.city = 'Belirtilmedi',
    this.district = 'Belirtilmedi',
    this.matchedByMenu = false,
    this.matchedProductName,
    this.matchedProductPrice,
  });
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int tab = 0;
  String type = 'cafe'; 
  String search = '';

  Set<String> favs = {};
  GoogleMapController? mapController;

  Position? _currentPosition;
  bool locationPermissionGranted = false;

  final List<String> activeFilters = [];
  final List<String> cafeFilterOptions = [
    'Canlı Maç',
    'Okey',
    'Nargile',
    'Ders Alanı',
    'Açık Alan',
  ];
  final List<String> restFilterOptions = [
    'Alkol Var',
    'Çocuk Oyun Alanı',
    'Vale',
    'Canlı Müzik',
    'Vegan',
    'Açık Alan',
  ];

  String selectedCity = 'Kocaeli';
  String selectedDistrict = 'Darıca';

  Map<String, Map<String, dynamic>> _menuSearchResults = {};

  final String _creamMapStyle = '''
  [
    {
      "elementType": "geometry",
      "stylers": [{"color": "#F5E9DD"}]
    },
    {
      "elementType": "labels.text.fill",
      "stylers": [{"color": "#241713"}]
    },
    {
      "elementType": "labels.text.stroke",
      "stylers": [{"color": "#F5E9DD"}]
    },
    {
      "featureType": "poi",
      "stylers": [{"visibility": "off"}]
    },
    {
      "featureType": "transit",
      "stylers": [{"visibility": "off"}]
    },
    {
      "featureType": "road",
      "elementType": "geometry",
      "stylers": [{"color": "#D7BFAF"}]
    },
    {
      "featureType": "road",
      "elementType": "geometry.stroke",
      "stylers": [{"color": "#F5E9DD"}]
    },
    {
      "featureType": "road",
      "elementType": "labels.text.fill",
      "stylers": [{"color": "#8B5E3C"}]
    },
    {
      "featureType": "road.highway",
      "elementType": "geometry",
      "stylers": [{"color": "#B5896B"}]
    },
    {
      "featureType": "water",
      "elementType": "geometry",
      "stylers": [{"color": "#C3D3D4"}]
    },
    {
      "featureType": "water",
      "elementType": "labels.text.fill",
      "stylers": [{"color": "#241713"}]
    }
  ]
  ''';

  @override
  void initState() {
    super.initState();
    _loadFavorites();
    _getCurrentLocation();
  }

  Future<void> _searchInMenus(String keyword, List<DocumentSnapshot> businesses) async {
    if (keyword.isEmpty) {
      if (mounted) setState(() => _menuSearchResults = {});
      return;
    }

    final temporaryResults = <String, Map<String, dynamic>>{};

    for (final businessDoc in businesses) {
      final menuSnapshot = await FirebaseFirestore.instance
          .collection('businesses')
          .doc(businessDoc.id)
          .collection('menu')
          .get();

      for (final productDoc in menuSnapshot.docs) {
        final productData = productDoc.data();
        final productName = productData['name'] ?? '';
        final isAvailable = productData['isAvailable'] ?? false;

        if (productName.toLowerCase().contains(keyword.toLowerCase()) && isAvailable) {
          temporaryResults[businessDoc.id] = {
            'productName': productName,
            'price': productData['price'] ?? '0 ₺',
          };
          break;
        }
      }
    }

    if (mounted) setState(() => _menuSearchResults = temporaryResults);
  }

  Future<void> _getCurrentLocation() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return;

      var permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) return;
      }

      if (permission == LocationPermission.deniedForever) return;

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      setState(() {
        _currentPosition = position;
        locationPermissionGranted = true;
      });

      mapController?.animateCamera(
        CameraUpdate.newLatLngZoom(
          LatLng(position.latitude, position.longitude),
          14.0, 
        ),
      );
    } catch (e) {
      debugPrint('GPS Hatası: $e');
    }
  }

  Future<void> _loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      favs = (prefs.getStringList('saved_favorites') ?? []).toSet();
    });
  }

  Future<void> toggleFav(Place p) async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      favs.contains(p.id) ? favs.remove(p.id) : favs.add(p.id);
    });

    await prefs.setStringList('saved_favorites', favs.toList());
  }

  Place _convertDocToPlace(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    final tags = <String>[
      if (data['isLiveMatch'] == true) 'Canlı Maç',
      if (data['isOkey'] == true) 'Okey',
      if (data['isHookah'] == true) 'Nargile',
      if (data['isAlcohol'] == true) 'Alkol Var',
      if (data['isKidsArea'] == true) 'Çocuk Oyun Alanı',
      if (data['isOpenAir'] == true) 'Açık Alan',
      if (data['hasValet'] == true) 'Vale',
    ];

    if (tags.isEmpty) tags.add('Yeni');

    final lat = (data['lat'] ?? 40.7630).toDouble();
    final lng = (data['lng'] ?? 29.4000).toDouble();

    String calculatedDistance = 'Hesaplanıyor...';

    if (_currentPosition != null) {
      final meters = Geolocator.distanceBetween(
        _currentPosition!.latitude,
        _currentPosition!.longitude,
        lat,
        lng,
      );

      calculatedDistance = meters < 1000
          ? '${meters.toStringAsFixed(0)} m'
          : '${(meters / 1000).toStringAsFixed(1)} km';
    } else if (!locationPermissionGranted) {
      calculatedDistance = 'Konum kapalı';
    }

    final matchedByMenu = _menuSearchResults.containsKey(doc.id);

    return Place(
      id: doc.id,
      name: data['name'] ?? 'İsimsiz',
      type: data['type'] ?? 'cafe',
      city: data['city'] ?? 'Bilinmiyor',
      district: data['district'] ?? 'Bilinmiyor',
      lat: lat,
      lng: lng,
      distance: calculatedDistance,
      tags: tags,
      matchedByMenu: matchedByMenu,
      matchedProductName: matchedByMenu ? _menuSearchResults[doc.id]!['productName'] : null,
      matchedProductPrice: matchedByMenu ? _menuSearchResults[doc.id]!['price'] : null,
    );
  }

  List<Place> _getIntertwinedTopFour(List<Place> sourceList) {
    final cafes = sourceList.where((p) => p.type == 'cafe').toList()
      ..sort((a, b) => b.rating.compareTo(a.rating));

    final restaurants = sourceList.where((p) => p.type == 'restaurant').toList()
      ..sort((a, b) => b.rating.compareTo(a.rating));

    final intertwined = <Place>[];
    final maxLength = cafes.length > restaurants.length ? cafes.length : restaurants.length;

    for (int i = 0; i < maxLength; i++) {
      if (i < cafes.length) intertwined.add(cafes[i]);
      if (i < restaurants.length) intertwined.add(restaurants[i]);
      if (intertwined.length == 4) break;
    }

    return intertwined;
  }

  void toggleFilter(String filter) {
    setState(() {
      activeFilters.contains(filter)
          ? activeFilters.remove(filter)
          : activeFilters.add(filter);
    });
  }

  Set<Marker> _getMarkers(List<Place> filteredList) {
    return filteredList.map((p) {
      return Marker(
        markerId: MarkerId(p.id),
        position: LatLng(p.lat, p.lng),
        icon: BitmapDescriptor.defaultMarkerWithHue(
          p.matchedByMenu
              ? BitmapDescriptor.hueGreen
              : p.type == 'cafe'
                  ? BitmapDescriptor.hueOrange
                  : BitmapDescriptor.hueRed,
        ),
        onTap: () => _showPlaceDetailsSheet(p),
      );
    }).toSet();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('businesses').snapshots(),
      builder: (context, snapshot) {
        final rawDocs = snapshot.hasData ? snapshot.data!.docs : <DocumentSnapshot>[];
        final places = rawDocs.map(_convertDocToPlace).toList();

        final filtered = places.where((p) {
          final typeOk = type == 'all' || p.type == type;
          final searchOk = search.isEmpty ||
              p.name.toLowerCase().contains(search.toLowerCase()) ||
              p.matchedByMenu;
          final filtersOk = activeFilters.isEmpty || activeFilters.every(p.tags.contains);

          return typeOk && searchOk && filtersOk;
        }).toList();

        final pages = [
          _discover(filtered, rawDocs),
          _map(filtered, rawDocs), 
          _favorites(places.where((p) => favs.contains(p.id)).toList()),
          _profile(),
        ];

        return Scaffold(
          backgroundColor: kDark,
          extendBody: true,
          body: pages[tab],
          bottomNavigationBar: _bottomNav(),
          // YENİ: Harita modunda isek sihirli "FarkEtmez" butonumuz beliriyor!
          floatingActionButton: tab == 1 ? _buildFarkEtmezButton(filtered) : null,
          floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
        );
      },
    );
  }

  // --- SİHİRLİ FARKETMEZ BUTONU ---
  Widget _buildFarkEtmezButton(List<Place> places) {
    return Container(
      margin: const EdgeInsets.only(bottom: 75), // BottomNav'ın altında kalmasın diye
      child: FloatingActionButton.extended(
        backgroundColor: kGold,
        elevation: 10,
        icon: const Icon(Icons.auto_awesome_rounded, color: kDark),
        label: const Text(
          'FarkEtmez',
          style: TextStyle(color: kDark, fontWeight: FontWeight.w900, fontSize: 16),
        ),
        onPressed: () {
          if (places.isEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Etrafta mekan bulamadık!')));
            return;
          }
          
          // Rastgele bir mekan seç
          final randomPlace = places[Random().nextInt(places.length)];
          
          showDialog(
            context: context,
            builder: (context) {
              return AlertDialog(
                backgroundColor: kCard,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                title: const Row(
                  children: [
                    Icon(Icons.auto_awesome_rounded, color: kGold),
                    SizedBox(width: 10),
                    Text('Sihirli Seçim!', style: TextStyle(color: kCream, fontWeight: FontWeight.w900)),
                  ],
                ),
                content: Text(
                  'Bugün şansına ${randomPlace.name} çıktı! Oraya gitmeye ne dersin?',
                  style: TextStyle(color: kLatte.withOpacity(0.9), fontSize: 15),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Başka Seç', style: TextStyle(color: kSoftRed, fontWeight: FontWeight.bold)),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: kGold),
                    onPressed: () {
                      Navigator.pop(context);
                      _openDetail(randomPlace);
                    },
                    child: const Text('Mekana Git', style: TextStyle(color: kDark, fontWeight: FontWeight.w900)),
                  ),
                ],
              ).animate().scale(curve: Curves.easeOutBack, duration: 400.ms);
            }
          );
        },
      ).animate().shimmer(duration: 2000.ms, delay: 1000.ms),
    );
  }

  Widget _bottomNav() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: NavigationBar(
            selectedIndex: tab,
            backgroundColor: kCard.withOpacity(.82),
            indicatorColor: kGold.withOpacity(.16),
            elevation: 0,
            height: 68,
            onDestinationSelected: (i) => setState(() => tab = i),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.explore_outlined),
                selectedIcon: Icon(Icons.explore_rounded),
                label: 'Keşfet',
              ),
              NavigationDestination(
                icon: Icon(Icons.map_outlined),
                selectedIcon: Icon(Icons.map_rounded),
                label: 'Harita',
              ),
              NavigationDestination(
                icon: Icon(Icons.favorite_border_rounded),
                selectedIcon: Icon(Icons.favorite_rounded),
                label: 'Favoriler',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline_rounded),
                selectedIcon: Icon(Icons.person_rounded),
                label: 'Profil',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _page(List<Widget> children) {
    return PremiumBackground(
      scrollable: true,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 112),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  Widget _discover(List<Place> filtered, List<DocumentSnapshot> rawDocs) {
    return _page([
      _homeHeader(),
      gap(18),
      _search(rawDocs),
      gap(18),
      if (search.isNotEmpty) ...[
        _smartSearchListView(filtered),
      ] else ...[
        _categorySelectors(),
        gap(24),
        _nearbySection(filtered),
        gap(24),
        _popularSection(filtered),
      ]
    ]);
  }

  Widget _homeHeader() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText.title('Yakınında ne var?', size: 29),
              gap(7),
              AppText.body('Canlı stokta olan mekanları anında keşfet.'),
            ],
          ),
        ),
        appLogoBox(size: 56),
      ],
    ).animate().fadeIn(duration: 420.ms).slideY(begin: .08);
  }

  Widget _search([List<DocumentSnapshot> rawDocs = const []]) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            onChanged: (v) {
              setState(() => search = v);
              _searchInMenus(v, rawDocs);
            },
            style: const TextStyle(
              color: kCream,
              fontWeight: FontWeight.w700,
            ),
            decoration: const InputDecoration(
              hintText: 'Ice Americano, İskender, mekan ara...',
              prefixIcon: Icon(Icons.search_rounded, color: kGold),
            ),
          ),
        ),
      ],
    );
  }

  Widget _smartSearchListView(List<Place> filtered) {
    if (filtered.isEmpty) {
      return _emptyText('Aradığınız kriterlere uygun açık stok veya mekan bulunamadı.');
    }
    return GlassCard(
      padding: const EdgeInsets.all(8),
      child: ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: filtered.length,
        itemBuilder: (context, index) {
          final p = filtered[index];
          return ListTile(
            onTap: () => _openDetail(p),
            leading: IconBox(
              icon: p.matchedByMenu 
                  ? Icons.verified_rounded 
                  : (p.type == 'cafe' ? Icons.local_cafe_rounded : Icons.restaurant_rounded),
              color: p.matchedByMenu ? kMint : kGold,
              size: 40,
            ),
            title: Text(p.name, style: const TextStyle(color: kCream, fontWeight: FontWeight.bold, fontSize: 15)),
            subtitle: p.matchedByMenu
                ? Text('${p.matchedProductName} hazır! (${p.matchedProductPrice})', style: const TextStyle(color: kMint, fontSize: 12, fontWeight: FontWeight.bold))
                : AppText.body('${p.distance} uzakta • ${p.district}', size: 12),
            trailing: const Icon(Icons.arrow_forward_ios_rounded, color: kGold, size: 14),
          );
        },
      ),
    );
  }

  Widget _categorySelectors() {
    return Row(
      children: [
        Expanded(
          child: _categoryBox(
            titleText: 'Cafe',
            subtitle: 'Kahve, tatlı ve çalışma',
            icon: Icons.local_cafe_rounded,
            value: 'cafe',
          ),
        ),
        gapW(12),
        Expanded(
          child: _categoryBox(
            titleText: 'Restoran',
            subtitle: 'Yemek, servis ve canlı menü',
            icon: Icons.restaurant_rounded,
            value: 'restaurant',
          ),
        ),
      ],
    );
  }

  Widget _categoryBox({
    required String titleText,
    required String subtitle,
    required IconData icon,
    required String value,
  }) {
    final selected = type == value;

    return GestureDetector(
      onTap: () => setState(() {
        type = value;
        activeFilters.clear();
        tab = 1;
      }),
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
            color: selected ? kGold.withOpacity(.28) : Colors.white.withOpacity(.06),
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
            gap(14),
            Text(
              titleText,
              style: TextStyle(
                color: selected ? Colors.white : kCream,
                fontSize: 17,
                fontWeight: FontWeight.w900,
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

  Widget _nearbySection(List<Place> filtered) {
    return _sectionShell(
      header: const SectionHeader(
        icon: Icons.near_me_rounded,
        title: 'Yakınımdaki En İyi 4',
        subtitle: 'Konumuna göre öne çıkan mekanlar',
      ),
      child: !locationPermissionGranted
          ? _locationCard()
          : filtered.isEmpty
              ? _emptyText('Yakınızda uygun kayıtlı mekan bulunamadı.')
              : Column(
                  children: _getIntertwinedTopFour(filtered)
                      .asMap()
                      .entries
                      .map((e) => _placeTile(e.value, index: e.key))
                      .toList(),
                ),
    );
  }

  Widget _popularSection(List<Place> filtered) {
    final currentDistricts = TurkeyGeoData.getDistricts(selectedCity);

    if (!currentDistricts.contains(selectedDistrict)) {
      selectedDistrict = currentDistricts.first;
    }

    return _sectionShell(
      header: const SectionHeader(
        icon: Icons.local_fire_department_rounded,
        title: 'Bölgenin Popülerleri',
        subtitle: 'Seçtiğiniz lokasyondaki öne çıkan mekanlar',
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _dropdown(
                  selectedCity,
                  TurkeyGeoData.cities,
                  (v) => setState(() {
                    selectedCity = v!;
                    selectedDistrict = TurkeyGeoData.getDistricts(v).first;
                  }),
                ),
              ),
              gapW(9),
              Expanded(
                child: _dropdown(
                  selectedDistrict,
                  currentDistricts,
                  (v) => setState(() => selectedDistrict = v!),
                ),
              ),
            ],
          ),
          gap(16),
          if (filtered.isEmpty)
            _emptyText('Seçili bölgede uygun kayıtlı mekan bulunamadı.')
          else
            ..._getIntertwinedTopFour(filtered)
                .asMap()
                .entries
                .map((e) => _placeTile(e.value, index: e.key)),
        ],
      ),
    );
  }

  Widget _sectionShell({
    required Widget header,
    required Widget child,
  }) {
    return GlassCard(
      animated: true,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          header,
          gap(17),
          child,
        ],
      ),
    );
  }

  Widget _dropdown(
    String value,
    List<String> items,
    Function(String?) onChanged,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      decoration: BoxDecoration(
        color: kCardSoft.withOpacity(.75),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(.06)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          dropdownColor: kCardSoft,
          icon: const Icon(Icons.keyboard_arrow_down_rounded, color: kGold),
          style: const TextStyle(
            color: kCream,
            fontWeight: FontWeight.w800,
            fontSize: 13,
          ),
          items: items.map((item) {
            return DropdownMenuItem(
              value: item,
              child: Text(item, overflow: TextOverflow.ellipsis),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _locationCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(.14),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(.06)),
      ),
      child: Column(
        children: [
          Icon(Icons.location_off_rounded, size: 42, color: kLatte.withOpacity(.8)),
          gap(12),
          AppText.body(
            'Yakınınızdaki mekanların mesafesini görmek için konum izni vermeniz gerekiyor.',
            align: TextAlign.center,
          ),
          gap(16),
          SizedBox(
            width: 190,
            child: PremiumButton(
              text: 'Konum İzni Ver',
              icon: Icons.my_location_rounded,
              height: 48,
              onTap: _getCurrentLocation,
            ),
          ),
        ],
      ),
    );
  }

  Widget _placeTile(Place p, {int index = 0}) {
    final isFav = favs.contains(p.id);

    return GestureDetector(
      onTap: () => _openDetail(p),
      child: Container(
        margin: const EdgeInsets.only(bottom: 13),
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: kCardSoft.withOpacity(.68),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: p.matchedByMenu
                ? kMint.withOpacity(.22)
                : Colors.white.withOpacity(.06),
          ),
        ),
        child: Row(
          children: [
            IconBox(
              icon: p.matchedByMenu
                  ? Icons.verified_rounded
                  : p.type == 'cafe'
                      ? Icons.local_cafe_rounded
                      : Icons.restaurant_rounded,
              color: p.matchedByMenu ? kMint : kGold,
              size: 50,
            ),
            gapW(12),
            Expanded(child: _placeText(p)),
            IconButton(
              onPressed: () => toggleFav(p),
              icon: Icon(
                isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                color: isFav ? kSoftRed : kLatte.withOpacity(.75),
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: (index * 45).ms).slideX(begin: .06);
  }

  Widget _placeText(Place p) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          p.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: kCream,
            fontSize: 15,
            fontWeight: FontWeight.w900,
          ),
        ),
        gap(5),
        AppText.body('${p.distance} • ⭐ ${p.rating}', size: 12, maxLines: 1),
        if (p.matchedByMenu) ...[
          gap(7),
          _matchedPill(p),
        ],
        gap(7),
        _tags(p.tags.take(3).toList()),
      ],
    );
  }

  Widget _matchedPill(Place p) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: kMint.withOpacity(.11),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: kMint.withOpacity(.20)),
      ),
      child: Text(
        '${p.matchedProductName} hazır: ${p.matchedProductPrice}',
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: kMint,
          fontWeight: FontWeight.w900,
          fontSize: 11,
        ),
      ),
    );
  }

  Widget _tags(List<String> list) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: list.map((tag) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: kCoffee.withOpacity(.18),
            borderRadius: BorderRadius.circular(99),
          ),
          child: Text(
            tag,
            style: TextStyle(
              color: kLatte.withOpacity(.88),
              fontSize: 10,
              fontWeight: FontWeight.w800,
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _emptyText(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(.14),
        borderRadius: BorderRadius.circular(22),
      ),
      child: AppText.body(message, align: TextAlign.center),
    );
  }

  Widget _map(List<Place> filtered, List<DocumentSnapshot> rawDocs) {
    return Stack(
      children: [
        GoogleMap(
          initialCameraPosition: CameraPosition(
            target: _currentPosition != null
                ? LatLng(_currentPosition!.latitude, _currentPosition!.longitude)
                : const LatLng(39.9334, 32.8597),
            zoom: _currentPosition != null ? 14.0 : 6.2, 
          ),
          cameraTargetBounds: CameraTargetBounds(
            LatLngBounds(
              southwest: const LatLng(35.5, 25.0), 
              northeast: const LatLng(42.5, 45.0),
            ),
          ),
          onMapCreated: (controller) {
            mapController = controller;
            controller.setMapStyle(_creamMapStyle);
          },
          markers: _getMarkers(filtered),
          myLocationEnabled: locationPermissionGranted,
          myLocationButtonEnabled: locationPermissionGranted,
          zoomControlsEnabled: false,
          compassEnabled: false,
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _search(rawDocs),
                gap(12),
                _chips(), 
                if (type != 'all') _subFilters(),
              ],
            ),
          ),
        ),
        if (search.isNotEmpty)
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 140, 18, 0),
              child: SingleChildScrollView(
                child: _smartSearchListView(filtered),
              ),
            ),
          ),
        if (search.isEmpty)
          DraggableScrollableSheet(
            initialChildSize: 0.28, 
            minChildSize: 0.12,    
            maxChildSize: 0.75,    
            builder: (context, scrollController) {
              return Container(
                decoration: BoxDecoration(
                  color: kCard.withOpacity(.96),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(.35),
                      blurRadius: 18,
                      offset: const Offset(0, -4),
                    )
                  ],
                ),
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                    child: ListView.builder(
                      controller: scrollController,
                      padding: const EdgeInsets.fromLTRB(18, 12, 18, 90),
                      itemCount: filtered.length + 1,
                      itemBuilder: (context, index) {
                        if (index == 0) {
                          return Column(
                            children: [
                              Center(
                                child: Container(
                                  height: 5,
                                  width: 45,
                                  decoration: BoxDecoration(
                                    color: kLatte.withOpacity(.45),
                                    borderRadius: BorderRadius.circular(99),
                                  ),
                                ),
                              ),
                              gap(12),
                              Center(
                                child: AppText.title(
                                  type == 'cafe' 
                                      ? 'Kayıtlı Cafeler' 
                                      : (type == 'restaurant' ? 'Kayıtlı Restoranlar' : 'Tüm Mekanlar'),
                                  size: 15,
                                ),
                              ),
                              gap(12),
                            ],
                          );
                        }
                        final p = filtered[index - 1];
                        return _placeTile(p, index: index);
                      },
                    ),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }

  Widget _chips() {
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: () => _selectType('cafe'),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              height: 46,
              decoration: BoxDecoration(
                gradient: type == 'cafe' ? const LinearGradient(colors: [kGold, kCoffee]) : null,
                color: type == 'cafe' ? null : kCardSoft.withOpacity(.8),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: type == 'cafe' ? kGold.withOpacity(.28) : Colors.white.withOpacity(.06),
                ),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.local_cafe_rounded, color: kCream, size: 16),
                  SizedBox(width: 8),
                  Text('Cafe', style: TextStyle(color: kCream, fontWeight: FontWeight.w900, fontSize: 13)),
                ],
              ),
            ),
          ),
        ),
        gapW(12),
        Expanded(
          child: GestureDetector(
            onTap: () => _selectType('restaurant'),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              height: 46,
              decoration: BoxDecoration(
                gradient: type == 'restaurant' ? const LinearGradient(colors: [kGold, kCoffee]) : null,
                color: type == 'restaurant' ? null : kCardSoft.withOpacity(.8),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: type == 'restaurant' ? kGold.withOpacity(.28) : Colors.white.withOpacity(.06),
                ),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.restaurant_rounded, color: kCream, size: 16),
                  SizedBox(width: 8),
                  Text('Restoran', style: TextStyle(color: kCream, fontWeight: FontWeight.w900, fontSize: 13)),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _selectType(String value) {
    setState(() {
      type = value;
      activeFilters.clear();
    });
  }

  Widget _subFilters() {
    final options = type == 'cafe' ? cafeFilterOptions : restFilterOptions;

    return Container(
      margin: const EdgeInsets.only(top: 10),
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: options.length,
        separatorBuilder: (_, __) => gapW(8),
        itemBuilder: (context, index) {
          final option = options[index];

          return premiumChip(
            label: option,
            selected: activeFilters.contains(option),
            onTap: () => toggleFilter(option),
          );
        },
      ),
    );
  }

  void _showPlaceDetailsSheet(Place p) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return GlassCard(
          radius: 34,
          padding: const EdgeInsets.fromLTRB(22, 14, 22, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  height: 5,
                  width: 48,
                  decoration: BoxDecoration(
                    color: kLatte.withOpacity(.45),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              gap(20),
              _sheetCover(p),
              gap(20),
              Row(
                children: [
                  Expanded(
                    child: AppText.title(p.name, size: 23, maxLines: 1),
                  ),
                  _ratingBadge(p.rating),
                ],
              ),
              gap(10),
              if (p.matchedByMenu) ...[
                _matchedCard(p),
                gap(12),
              ],
              AppText.body('${p.distance} uzakta • ${p.city}, ${p.district}'),
              gap(15),
              _tags(p.tags),
              gap(24),
              PremiumButton(
                text: 'Mekanı İncele',
                icon: Icons.storefront_rounded,
                onTap: () {
                  Navigator.pop(context);
                  _openDetail(p);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _sheetCover(Place p) {
    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance.collection('businesses').doc(p.id).get(),
      builder: (context, snapshot) {
        String? coverUrl;

        if (snapshot.hasData && snapshot.data!.data() != null) {
          coverUrl = (snapshot.data!.data() as Map<String, dynamic>)['coverImageUrl'];
        }

        return Container(
          height: 176,
          width: double.infinity,
          decoration: BoxDecoration(
            color: kCoffee,
            borderRadius: BorderRadius.circular(26),
            image: coverUrl != null
                ? DecorationImage(
                    image: NetworkImage(coverUrl),
                    fit: BoxFit.cover,
                    colorFilter: ColorFilter.mode(
                      Colors.black.withOpacity(.36),
                      BlendMode.darken,
                    ),
                  )
                : null,
          ),
          child: Stack(
            children: [
              if (coverUrl == null)
                const Center(
                  child: Icon(
                    Icons.storefront_rounded,
                    color: Colors.white54,
                    size: 62,
                  ),
                ),
              Positioned(
                left: 16,
                bottom: 16,
                child: premiumChip(
                  label: p.type == 'cafe' ? 'Cafe' : 'Restoran',
                  selected: true,
                  icon: p.type == 'cafe'
                      ? Icons.local_cafe_rounded
                      : Icons.restaurant_rounded,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _ratingBadge(double rating) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: kGold.withOpacity(.13),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: kGold.withOpacity(.22)),
      ),
      child: Row(
        children: [
          const Icon(Icons.star_rounded, color: kGold, size: 18),
          gapW(4),
          Text(
            '$rating',
            style: const TextStyle(
              fontWeight: FontWeight.w900,
              color: kCream,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _matchedCard(Place p) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: kMint.withOpacity(.10),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: kMint.withOpacity(.22)),
      ),
      child: Row(
        children: [
          const Icon(Icons.check_circle_rounded, color: kMint, size: 21),
          gapW(10),
          Expanded(
            child: Text(
              'Aradığınız "${p.matchedProductName}" burada hazır • ${p.matchedProductPrice}',
              style: const TextStyle(
                color: kMint,
                fontWeight: FontWeight.w900,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _openDetail(Place p) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CustomerDetailScreen(
          businessId: p.id,
          businessName: p.name,
        ),
      ),
    );
  }

  Widget _favorites(List<Place> favoriteList) {
    return _page([
      _simpleHeader(
        titleText: 'Favorilerim',
        subtitle: 'Kaydettiğin mekanlara hızlıca ulaş.',
        icon: Icons.favorite_rounded,
      ),
      gap(18),
      if (favoriteList.isEmpty)
        _emptyBigState(
          icon: Icons.favorite_border_rounded,
          titleText: 'Henüz favori mekan yok',
          subtitle: 'Beğendiğin mekanları kalp ikonuyla buraya ekleyebilirsin.',
        )
      else
        ...favoriteList
            .asMap()
            .entries
            .map((e) => _placeTile(e.value, index: e.key)),
    ]);
  }

  Widget _profile() {
    final user = FirebaseAuth.instance.currentUser;

    return _page([
      _simpleHeader(
        titleText: 'Profilim',
        subtitle: 'Hesap bilgilerin ve yasal dokümanlar.',
        icon: Icons.person_rounded,
      ),
      gap(24),
      
      if (user == null)
        _guestProfileCard()
      else
        _userProfileCard(user.uid),
        
      gap(24),
      AppText.title('Uygulama & Yasal', size: 16),
      gap(12),
      _legalMenu(),
      
      gap(24),
      if (user != null) _logoutButton(),
    ]);
  }

  Widget _guestProfileCard() {
    return GlassCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          IconBox(icon: Icons.person_off_rounded, color: kLatte.withOpacity(0.5), size: 64),
          gap(14),
          AppText.title('Misafir Kullanıcı', size: 18),
          gap(6),
          AppText.body('Tam deneyim için hesabınıza giriş yapın.', align: TextAlign.center),
          gap(16),
          PremiumButton(
            text: 'Kayıt Ol / Giriş Yap',
            icon: Icons.login_rounded,
            onTap: () => Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const EntryScreen()), (route) => false),
          )
        ],
      ),
    );
  }

  Widget _userProfileCard(String uid) {
    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance.collection('customers').doc(uid).get(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator(color: kGold));
        
        var data = snapshot.data!.data() as Map<String, dynamic>? ?? {};
        String fullName = data.containsKey('firstName') ? '${data['firstName']} ${data['lastName']}' : 'Kullanıcı';
        String age = data.containsKey('age') ? '${data['age']} Yaşında' : '';
        String email = data['email'] ?? FirebaseAuth.instance.currentUser?.email ?? '';

        return GlassCard(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                height: 64, width: 64,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [kGold, kCoffee]),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Center(child: Text(fullName[0].toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900))),
              ),
              gapW(16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(fullName, style: const TextStyle(color: kCream, fontSize: 18, fontWeight: FontWeight.w900)),
                    gap(2),
                    Text(email, style: TextStyle(color: kLatte.withOpacity(0.8), fontSize: 12)),
                    if (age.isNotEmpty) ...[
                      gap(4),
                      premiumChip(label: age, selected: false),
                    ]
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _legalMenu() {
    return GlassCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          _menuItem('Hakkımızda', Icons.info_outline_rounded, () => _openLegal('Hakkımızda', LegalTexts.aboutUs)),
          const Divider(color: Colors.white12, height: 1),
          _menuItem('Kullanıcı Sözleşmesi', Icons.description_outlined, () => _openLegal('Kullanıcı Sözleşmesi', LegalTexts.termsOfService)),
          const Divider(color: Colors.white12, height: 1),
          _menuItem('Gizlilik Politikası', Icons.privacy_tip_outlined, () => _openLegal('Gizlilik Politikası', LegalTexts.privacyPolicy)),
        ],
      ),
    );
  }

  Widget _menuItem(String title, IconData icon, VoidCallback onTap) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      leading: IconBox(icon: icon, color: kGold, size: 40),
      title: Text(title, style: const TextStyle(color: kCream, fontWeight: FontWeight.w700, fontSize: 14)),
      trailing: const Icon(Icons.arrow_forward_ios_rounded, color: kGold, size: 14),
    );
  }

  void _openLegal(String title, String content) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => LegalDocumentScreen(title: title, content: content)));
  }

  Widget _logoutButton() {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: OutlinedButton.icon(
        onPressed: () async {
          await FirebaseAuth.instance.signOut();
          if (mounted) {
            Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const EntryScreen()), (route) => false);
          }
        },
        icon: const Icon(Icons.logout_rounded, color: kSoftRed),
        label: const Text('Çıkış Yap', style: TextStyle(color: kSoftRed, fontWeight: FontWeight.w900)),
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: kSoftRed.withOpacity(0.3)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
      ),
    );
  }

  Widget _simpleHeader({required String titleText, required String subtitle, required IconData icon}) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText.title(titleText, size: 28),
              gap(6),
              AppText.body(subtitle),
            ],
          ),
        ),
        IconBox(icon: icon, color: kGold, size: 56),
      ],
    );
  }

  Widget _emptyBigState({
    required IconData icon,
    required String titleText,
    required String subtitle,
  }) {
    return GlassCard(
      padding: const EdgeInsets.all(28),
      child: Column(
        children: [
          Icon(icon, size: 62, color: kLatte.withOpacity(.38)),
          gap(14),
          AppText.title(titleText, size: 18, align: TextAlign.center),
          gap(7),
          AppText.body(subtitle, align: TextAlign.center),
        ],
      ),
    );
  }
}

Widget gap(double h) => SizedBox(height: h);
Widget gapW(double w) => SizedBox(width: w);