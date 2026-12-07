import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/tiket_model.dart';
import '../services/api_service.dart'; // PERUBAHAN: untuk addPesanan
import '../services/auth_service.dart'; // PERUBAHAN: untuk mengambil user_id
import 'history_screen.dart';
import 'home_screen.dart';
import 'package:flutter/services.dart';
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class PaymentScreen extends StatefulWidget {
  final Tiket tiket;
  final DateTime tanggal;
  final List<String> kursi;
  final int totalHarga;
  const PaymentScreen({super.key, required this.tiket, required this.tanggal, required this.kursi, required this.totalHarga});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> with SingleTickerProviderStateMixin {
  String selectedMethod = 'qris';
  bool _isSaving = false; // PERUBAHAN: cegah klik ganda saat mengirim
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  final List<Map<String, dynamic>> paymentMethods = const [
    {'id': 'qris', 'name': 'QRIS', 'icon': Icons.qr_code_scanner, 'color': Colors.green, 'gradient': [Colors.green, Colors.lightGreen]},
    {'id': 'bca', 'name': 'BCA Mobile', 'icon': Icons.account_balance, 'color': Colors.blue, 'gradient': [Colors.blue, Colors.lightBlue]},
    {'id': 'mandiri', 'name': 'Mandiri Mobile', 'icon': Icons.account_balance, 'color': Colors.orange, 'gradient': [Colors.orange, Colors.deepOrange]},
    {'id': 'bni', 'name': 'BNI Mobile', 'icon': Icons.account_balance, 'color': Colors.red, 'gradient': [Colors.red, Colors.redAccent]},
    {'id': 'transfer', 'name': 'Transfer Bank', 'icon': Icons.credit_card, 'color': Colors.purple, 'gradient': [Colors.purple, Colors.deepPurple]},
    {'id': 'credit', 'name': 'Kartu Kredit', 'icon': Icons.credit_card, 'color': Colors.teal, 'gradient': [Colors.teal, Colors.cyan]},
  ];

  final List<Map<String, dynamic>> bankAccounts = const [
    {'name': 'BCA', 'icon': Icons.account_balance, 'color': Colors.blue, 'va': '8880 1234 5678 9012'},
    {'name': 'Mandiri', 'icon': Icons.account_balance, 'color': Colors.orange, 'va': '8890 1234 5678 9012'},
    {'name': 'BNI', 'icon': Icons.account_balance, 'color': Colors.red, 'va': '8860 1234 5678 9012'},
    {'name': 'BRI', 'icon': Icons.account_balance, 'color': Colors.green, 'va': '8850 1234 5678 9012'},
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(parent: _animationController, curve: Curves.easeIn);
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  // PERUBAHAN: kirim ke database lewat API dulu, baru simpan lokal.
  // addPesanan di ApiService menerima Map dan mengembalikan Map.
  // Mengembalikan true hanya jika API melaporkan berhasil.
  Future<bool> _savePemesanan(Pemesanan pemesanan) async {
    // PERUBAHAN: pesanan.php mewajibkan user_id, ambil dari sesi login
    final session = await AuthService.getUserSession();
    debugPrint('SESI LOGIN: $session'); // cek nama kunci id di sini
    final userId = int.tryParse(
        '${session['userId'] ?? session['user_id'] ?? session['id'] ?? ''}');
    if (userId == null) {
      debugPrint('user_id tidak ditemukan di sesi login');
      return false;
    }

    final hasil = await ApiService.addPesanan({
      'user_id': userId,
      'kode_booking': pemesanan.kodeBooking,
      'tiket_id': pemesanan.tiket.id,
      'tanggal': pemesanan.tanggal,
      'jumlah_penumpang': pemesanan.jumlahPenumpang,
      'kursi': pemesanan.kursi,
      'total_harga': pemesanan.totalHarga,
      'status': pemesanan.status,
      'metode_bayar': pemesanan.metodeBayar,
    });

    debugPrint('Balasan addPesanan: $hasil'); // lihat di Debug Console

    final berhasil = hasil['success'] == true ||
        hasil['status'] == 'success' ||
        hasil['status'] == true;
    if (!berhasil) return false;

    final prefs = await SharedPreferences.getInstance();
    final List<String> newList = prefs.getStringList('riwayat_pemesanan') ?? [];
    newList.add(json.encode(pemesanan.toJson()));
    await prefs.setStringList('riwayat_pemesanan', newList);
    HistoryScreen.riwayat.insert(0, pemesanan);
    return true;
  }

  // PERUBAHAN: logika tombol bayar dipindah ke fungsi sendiri
  Future<void> _onBayarPressed() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);

    final kodeBooking = 'TRV${DateTime.now().millisecondsSinceEpoch}';
    final pemesanan = Pemesanan(
      id: kodeBooking,
      tiket: widget.tiket,
      tanggal: '${widget.tanggal.day}/${widget.tanggal.month}/${widget.tanggal.year}',
      jumlahPenumpang: widget.kursi.length,
      kursi: widget.kursi,
      totalHarga: widget.totalHarga,
      status: 'Sukses',
      metodeBayar: _getPaymentMethodName(selectedMethod),
      kodeBooking: kodeBooking,
    );

    bool berhasil = false;
    try {
      berhasil = await _savePemesanan(pemesanan);
    } catch (_) {
      berhasil = false;
    }

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (berhasil) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => _buildSuccessDialog(pemesanan, _getPrimaryColor()),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal menyimpan pesanan. Kursi mungkin sudah terpakai atau server tidak terjangkau.'),
          duration: Duration(seconds: 3),
        ),
      );
    }
  }

  String _getPaymentMethodName(String id) {
    final method = paymentMethods.firstWhere((m) => m['id'] == id);
    return method['name'] as String;
  }

  Color _getPrimaryColor() {
    switch (widget.tiket.kategori) {
      case Kategori.pesawat: return Colors.blue;
      case Kategori.kereta: return Colors.green;
      case Kategori.bus: return Colors.orange;
      default: return Colors.purple;
    }
  }

  // GENERATE PDF STRUK
  Future<void> _generateAndPrintPDF(Pemesanan pemesanan) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.all(20),
        build: (pw.Context context) => [
          pw.Container(
            padding: pw.EdgeInsets.all(16),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.blue, width: 2),
              borderRadius: pw.BorderRadius.circular(10),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Center(
                  child: pw.Column(
                    children: [
                      pw.Text(
                        'TRAVELHUB',
                        style: pw.TextStyle(
                          fontSize: 24,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.blue,
                        ),
                      ),
                      pw.SizedBox(height: 5),
                      pw.Text(
                        'STRUK PEMBAYARAN',
                        style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
                      ),
                      pw.SizedBox(height: 10),
                      pw.Divider(),
                    ],
                  ),
                ),
                pw.SizedBox(height: 10),
                _buildPdfRow('Kode Booking', pemesanan.kodeBooking),
                _buildPdfRow('Tanggal Transaksi', DateTime.now().toString().substring(0, 19)),
                pw.SizedBox(height: 10),
                _buildPdfRow('Tiket', pemesanan.tiket.nama),
                _buildPdfRow('Rute', '${pemesanan.tiket.asal} → ${pemesanan.tiket.tujuan}'),
                _buildPdfRow('Tanggal Keberangkatan', pemesanan.tanggal),
                _buildPdfRow('Kursi', pemesanan.kursi.join(', ')),
                _buildPdfRow('Jumlah Penumpang', '${pemesanan.jumlahPenumpang} orang'),
                _buildPdfRow('Metode Pembayaran', pemesanan.metodeBayar),
                pw.SizedBox(height: 15),
                pw.Divider(),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      'TOTAL PEMBAYARAN',
                      style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
                    ),
                    pw.Text(
                      'Rp ${pemesanan.totalHarga}',
                      style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold, color: PdfColors.green),
                    ),
                  ],
                ),
                pw.SizedBox(height: 20),
                pw.Divider(),
                pw.Center(
                  child: pw.Column(
                    children: [
                      pw.Text(
                        'Terima kasih telah melakukan pemesanan',
                        style: pw.TextStyle(fontSize: 10),
                      ),
                      pw.SizedBox(height: 5),
                      pw.Text(
                        'Simpan struk ini sebagai bukti pembayaran',
                        style: pw.TextStyle(fontSize: 9, color: PdfColors.grey),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    await Printing.sharePdf(
      bytes: await pdf.save(),
      filename: 'Struk_TravelHub_${pemesanan.kodeBooking}.pdf',
    );
  }

  pw.Widget _buildPdfRow(String label, String value) {
    return pw.Padding(
      padding: pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label, style: pw.TextStyle(fontSize: 11, color: PdfColors.grey)),
          pw.Text(value, style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold)),
        ],
      ),
    );
  }

  // COPY STRUK KE CLIPBOARD
  void _copyStrukToClipboard(Pemesanan pemesanan) {
    final struk = '''
╔══════════════════════════════════════════════════════════════╗
║                    TRAVELHUB - STRUK PEMBAYARAN              ║
╠══════════════════════════════════════════════════════════════╣
║ Kode Booking   : ${pemesanan.kodeBooking}
║ Tanggal        : ${DateTime.now().toString().substring(0, 19)}
║ Tiket          : ${pemesanan.tiket.nama}
║ Rute           : ${pemesanan.tiket.asal} → ${pemesanan.tiket.tujuan}
║ Tanggal Berangkat : ${pemesanan.tanggal}
║ Kursi          : ${pemesanan.kursi.join(', ')}
║ Jumlah         : ${pemesanan.jumlahPenumpang} orang
║ Metode Bayar   : ${pemesanan.metodeBayar}
║ Total          : Rp ${pemesanan.totalHarga}
║ Status         : ${pemesanan.status}
╚══════════════════════════════════════════════════════════════╝
''';
    Clipboard.setData(ClipboardData(text: struk));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Struk berhasil disalin!'), duration: Duration(seconds: 2)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = _getPrimaryColor();
    final selectedMethodData = paymentMethods.firstWhere((m) => m['id'] == selectedMethod);
    final methodColor = selectedMethodData['color'] as Color;

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text('Pembayaran', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [primaryColor, primaryColor.withOpacity(0.8)],
            ),
          ),
        ),
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                margin: const EdgeInsets.all(12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [primaryColor, primaryColor.withOpacity(0.7)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(Icons.receipt_long, size: 20, color: primaryColor),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Total Pembayaran', style: TextStyle(color: Colors.white70, fontSize: 10)),
                          Text('Rp ${widget.totalHarga}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
                          Text(widget.tiket.nama, style: const TextStyle(color: Colors.white70, fontSize: 10), maxLines: 1, overflow: TextOverflow.ellipsis),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              Container(
                margin: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ExpansionTile(
                  leading: Icon(Icons.info_outline, color: primaryColor, size: 18),
                  title: const Text('Detail Pesanan', style: TextStyle(fontSize: 12)),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        children: [
                          _buildDetailRow('Rute', '${widget.tiket.asal} → ${widget.tiket.tujuan}'),
                          _buildDetailRow('Tanggal', '${widget.tanggal.day}/${widget.tanggal.month}/${widget.tanggal.year}'),
                          _buildDetailRow('Kursi', widget.kursi.join(', ')),
                          _buildDetailRow('Jumlah', '${widget.kursi.length} orang'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    Icon(Icons.payment, size: 16, color: primaryColor),
                    const SizedBox(width: 6),
                    const Text('Metode Pembayaran', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              const SizedBox(height: 8),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    childAspectRatio: 1.2,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                  ),
                  itemCount: paymentMethods.length,
                  itemBuilder: (context, index) {
                    final method = paymentMethods[index];
                    final isSelected = selectedMethod == method['id'];
                    return GestureDetector(
                      onTap: () => setState(() => selectedMethod = method['id'] as String),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        decoration: BoxDecoration(
                          gradient: isSelected ? LinearGradient(colors: method['gradient'] as List<Color>) : null,
                          color: isSelected ? null : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: isSelected ? method['color'] as Color : Colors.grey.shade200, width: isSelected ? 2 : 1),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(method['icon'] as IconData, size: 22, color: isSelected ? Colors.white : method['color'] as Color),
                            const SizedBox(height: 4),
                            Text(method['name'] as String, style: TextStyle(fontSize: 9, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal, color: isSelected ? Colors.white : Colors.grey.shade700)),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 12),

              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: Container(
                  key: ValueKey(selectedMethod),
                  margin: const EdgeInsets.all(12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: methodColor.withOpacity(0.2)),
                    boxShadow: [BoxShadow(color: methodColor.withOpacity(0.05), blurRadius: 8)],
                  ),
                  child: _buildPaymentDetail(methodColor),
                ),
              ),

              const SizedBox(height: 12),

              Padding(
                padding: const EdgeInsets.all(12),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Colors.green, Colors.lightGreen]),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ElevatedButton(
                    // PERUBAHAN: dinonaktifkan saat sedang mengirim
                    onPressed: _isSaving ? null : _onBayarPressed,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      minimumSize: const Size(double.infinity, 45),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: _isSaving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.lock_clock, size: 16),
                              SizedBox(width: 6),
                              Text('BAYAR SEKARANG', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                              SizedBox(width: 6),
                              Icon(Icons.arrow_forward, size: 16),
                            ],
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPaymentDetail(Color methodColor) {
    if (selectedMethod == 'qris') {
      return Column(
        children: [
          const Icon(Icons.qr_code_scanner, size: 28, color: Colors.green),
          const SizedBox(height: 4),
          const Text('Scan QR Code', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Container(
            width: 90,
            height: 90,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.green, width: 2),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.qr_code, size: 45, color: Colors.black),
                const SizedBox(height: 4),
                Text('Rp ${widget.totalHarga}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 10)),
                const Text('TravelHub', style: TextStyle(fontSize: 7, color: Colors.grey)),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(6)),
            child: const Row(
              children: [
                Icon(Icons.qr_code, size: 12, color: Colors.green),
                SizedBox(width: 4),
                Expanded(child: Text('GoPay, OVO, DANA', style: TextStyle(fontSize: 9, color: Colors.green))),
              ],
            ),
          ),
        ],
      );
    }

    if (selectedMethod == 'bca' || selectedMethod == 'mandiri' || selectedMethod == 'bni') {
      return Column(
        children: [
          Icon(Icons.account_balance, size: 28, color: methodColor),
          const SizedBox(height: 4),
          Text('${selectedMethod.toUpperCase()} Mobile', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: methodColor)),
          const SizedBox(height: 8),
          _buildStep('1', 'Buka aplikasi'),
          _buildStep('2', 'Pilih QRIS/Transfer'),
          _buildStep('3', 'Scan QR atau masukkan VA'),
          _buildStep('4', 'Konfirmasi'),
        ],
      );
    }

    if (selectedMethod == 'transfer') {
      return Column(
        children: [
          const Icon(Icons.credit_card, size: 28, color: Colors.purple),
          const SizedBox(height: 4),
          const Text('Virtual Account', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ...bankAccounts.map((bank) => _buildBankCard(bank)),
        ],
      );
    }

    return Column(
      children: [
        const Icon(Icons.credit_card, size: 28, color: Colors.teal),
        const SizedBox(height: 4),
        const Text('Kartu Kredit', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        _buildCreditCardField('Nomor Kartu', Icons.credit_card),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(child: _buildCreditCardField('MM/YY', Icons.calendar_today, isHalf: true)),
            const SizedBox(width: 6),
            Expanded(child: _buildCreditCardField('CVV', Icons.security, isHalf: true, obscure: true)),
          ],
        ),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
          Text(value, style: const TextStyle(fontSize: 10)),
        ],
      ),
    );
  }

  Widget _buildStep(String number, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Container(width: 18, height: 18, decoration: const BoxDecoration(color: Colors.green, shape: BoxShape.circle),
            child: Center(child: Text(number, style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)))),
          const SizedBox(width: 6),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 10))),
        ],
      ),
    );
  }

  Widget _buildBankCard(Map<String, dynamic> bank) {
    return Container(
      margin: const EdgeInsets.only(bottom: 5),
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: (bank['color'] as Color).withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(bank['icon'] as IconData, color: bank['color'] as Color, size: 16),
          const SizedBox(width: 6),
          Expanded(child: Text(bank['name'] as String, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 10))),
          Text('VA: ${bank['va']}', style: const TextStyle(fontSize: 9, color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildCreditCardField(String label, IconData icon, {bool isHalf = false, bool obscure = false}) {
    return TextField(
      obscureText: obscure,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(fontSize: 9),
        prefixIcon: Icon(icon, size: 14, color: Colors.grey),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      ),
      keyboardType: TextInputType.number,
    );
  }

  // DIALOG SUKSES DENGAN PDF
  Widget _buildSuccessDialog(Pemesanan pemesanan, Color primaryColor) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Column(
        children: [
          const Icon(Icons.check_circle, color: Colors.green, size: 45),
          const SizedBox(height: 6),
          const Text('Pembayaran Berhasil!', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: primaryColor.withOpacity(0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: primaryColor.withOpacity(0.2)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Kode Booking: ${pemesanan.kodeBooking}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                const SizedBox(height: 8),
                Text(pemesanan.tiket.nama, style: const TextStyle(fontSize: 12)),
                Text('Rute: ${pemesanan.tiket.asal} → ${pemesanan.tiket.tujuan}', style: const TextStyle(fontSize: 12)),
                Text('Tanggal: ${pemesanan.tanggal}', style: const TextStyle(fontSize: 12)),
                Text('Total: Rp ${pemesanan.totalHarga}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.green)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _copyStrukToClipboard(pemesanan),
                  icon: const Icon(Icons.copy, size: 18),
                  label: const Text('Salin Struk', style: TextStyle(fontSize: 12)),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _generateAndPrintPDF(pemesanan),
                  icon: const Icon(Icons.picture_as_pdf, size: 18),
                  label: const Text('PDF & Cetak', style: TextStyle(fontSize: 12)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const HomeScreen()),
            (route) => false,
          ),
          child: const Text('Beranda', style: TextStyle(fontSize: 12)),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const HistoryScreen()),
            (route) => false,
          ),
          style: ElevatedButton.styleFrom(backgroundColor: primaryColor),
          child: const Text('Riwayat', style: TextStyle(fontSize: 12)),
        ),
      ],
    );
  }
}