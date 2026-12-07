import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'admin_tiket_screen.dart';
import 'admin_pesanan_screen.dart';
import 'admin_user_screen.dart';
import '../screens/login_screen.dart';  // ✅ GANTI dari splash_screen ke login_screen

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({Key? key}) : super(key: key);

  final List<Map<String, dynamic>> menu = const [
    {'icon': Icons.airplane_ticket, 'title': 'Kelola Tiket', 'color': Colors.blue, 'route': 'tiket'},
    {'icon': Icons.history, 'title': 'Semua Pesanan', 'color': Colors.green, 'route': 'pesanan'},
    {'icon': Icons.people, 'title': 'Kelola User', 'color': Colors.orange, 'route': 'user'},
    {'icon': Icons.bar_chart, 'title': 'Laporan', 'color': Colors.purple, 'route': 'laporan'},
  ];

  Future<void> _logout(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('isLoggedIn');       // ✅ Hapus semua session
    await prefs.remove('userId');
    await prefs.remove('userName');
    await prefs.remove('userEmail');
    await prefs.remove('userRole');
    await prefs.remove('isAdminLoggedIn');  // ✅ Hapus admin session
    
    if (context.mounted) {
      // ✅ LANGSUNG KE LOGIN SCREEN (BUKAN SPLASH)
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  void _navigateTo(BuildContext context, String route) {
    if (route == 'tiket') {
      Navigator.push(context, MaterialPageRoute(builder: (context) => AdminTiketScreen()));
    } else if (route == 'pesanan') {
      Navigator.push(context, MaterialPageRoute(builder: (context) => AdminPesananScreen()));
    } else if (route == 'user') {
      Navigator.push(context, MaterialPageRoute(builder: (context) => AdminUserScreen()));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Fitur laporan sedang dalam pengembangan')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Admin'),
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _logout(context),
            tooltip: 'Logout',
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.red.shade50, Colors.white],
          ),
        ),
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(color: Colors.grey.withOpacity(0.2), blurRadius: 10),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: const Icon(Icons.admin_panel_settings, size: 40, color: Colors.red),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Selamat Datang, Admin!', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      Text('Kelola tiket, pesanan, dan user', style: TextStyle(color: Colors.grey.shade600)),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: const [
                  Text('Menu Administrasi', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1A237E))),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 1.1,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                ),
                itemCount: menu.length,
                itemBuilder: (context, index) {
                  final item = menu[index];
                  return GestureDetector(
                    onTap: () => _navigateTo(context, item['route']),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(color: Colors.grey.withOpacity(0.15), blurRadius: 10, offset: const Offset(0, 5)),
                        ],
                        border: Border.all(color: (item['color'] as Color).withOpacity(0.3), width: 2),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: (item['color'] as Color).withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(item['icon'], size: 45, color: item['color']),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            item['title'],
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: item['color']),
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
    );
  }
}