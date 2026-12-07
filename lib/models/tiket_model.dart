enum Kategori {
  pesawat,
  kereta,
  bus,
  hotel,
}

class Tiket {
  final String id;
  final String nama;
  final String gambar;
  int harga;
  final String asal;
  final String tujuan;
  final Kategori kategori;
  final String? kelas;
  final double? rating;
  final String? fasilitas;

  Tiket({
    required this.id,
    required this.nama,
    required this.gambar,
    required this.harga,
    required this.asal,
    required this.tujuan,
    required this.kategori,
    this.kelas,
    this.rating,
    this.fasilitas,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'nama': nama,
    'gambar': gambar,
    'harga': harga,
    'asal': asal,
    'tujuan': tujuan,
    'kategori': kategori.index,
    'kelas': kelas,
    'rating': rating,
    'fasilitas': fasilitas,
  };

  factory Tiket.fromJson(Map<String, dynamic> json) {
    // Handle harga dengan aman
    int hargaValue = 0;
    if (json['harga'] != null) {
      if (json['harga'] is int) {
        hargaValue = json['harga'];
      } else if (json['harga'] is String) {
        hargaValue = int.tryParse(json['harga']) ?? 0;
      }
    }

    // Handle kategori
    int kategoriIndex = 0;
    if (json['kategori'] != null) {
      if (json['kategori'] is int) {
        kategoriIndex = json['kategori'];
      } else if (json['kategori'] is String) {
        if (json['kategori'] == 'pesawat') kategoriIndex = 0;
        else if (json['kategori'] == 'kereta') kategoriIndex = 1;
        else if (json['kategori'] == 'bus') kategoriIndex = 2;
        else if (json['kategori'] == 'hotel') kategoriIndex = 3;
        else kategoriIndex = int.tryParse(json['kategori']) ?? 0;
      }
    }

    return Tiket(
      id: json['id']?.toString() ?? '',
      nama: json['nama'] ?? '',
      gambar: json['gambar'] ?? '✈️',
      harga: hargaValue,
      asal: json['asal'] ?? '',
      tujuan: json['tujuan'] ?? '',
      kategori: Kategori.values[kategoriIndex],
      kelas: json['kelas'],
      rating: json['rating'] != null ? double.tryParse(json['rating'].toString()) : null,
      fasilitas: json['fasilitas'],
    );
  }
}

class Pemesanan {
  final String id;
  final Tiket tiket;
  final String tanggal;
  final int jumlahPenumpang;
  final List<String> kursi;
  final int totalHarga;
  final String status;
  final String metodeBayar;
  final String kodeBooking;

  Pemesanan({
    required this.id,
    required this.tiket,
    required this.tanggal,
    required this.jumlahPenumpang,
    required this.kursi,
    required this.totalHarga,
    required this.status,
    required this.metodeBayar,
    required this.kodeBooking,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'tiket': tiket.toJson(),
    'tanggal': tanggal,
    'jumlahPenumpang': jumlahPenumpang,
    'kursi': kursi,
    'totalHarga': totalHarga,
    'status': status,
    'metodeBayar': metodeBayar,
    'kodeBooking': kodeBooking,
  };

  factory Pemesanan.fromJson(Map<String, dynamic> json) => Pemesanan(
    id: json['id'].toString(),
    tiket: Tiket.fromJson(json['tiket']),
    tanggal: json['tanggal'],
    jumlahPenumpang: json['jumlahPenumpang'],
    kursi: List<String>.from(json['kursi']),
    totalHarga: json['totalHarga'],
    status: json['status'],
    metodeBayar: json['metodeBayar'],
    kodeBooking: json['kodeBooking'],
  );
}