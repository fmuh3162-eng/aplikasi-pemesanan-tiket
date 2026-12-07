import 'package:flutter/material.dart';
import '../models/tiket_model.dart';

class AdminTiketAddScreen extends StatefulWidget {
  const AdminTiketAddScreen({Key? key}) : super(key: key);

  @override
  State<AdminTiketAddScreen> createState() => _AdminTiketAddScreenState();
}

class _AdminTiketAddScreenState extends State<AdminTiketAddScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _hargaController = TextEditingController();
  final TextEditingController _asalController = TextEditingController();
  final TextEditingController _tujuanController = TextEditingController();
  
  String _selectedKategori = 'pesawat';
  String _selectedGambar = '✈️';
  String _selectedKelas = 'Economy';

  final List<Map<String, dynamic>> kategoriList = [
    {'name': 'Pesawat', 'value': 'pesawat', 'icon': '✈️'},
    {'name': 'Kereta', 'value': 'kereta', 'icon': '🚆'},
    {'name': 'Bus', 'value': 'bus', 'icon': '🚌'},
    {'name': 'Hotel', 'value': 'hotel', 'icon': '🏡'},
  ];

  final List<String> kelasList = ['Economy', 'Business', 'Executive', 'First Class'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah Tiket Baru'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Center(
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Center(child: Text(_selectedGambar, style: const TextStyle(fontSize: 45))),
                ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _namaController,
                decoration: const InputDecoration(
                  labelText: 'Nama Tiket',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.airplane_ticket),
                ),
                validator: (value) => value!.isEmpty ? 'Isi nama tiket' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _hargaController,
                decoration: const InputDecoration(
                  labelText: 'Harga',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.attach_money),
                ),
                keyboardType: TextInputType.number,
                validator: (value) => value!.isEmpty ? 'Isi harga' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _asalController,
                decoration: const InputDecoration(
                  labelText: 'Kota Asal',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.flight_takeoff),
                ),
                validator: (value) => value!.isEmpty ? 'Isi kota asal' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _tujuanController,
                decoration: const InputDecoration(
                  labelText: 'Kota Tujuan',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.flight_takeoff),
                ),
                validator: (value) => value!.isEmpty ? 'Isi kota tujuan' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedKategori,
                decoration: const InputDecoration(
                  labelText: 'Kategori',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.category),
                ),
                items: kategoriList.map((cat) {
                  return DropdownMenuItem<String>(
                    value: cat['value'] as String,
                    child: Row(
                      children: [
                        Text(cat['icon'] as String),
                        const SizedBox(width: 8),
                        Text(cat['name'] as String),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedKategori = value!;
                    final selected = kategoriList.firstWhere((cat) => cat['value'] == value);
                    _selectedGambar = selected['icon'] as String;
                  });
                },
              ),
              const SizedBox(height: 16),
              if (_selectedKategori != 'hotel')
                DropdownButtonFormField<String>(
                  value: _selectedKelas,
                  decoration: const InputDecoration(
                    labelText: 'Kelas',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.class_),
                  ),
                  items: kelasList.map((kelas) {
                    return DropdownMenuItem<String>(value: kelas, child: Text(kelas));
                  }).toList(),
                  onChanged: (value) => setState(() => _selectedKelas = value!),
                ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    Kategori kategori;
                    switch (_selectedKategori) {
                      case 'pesawat': kategori = Kategori.pesawat; break;
                      case 'kereta': kategori = Kategori.kereta; break;
                      case 'bus': kategori = Kategori.bus; break;
                      default: kategori = Kategori.hotel;
                    }

                    final tiketBaru = Tiket(
                      id: DateTime.now().millisecondsSinceEpoch.toString(),
                      nama: _namaController.text,
                      gambar: _selectedGambar,
                      harga: int.parse(_hargaController.text),
                      asal: _asalController.text,
                      tujuan: _tujuanController.text,
                      kategori: kategori,
                      kelas: _selectedKategori != 'hotel' ? _selectedKelas : null,
                    );

                    Navigator.pop(context, tiketBaru);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('SIMPAN', style: TextStyle(fontSize: 16)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}