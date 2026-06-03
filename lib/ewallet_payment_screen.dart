import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

// Halaman pembayaran via e-wallet (saat ini dikonfigurasi untuk ShopeePay).
// Menerima deeplink untuk membuka aplikasi e-wallet secara langsung,
// lalu memanggil [onSelesai] setelah pengguna mengonfirmasi pembayaran.
class EwalletPaymentScreen extends StatelessWidget {
  final String
      ewallet; // Nama e-wallet yang ditampilkan di UI (mis. 'ShopeePay')
  final String deeplink; // URL deeplink untuk membuka aplikasi e-wallet
  final int amount; // Nominal pembayaran dalam rupiah
  final String orderId; // ID pesanan yang ditampilkan sebagai referensi
  final VoidCallback
      onSelesai; // Callback dipanggil setelah pengguna menekan 'Saya Sudah Bayar'

  const EwalletPaymentScreen({
    super.key,
    required this.ewallet,
    required this.deeplink,
    required this.amount,
    required this.orderId,
    required this.onSelesai,
  });

  static const Color primaryGreen = Color(0xFF1A4229);
  static const Color ctaGreen = Color(0xFF69A939);

  // Warna brand e-wallet — saat ini hardcoded oranye ShopeePay
  Color get _warnaEwallet => const Color(0xFFEE4D2D);

  // Ikon representasi e-wallet — saat ini menggunakan shopping_bag untuk ShopeePay
  IconData get _ikonEwallet => Icons.shopping_bag;

  // Instruksi langkah pertama yang spesifik per e-wallet
  String get _instruksi1 => 'Buka aplikasi Shopee di ponsel Anda';

  // Memformat angka rupiah dengan titik sebagai pemisah ribuan.
  // Contoh: 75000 → '75.000'
  String _fmt(int h) => h.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: Text('Pembayaran $ewallet',
            style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold)),
        backgroundColor: primaryGreen,
        elevation: 0,
        // Ikon close menggantikan back arrow — menandakan alur yang bisa dibatalkan
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          // ── Header: ikon e-wallet + nama + ID pesanan di atas gradien brand ──
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [_warnaEwallet, _warnaEwallet.withOpacity(0.7)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle),
                child: Icon(_ikonEwallet, color: Colors.white, size: 36),
              ),
              const SizedBox(height: 8),
              Text(ewallet,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              // ID pesanan sebagai referensi pembayaran
              Text('Order: $orderId',
                  style: const TextStyle(color: Colors.white70, fontSize: 11)),
            ]),
          ),

          const SizedBox(height: 16),

          // ── Kartu total pembayaran + badge batas waktu 15 menit ──
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 8)
              ],
            ),
            child: Column(children: [
              Text('Total Pembayaran',
                  style: TextStyle(color: Colors.grey[600], fontSize: 13)),
              const SizedBox(height: 4),
              Text('Rp ${_fmt(amount)}',
                  style: const TextStyle(
                      color: primaryGreen,
                      fontSize: 28,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              // Badge peringatan batas waktu pembayaran
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20)),
                child: const Text('Bayar dalam 15 menit',
                    style: TextStyle(
                        color: Colors.orange,
                        fontSize: 11,
                        fontWeight: FontWeight.w600)),
              ),
            ]),
          ),

          const SizedBox(height: 16),

          // ── Tombol buka e-wallet via deeplink ──
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 8)
              ],
            ),
            child: Column(children: [
              Text('Klik tombol di bawah untuk membuka $ewallet',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: primaryGreen),
                  textAlign: TextAlign.center),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _warnaEwallet,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: () async {
                    if (deeplink.isNotEmpty) {
                      final uri = Uri.parse(deeplink);
                      if (await canLaunchUrl(uri)) {
                        // Buka e-wallet di aplikasi eksternal (bukan WebView)
                        await launchUrl(uri,
                            mode: LaunchMode.externalApplication);
                      } else {
                        // Gagal membuka — kemungkinan aplikasi tidak terinstall
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                  'Tidak bisa membuka $ewallet. Pastikan app terinstall.'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      }
                    }
                  },
                  icon: const Icon(Icons.open_in_new,
                      color: Colors.white, size: 18),
                  label: Text('Buka $ewallet',
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
            ]),
          ),

          const SizedBox(height: 16),

          // ── Cara pembayaran: 4 langkah berurutan ──
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 8)
              ],
            ),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Cara Pembayaran',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: primaryGreen)),
              const SizedBox(height: 12),
              _langkah('1', _instruksi1), // Langkah 1: spesifik per e-wallet
              _langkah('2',
                  'Klik tombol "Buka $ewallet" di atas'), // Langkah 2: buka via deeplink
              _langkah('3',
                  'Selesaikan pembayaran Rp ${_fmt(amount)}'), // Langkah 3: bayar di aplikasi
              _langkah('4',
                  'Kembali ke app dan klik "Saya Sudah Bayar"'), // Langkah 4: konfirmasi di sini
            ]),
          ),

          const SizedBox(height: 24),

          // Tombol konfirmasi: menutup halaman dan memanggil callback [onSelesai]
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: ctaGreen,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () {
                Navigator.pop(context);
                onSelesai(); // Beritahu parent bahwa pembayaran selesai dikonfirmasi
              },
              child: const Text('Saya Sudah Bayar',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.bold)),
            ),
          ),

          const SizedBox(height: 12),

          // Tombol batalkan: kembali tanpa memanggil onSelesai
          SizedBox(
            width: double.infinity,
            height: 50,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: primaryGreen),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () => Navigator.pop(context),
              child: const Text('Bayar Nanti',
                  style: TextStyle(color: primaryGreen, fontSize: 15)),
            ),
          ),

          const SizedBox(height: 20),
        ]),
      ),
    );
  }

  // Widget satu baris langkah instruksi dengan nomor bulat berwarna brand e-wallet.
  // [nomor] label urutan, [teks] instruksi yang ditampilkan di sebelah kanan nomor.
  Widget _langkah(String nomor, String teks) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Badge nomor bulat dengan warna brand e-wallet
        Container(
          width: 22,
          height: 22,
          decoration:
              BoxDecoration(color: _warnaEwallet, shape: BoxShape.circle),
          child: Center(
              child: Text(nomor,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold))),
        ),
        const SizedBox(width: 10),
        Expanded(
            child: Text(teks,
                style: const TextStyle(fontSize: 13, color: Colors.black87))),
      ]),
    );
  }
}
