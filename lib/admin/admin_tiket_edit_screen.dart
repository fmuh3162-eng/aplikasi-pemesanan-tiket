import 'package:flutter/material.dart';
import '../models/tiket_model.dart';

class AdminTiketEditScreen extends StatefulWidget {
  final Tiket tiket;
  final int index;
  const AdminTiketEditScreen({Key? key, required this.tiket, required this.index}) : super(key: key);

  @override
  State<AdminTiketEditScreen> createState() => _AdminTiketEditScreenState();
}

class _AdminTiketEditScreenState extends State<AdminTiketEditScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _namaController;
  late TextEditingController _hargaController;
  late TextEditingController _asalController;
  late TextEditingController _tujuanController;
  
  late String _selectedKategori;
  late String _selectedGambar;
  late String _selectedKelas;

  final List<Map<String, dynamic>> kategoriList = [
    {'name': 'Pesawat', 'value': 'pesawat', 'icon': '✈️'},
    {'name': 'Kereta', 'value': 'kereta', 'icon': '🚆'},
    {'name': 'Bus', 'value': 'bus', 'icon': '🚌'},
    {'name': 'Hotel', 'value': 'hotel', 'icon': '🏡'},
  ];

  final List<String> kelasList = ['Economy', 'Business', 'Executive', 'First Class'];

  @override
  void initState() {
    super.initState();
    _namaController = TextEditingController(text: widget.tiket.nama);
    _hargaController = TextEditingController(text: widget.tiket.harga.toString());
    _asalController = TextEditingController(text: widget.tiket.asal);
    _tujuanController = TextEditingController(text: widget.tiket.tujuan);
    
    switch (widget.tiket.kategori) {
      case Kategori.pesawat:
        _selectedKategori = 'pesawat';
        _selectedGambar = '✈️';
        break;
      case Kategori.kereta:
        _selectedKategori = 'kereta';
        _selectedGambar = '🚆';
        break;
      case Kategori.bus:
        _selectedKategori = 'bus';
        _selectedGambar = '🚌';
        break;
      case Kategori.hotel:
        _selectedKategori = 'hotel';
        _selectedGambar = '🏡';
        break;
    }
    _selectedKelas = widget.tiket.kelas ?? 'Economy';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Tiket'),
        backgroundColor: Colors.orange,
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
                decoration: const InputDecoration(labelText: 'Nama Tiket', border: OutlineInputBorder()),
                validator: (value) => value!.isEmpty ? 'Isi nama tiket' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _hargaController,
                decoration: const InputDecoration(labelText: 'Harga', border: OutlineInputBorder()),
                keyboardType: TextInputType.number,
                validator: (value) => value!.isEmpty ? 'Isi harga' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _asalController,
                decoration: const InputDecoration(labelText: 'Kota Asal', border: OutlineInputBorder()),
                validator: (value) => value!.isEmpty ? 'Isi kota asal' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _tujuanController,
                decoration: const InputDecoration(labelText: 'Kota Tujuan', border: OutlineInputBorder()),
                validator: (value) => value!.isEmpty ? 'Isi kota tujuan' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedKategori,
                decoration: const InputDecoration(labelText: 'Kategori', border: OutlineInputBorder()),
                items: kategoriList.map((cat) {
                  return DropdownMenuItem<String>(
                    value: cat['value'] as String,
                    child: Row(children: [Text(cat['icon'] as String), const SizedBox(width: 8), Text(cat['name'] as String)]),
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
              if (_selectedKategori != 'hotel') ...[
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _selectedKelas,
                  decoration: const InputDecoration(labelText: 'Kelas', border: OutlineInputBorder()),
                  items: kelasList.map((kelas) {
                    return DropdownMenuItem<String>(value: kelas, child: Text(kelas));
                  }).toList(),
                  onChanged: (value) => setState(() => _selectedKelas = value!),
                ),
              ],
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

                    final tiketUpdate = Tiket(
                      id: widget.tiket.id,
                      nama: _namaController.text,
                      gambar: _selectedGambar,
                      harga: int.parse(_hargaController.text),
                      asal: _asalController.text,
                      tujuan: _tujuanController.text,
                      kategori: kategori,
                      kelas: _selectedKategori != 'hotel' ? _selectedKelas : null,
                    );
                    Navigator.pop(context, tiketUpdate);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('UPDATE', style: TextStyle(fontSize: 16)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}