import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/tiket_model.dart';

class ApiService {
  static const String baseUrl = 'http://localhost/travelhub_api';

  // PERUBAHAN: decode aman. Jika PHP membalas HTML (error), isi error aslinya
  // dicetak ke Debug Console dan dikembalikan sebagai {success:false, error:...}
  // sehingga tidak lagi muncul "Unexpected token '<'".
  static Map<String, dynamic> _decodeMap(http.Response response, String label) {
    print('📨 $label STATUS: ${response.statusCode}');
    print('📨 $label BODY: ${response.body}');
    try {
      final decoded = json.decode(response.body);
      if (decoded is Map<String, dynamic>) return decoded;
      return {'success': false, 'error': 'Balasan bukan objek JSON: ${response.body}'};
    } catch (_) {
      final body = response.body;
      final potongan = body.length > 300 ? body.substring(0, 300) : body;
      return {'success': false, 'error': 'Balasan server bukan JSON: $potongan'};
    }
  }

  // ==================== TIKET ====================
  static Future<List<Tiket>> getTikets() async {
    try {
      final url = '$baseUrl/tiket.php';
      print('📡 URL: $url');

      final response = await http.get(Uri.parse(url));

      print('✅ Status: ${response.statusCode}');
      print('📦 Body length: ${response.body.length}');

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        print('📊 Jumlah data dari API: ${data.length}');

        final List<Tiket> tikets = [];
        for (var item in data) {
          try {
            tikets.add(Tiket.fromJson(item));
          } catch (e) {
            print('❌ Error parsing item: $e');
          }
        }
        print('✅ Berhasil parsing: ${tikets.length} tiket');
        return tikets;
      }
      return [];
    } catch (e) {
      print('❌ Error getTikets: $e');
      return [];
    }
  }

  static Future<Map<String, dynamic>> addTiket(Map<String, dynamic> data) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/tiket.php'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(data),
      );
      return json.decode(response.body);
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  static Future<Map<String, dynamic>> updateTiket(String id, Map<String, dynamic> data) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/tiket.php?id=$id&_method=PUT'),
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: data,
      );
      return json.decode(response.body);
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  static Future<Map<String, dynamic>> deleteTiket(String id) async {
    try {
      final response = await http.delete(Uri.parse('$baseUrl/tiket.php?id=$id'));
      return json.decode(response.body);
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  // ==================== AUTH ====================
  static Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login.php'),
        body: {'email': email, 'password': password},
      );
      print('Login response: ${response.body}');
      return json.decode(response.body);
    } catch (e) {
      print('Login error: $e');
      return {'success': false, 'message': e.toString()};
    }
  }

  static Future<Map<String, dynamic>> register(Map<String, dynamic> data) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/register.php'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(data),
      );
      print('Register response: ${response.body}');
      return json.decode(response.body);
    } catch (e) {
      print('Register error: $e');
      return {'success': false, 'message': e.toString()};
    }
  }

  // ==================== PESANAN ====================
  static Future<List<dynamic>> getPesanans({int? userId}) async {
    try {
      String url = '$baseUrl/pesanan.php';
      if (userId != null) url += '?user_id=$userId';
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      return [];
    } catch (e) {
      print('Error getPesanans: $e');
      return [];
    }
  }

  // PERUBAHAN: memakai _decodeMap agar error PHP terlihat jelas
  static Future<Map<String, dynamic>> addPesanan(Map<String, dynamic> data) async {
    try {
      print('📤 addPesanan KIRIM: ${json.encode(data)}');
      final response = await http.post(
        Uri.parse('$baseUrl/pesanan.php'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(data),
      );
      return _decodeMap(response, 'addPesanan');
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  static Future<Map<String, dynamic>> cancelPesanan(String id) async {
    try {
      final response = await http.delete(Uri.parse('$baseUrl/pesanan.php?id=$id'));
      return json.decode(response.body);
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  // ==================== USER ====================
  static Future<List<dynamic>> getUsers() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/user.php'));
      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  static Future<Map<String, dynamic>> addUser(Map<String, dynamic> data) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/user.php'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(data),
      );
      return json.decode(response.body);
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  static Future<Map<String, dynamic>> deleteUser(String id) async {
    try {
      final response = await http.delete(Uri.parse('$baseUrl/user.php?id=$id'));
      return json.decode(response.body);
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }
}