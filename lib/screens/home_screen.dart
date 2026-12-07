import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/tiket_model.dart';
import 'login_screen.dart';
import 'promo_detail_screen.dart';
import 'history_screen.dart';
import 'profile_screen.dart';
import 'payment_screen.dart';
import '../services/auth_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Tiket> semuaTiket = [];
  bool _isLoading = true;
  int _currentImageIndex = 0;
  int _currentIndex = 0;
  int _selectedMenu = 0;
  String _userName = '';
  
  List<Tiket> _destinationTickets = [];
  bool _showDestinationResult = false;
  String _selectedDestination = '';
  bool _isSearching = false;

  String _selectedLocation = 'Tokyo';
  DateTime _checkInDate = DateTime.now();
  DateTime _checkOutDate = DateTime.now().add(const Duration(days: 1));
  int _adultCount = 2;
  int _childCount = 0;
  int _roomCount = 1;

  final List<Map<String, dynamic>> menus = [
    {'icon': Icons.hotel, 'name': 'Hotel', 'color': Colors.purple},
    {'icon': Icons.flight, 'name': 'Pesawat', 'color': Colors.blue},
    {'icon': Icons.train, 'name': 'Kereta', 'color': Colors.green},
    {'icon': Icons.directions_bus, 'name': 'Bus', 'color': Colors.orange},
  ];

  final List<String> popularDestinations = [
    'Tokyo', 'Bali', 'Jakarta', 'Bandung', 'Surabaya', 'Yogyakarta', 'Seoul', 'Paris', 'London'
  ];

  final List<String> backgroundImages = [
    'https://images.unsplash.com/photo-1469474968028-56623f02e42e?w=1600',
    'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=1600',
    'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=1600',
  ];

  final List<Map<String, dynamic>> destinations = [
    {'name': 'Bali', 'image': '🏝️', 'color': Colors.orange},
    {'name': 'Jakarta', 'image': '🏙️', 'color': Colors.blue},
    {'name': 'Bandung', 'image': '⛰️', 'color': Colors.green},
    {'name': 'Yogyakarta', 'image': '🛕', 'color': Colors.red},
    {'name': 'Tokyo', 'image': '🗼', 'color': Colors.red},
    {'name': 'Seoul', 'image': '🇰🇷', 'color': Colors.blue},
  ];

  final List<Map<String, dynamic>> promos = [
    {'title': 'Diskon 50% Hotel di Bali', 'subtitle': 'Kode: BALI50', 'image': '🏝️', 'color': Colors.orange},
    {'title': 'Tiket Pesawat Jakarta-Bali', 'subtitle': 'Mulai Rp 499.000', 'image': '✈️', 'color': Colors.blue},
    {'title': 'Promo Kereta Api', 'subtitle': 'Diskon 20% eksekutif', 'image': '🚆', 'color': Colors.green},
    {'title': 'Liburan ke Tokyo', 'subtitle': 'Diskon 30% + Hotel', 'image': '🗼', 'color': Colors.red},
  ];

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _loadTiket();
  }

  Future<void> _loadUserData() async {
    final session = await AuthService.getUserSession();
    setState(() {
      _userName = session['userName'] ?? 'Traveler';
    });
  }

  Future<void> _loadTiket() async {
    setState(() => _isLoading = true);
    final tikets = await ApiService.getTikets();
    setState(() {
      semuaTiket = tikets;
      _isLoading = false;
    });
  }

  List<Tiket> get filteredTiketByMenu {
    if (_selectedMenu == 0) {
      return semuaTiket.where((t) => t.kategori == Kategori.hotel).toList();
    } else if (_selectedMenu == 1) {
      return semuaTiket.where((t) => t.kategori == Kategori.pesawat).toList();
    } else if (_selectedMenu == 2) {
      return semuaTiket.where((t) => t.kategori == Kategori.kereta).toList();
    } else if (_selectedMenu == 3) {
      return semuaTiket.where((t) => t.kategori == Kategori.bus).toList();
    }
    return semuaTiket;
  }

  void _changeBackgroundImage() {
    setState(() {
      _currentImageIndex = (_currentImageIndex + 1) % backgroundImages.length;
    });
  }

  Future<void> _selectCheckInDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _checkInDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2027),
    );
    if (picked != null && picked != _checkInDate) {
      setState(() {
        _checkInDate = picked;
        if (_checkOutDate.isBefore(_checkInDate)) {
          _checkOutDate = _checkInDate.add(const Duration(days: 1));
        }
      });
    }
  }

  Future<void> _selectCheckOutDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _checkOutDate,
      firstDate: _checkInDate,
      lastDate: DateTime(2027),
    );
    if (picked != null && picked != _checkOutDate) {
      setState(() => _checkOutDate = picked);
    }
  }

  void _showGuestDialog() {
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) {
          return AlertDialog(
            title: const Text('Tamu dan Kamar'),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildCounterDialog('Dewasa', _adultCount, (v) => setStateDialog(() => _adultCount = v)),
                const Divider(),
                _buildCounterDialog('Anak', _childCount, (v) => setStateDialog(() => _childCount = v)),
                const Divider(),
                _buildCounterDialog('Kamar', _roomCount, (v) => setStateDialog(() => _roomCount = v)),
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
              ElevatedButton(
                onPressed: () {
                  setState(() {});
                  Navigator.pop(context);
                },
                child: const Text('Simpan'),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildCounterDialog(String title, int value, Function(int) onChanged) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: const TextStyle(fontSize: 16)),
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.remove, size: 20),
              onPressed: () => value > 0 ? onChanged(value - 1) : null,
              style: IconButton.styleFrom(backgroundColor: Colors.grey.shade100),
            ),
            Container(width: 40, alignment: Alignment.center,
              child: Text(value.toString(), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
            IconButton(
              icon: const Icon(Icons.add, size: 20),
              onPressed: () => onChanged(value + 1),
              style: IconButton.styleFrom(backgroundColor: Colors.grey.shade100),
            ),
          ],
        ),
      ],
    );
  }

  void _showLocationPicker() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Pilih Kota Tujuan'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: SizedBox(
          width: double.maxFinite,
          height: 350,
          child: ListView.builder(
            itemCount: popularDestinations.length,
            itemBuilder: (context, index) {
              final city = popularDestinations[index];
              return ListTile(
                leading: const Icon(Icons.location_on, color: Colors.blue),
                title: Text(city),
                onTap: () {
                  setState(() {
                    _selectedLocation = city;
                  });
                  Navigator.pop(context);
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  void _onDestinationTap(String destination) {
    final filtered = semuaTiket.where((tiket) =>
      tiket.tujuan.toLowerCase().contains(destination.toLowerCase()) ||
      tiket.asal.toLowerCase().contains(destination.toLowerCase())
    ).toList();
    
    setState(() {
      _destinationTickets = filtered;
      _selectedDestination = destination;
      _showDestinationResult = true;
      _isSearching = true;
    });
  }

  void _clearDestinationResult() {
    setState(() {
      _showDestinationResult = false;
      _destinationTickets = [];
      _selectedDestination = '';
      _isSearching = false;
    });
  }

  void _searchTickets() {
    final filtered = semuaTiket.where((tiket) =>
      tiket.tujuan.toLowerCase().contains(_selectedLocation.toLowerCase()) ||
      tiket.asal.toLowerCase().contains(_selectedLocation.toLowerCase())
    ).toList();
    
    setState(() {
      _destinationTickets = filtered;
      _selectedDestination = _selectedLocation;
      _showDestinationResult = true;
      _isSearching = true;
    });
  }

  String _getMonthName(int month) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
    return months[month - 1];
  }

  Widget _getBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    
    if (_currentIndex == 1) {
      return const HistoryScreen();
    } else if (_currentIndex == 2) {
      return const ProfileScreen();
    }
    
    return _buildHomeContent();
  }

  Widget _buildTicketCard(Tiket tiket) {
    Color color;
    IconData icon;
    switch (tiket.kategori) {
      case Kategori.pesawat:
        color = Colors.blue;
        icon = Icons.flight;
        break;
      case Kategori.kereta:
        color = Colors.green;
        icon = Icons.train;
        break;
      case Kategori.bus:
        color = Colors.orange;
        icon = Icons.directions_bus;
        break;
      case Kategori.hotel:
        color = Colors.purple;
        icon = Icons.hotel;
        break;
    }

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PaymentScreen(
              tiket: tiket,
              tanggal: _checkInDate,
              kursi: ['A1'],
              totalHarga: tiket.harga,
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.08),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 55,
              height: 55,
              margin: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [color, color.withOpacity(0.7)],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  tiket.gambar,
                  style: const TextStyle(fontSize: 28),
                ),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tiket.nama,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Icon(icon, size: 11, color: color),
                      const SizedBox(width: 3),
                      Text(
                        tiket.kategori.toString().split('.').last.toUpperCase(),
                        style: TextStyle(
                          fontSize: 9,
                          color: color,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${tiket.asal} → ${tiket.tujuan}',
                    style: const TextStyle(
                      fontSize: 10,
                      color: Colors.grey,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Rp ${tiket.harga}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.chevron_right,
                  size: 14,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTicketList(List<Tiket> tikets, {String title = '', bool showTitle = true}) {
    if (tikets.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(30),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Center(
          child: Text(
            'Tidak ada tiket tersedia',
            style: TextStyle(fontSize: 13, color: Colors.grey),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showTitle && title.isNotEmpty) ...[
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
        ],
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: tikets.length,
          itemBuilder: (context, index) {
            return _buildTicketCard(tikets[index]);
          },
        ),
      ],
    );
  }

  Widget _buildHomeContent() {
    return RefreshIndicator(
      onRefresh: _loadTiket,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          children: [
            // Header dengan Background - DENGAN SAPAAN NAMA
            GestureDetector(
              onTap: _changeBackgroundImage,
              child: Container(
                height: 420,
                width: double.infinity,
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: NetworkImage(backgroundImages[_currentImageIndex]),
                    fit: BoxFit.cover,
                    colorFilter: ColorFilter.mode(
                      Colors.black.withOpacity(0.45),
                      BlendMode.darken,
                    ),
                  ),
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(30),
                    bottomRight: Radius.circular(30),
                  ),
                ),
                child: SafeArea(
                  child: Stack(
                    children: [
                      // ICON DEKORASI DI SUDUT
                      Positioned(
                        top: 20,
                        left: 20,
                        child: Icon(Icons.hotel, size: 40, color: Colors.white.withOpacity(0.3)),
                      ),
                      Positioned(
                        top: 60,
                        right: 20,
                        child: Icon(Icons.flight, size: 50, color: Colors.white.withOpacity(0.25)),
                      ),
                      Positioned(
                        bottom: 80,
                        left: 30,
                        child: Icon(Icons.train, size: 45, color: Colors.white.withOpacity(0.25)),
                      ),
                      Positioned(
                        bottom: 100,
                        right: 40,
                        child: Icon(Icons.directions_bus, size: 40, color: Colors.white.withOpacity(0.25)),
                      ),
                      
                      // TULISAN DI TENGAH + SAPAAN NAMA
                      Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const SizedBox(height: 20),
                            // ✅ SAPAAN NAMA
                            Text(
                              'Halo, $_userName! 👋',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w500,
                                color: Colors.white.withOpacity(0.95),
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Jelajahi Dunia',
                              style: TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                letterSpacing: 1.5,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Temukan pengalaman liburan terbaik',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.white.withOpacity(0.9),
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      // MENU HORIZONTAL DI TENGAH BAWAH
                      Positioned(
                        bottom: 20,
                        left: 0,
                        right: 0,
                        child: Center(
                          child: Container(
                            height: 50,
                            child: ListView.builder(
                              shrinkWrap: true,
                              scrollDirection: Axis.horizontal,
                              itemCount: menus.length,
                              itemBuilder: (context, index) {
                                final menu = menus[index];
                                final isSelected = _selectedMenu == index;
                                return GestureDetector(
                                  onTap: () => setState(() => _selectedMenu = index),
                                  child: Container(
                                    margin: const EdgeInsets.symmetric(horizontal: 8),
                                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: isSelected ? menu['color'] : Colors.white.withOpacity(0.9),
                                      borderRadius: BorderRadius.circular(30),
                                      boxShadow: isSelected
                                          ? [
                                              BoxShadow(
                                                color: menu['color'].withOpacity(0.4),
                                                blurRadius: 8,
                                                offset: const Offset(0, 3),
                                              ),
                                            ]
                                          : [],
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(menu['icon'], size: 18, color: isSelected ? Colors.white : menu['color']),
                                        const SizedBox(width: 8),
                                        Text(
                                          menu['name'],
                                          style: TextStyle(
                                            color: isSelected ? Colors.white : menu['color'],
                                            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // ==================== LIST TIKET BERDASARKAN MENU ====================
            if (!_isSearching && !_showDestinationResult)
              _buildTicketList(
                filteredTiketByMenu,
                title: '${menus[_selectedMenu]['name']} Tersedia',
              ),

            // Destinasi Populer
            if (!_isSearching && !_showDestinationResult)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('✨ Destinasi Populer', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 80,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: destinations.length,
                        itemBuilder: (context, index) {
                          final dest = destinations[index];
                          return GestureDetector(
                            onTap: () => _onDestinationTap(dest['name']),
                            child: Container(
                              width: 70,
                              margin: const EdgeInsets.only(right: 10),
                              child: Column(
                                children: [
                                  Container(
                                    width: 50,
                                    height: 50,
                                    decoration: BoxDecoration(
                                      color: dest['color'].withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Center(
                                      child: Text(dest['image'], style: const TextStyle(fontSize: 28)),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    dest['name'],
                                    style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w500),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),

            // Hasil Pencarian Destinasi
            if (_showDestinationResult && _selectedDestination.isNotEmpty)
              Container(
                margin: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '🎯 Tiket ke $_selectedDestination',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        TextButton(
                          onPressed: _clearDestinationResult,
                          child: const Text('Tutup', style: TextStyle(fontSize: 12)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    _buildTicketList(_destinationTickets, showTitle: false),
                  ],
                ),
              ),

            const SizedBox(height: 16),

            // Promo
            if (!_isSearching && !_showDestinationResult)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.local_offer, color: Colors.red, size: 18),
                        SizedBox(width: 6),
                        Text('Promo & Penawaran', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: promos.length,
                      itemBuilder: (context, index) {
                        final promo = promos[index];
                        return GestureDetector(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => PromoDetailScreen(promo: promo)),
                          ),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [promo['color'].withOpacity(0.1), promo['color'].withOpacity(0.05)],
                              ),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: promo['color'].withOpacity(0.3)),
                            ),
                            child: ListTile(
                              dense: true,
                              leading: Container(
                                width: 45,
                                height: 45,
                                decoration: BoxDecoration(
                                  color: promo['color'].withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Center(
                                  child: Text(promo['image'], style: const TextStyle(fontSize: 24)),
                                ),
                              ),
                              title: Text(
                                promo['title'],
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                              ),
                              subtitle: Text(promo['subtitle'], style: const TextStyle(fontSize: 11)),
                              trailing: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: promo['color'],
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                child: const Text('Detail', style: TextStyle(color: Colors.white, fontSize: 10)),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 60),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('TravelHub', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: _getBody(),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.2),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          type: BottomNavigationBarType.fixed,
          selectedItemColor: const Color(0xFF1A237E),
          unselectedItemColor: Colors.grey,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Beranda'),
            BottomNavigationBarItem(icon: Icon(Icons.history), label: 'Riwayat'),
            BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profil'),
          ],
        ),
      ),
    );
  }
}