import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'cart_model.dart';
import 'user_session.dart';
import 'address_screen.dart';
import 'order_model.dart';
import 'order_service.dart';
import 'order_history_screen.dart';
import 'main_navigation.dart';
import 'koin_manager.dart';
import 'midtrans_service.dart';
import 'va_payment_screen.dart'; // Dipakai untuk Transfer Bank (Virtual Account)
import 'gopay_payment_screen.dart'; // Dipakai untuk GoPay (QR Code)
import 'ewallet_payment_screen.dart'; // Dipakai untuk ShopeePay (Deeplink)

class CheckoutScreen extends StatefulWidget {
  final List<ItemKeranjang> itemDipesan;
  final int totalHarga;
  final int koinDipakai;

  const CheckoutScreen({
    super.key,
    required this.itemDipesan,
    required this.totalHarga,
    this.koinDipakai = 0,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  // Pilihan pengiriman: true = antar ke rumah, false = ambil di toko
  bool _antarKeRumah = true;

  // Warna tema aplikasi
  final Color primaryGreen = const Color(0xFF1A4229);
  final Color ctaGreen = const Color(0xFF69A939);
  final Color bgCream = const Color(0xFFFFFFFF);
  final Color goldAccent = const Color(0xFFC9A84C);

  // Instance untuk akses data user, koin, dan order
  final SesiPengguna _sesi = SesiPengguna();
  final KoinManager _koin = KoinManager();
  final OrderService _orderService = OrderService();

  // State untuk metode pembayaran yang dipilih
  String _kategoriPembayaran = ''; // 'cod', 'ewallet', atau 'bank'
  String _subPilihan = ''; // Sub pilihan: 'GoPay', 'BCA', dll
  late bool _pakaiKoin;
  late int _koinDipakai;
  bool _isProses = false; // Loading state saat proses pembayaran

  // Ongkos kirim tetap Rp 3.000
  static const int ongkir = 3000;

  // Daftar e-wallet yang tersedia
  // GoPay: pakai Core API (QR Code)
  // Dana: pakai Snap filter (WebView Midtrans)
  // ShopeePay: pakai Core API (Deeplink)
  static const List<String> _daftarEwallet = ['GoPay', 'ShopeePay'];

  // Daftar bank untuk Virtual Account
  static const List<String> _daftarBank = [
    'BCA',
    'BRI',
    'BNI',
    'Mandiri',
    'BSI'
  ];

  @override
  void initState() {
    super.initState();
    // Ambil nilai koin dari widget parent
    _koinDipakai = widget.koinDipakai;
    _pakaiKoin = _koinDipakai > 0;
  }

  // Format angka jadi format rupiah: 10000 → 10.000
  String _fmt(int h) => h.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.');

  // Hitung potongan harga dari koin
  int get _potonganKoin => _koin.koinKeRupiah(_koinDipakai);

  // Hitung total akhir: harga produk + ongkir - potongan koin
  int get _totalAkhir {
    final biayaOngkir = _antarKeRumah ? ongkir : 0;
    return (widget.totalHarga + biayaOngkir - _potonganKoin)
        .clamp(0, widget.totalHarga + biayaOngkir);
  }

  // Label metode pembayaran untuk disimpan ke Firestore
  String get _labelMetode {
    if (_kategoriPembayaran == 'cod') return 'COD (Bayar di Tempat)';
    if (_kategoriPembayaran == 'ewallet' && _subPilihan.isNotEmpty)
      return 'E-Wallet: $_subPilihan';
    if (_kategoriPembayaran == 'bank' && _subPilihan.isNotEmpty)
      return 'Transfer Bank: $_subPilihan';
    return '';
  }

  // Cek apakah metode pembayaran sudah dipilih lengkap
  bool get _metodeLengkap {
    if (_kategoriPembayaran == 'cod') return true;
    if ((_kategoriPembayaran == 'ewallet' || _kategoriPembayaran == 'bank') &&
        _subPilihan.isNotEmpty) return true;
    return false;
  }

  // Cek apakah tombol beli bisa ditekan
  // Syarat: metode lengkap DAN (ambil di toko ATAU sudah ada alamat)
  bool get _bisaPesan =>
      _metodeLengkap && (!_antarKeRumah || _sesi.alamatUtama != null);

  // =============================================
  // HANDLER TOMBOL BELI SEKARANG
  // =============================================
  Future<void> _tekanBeli() async {
    // ── TRANSFER BANK (Virtual Account) ──
    // Panggil backend Railway untuk generate nomor VA unik
    // Tampilkan nomor VA di halaman VaPaymentScreen
    if (_kategoriPembayaran == 'bank') {
      setState(() => _isProses = true);
      final user = FirebaseAuth.instance.currentUser;
      final orderId = 'INV/${DateTime.now().millisecondsSinceEpoch}';
      final hasil = await MidtransService.buatVA(
        orderId: orderId,
        amount: _totalAkhir,
        bank: _subPilihan.toLowerCase(),
        name: _sesi.username.isNotEmpty ? _sesi.username : 'Pelanggan',
        email: user?.email ?? 'pelanggan@racik.in',
      );
      setState(() => _isProses = false);

      if (hasil['sukses'] == true && mounted) {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => VaPaymentScreen(
              vaNumber: hasil['vaNumber'], // Nomor VA dari Midtrans
              bank: _subPilihan,
              amount: _totalAkhir,
              orderId: orderId,
              onSelesai: () =>
                  _prosesCheckout(), // Simpan pesanan setelah user konfirmasi bayar
            ),
          ),
        );
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Gagal membuat VA: ${hasil['error']}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } else if (_kategoriPembayaran == 'ewallet') {
      setState(() => _isProses = true);
      final user = FirebaseAuth.instance.currentUser;
      final orderId = 'INV/${DateTime.now().millisecondsSinceEpoch}';

      // ── GOPAY ──
      // Panggil backend untuk generate QR Code dan deeplink GoPay
      // Tampilkan QR Code di halaman GopayPaymentScreen
      if (_subPilihan == 'GoPay') {
        final hasil = await MidtransService.buatGoPay(
          orderId: orderId,
          amount: _totalAkhir,
          name: _sesi.username.isNotEmpty ? _sesi.username : 'Pelanggan',
          email: user?.email ?? 'pelanggan@racik.in',
        );
        setState(() => _isProses = false);

        if (hasil['sukses'] == true && mounted) {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => GopayPaymentScreen(
                qrUrl: hasil['qrUrl'], // URL gambar QR Code
                deeplink: hasil['deeplink'], // Link untuk buka app Gojek
                amount: _totalAkhir,
                orderId: orderId,
                onSelesai: () => _prosesCheckout(),
              ),
            ),
          );
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Gagal: ${hasil['error']}'),
                backgroundColor: Colors.red,
              ),
            );
          }
        }

        // ── SHOPEEPAY ──
        // Panggil backend untuk generate deeplink ShopeePay
        // Tampilkan tombol "Buka ShopeePay" di halaman EwalletPaymentScreen
      } else if (_subPilihan == 'ShopeePay') {
        final hasil = await MidtransService.buatShopeePay(
          orderId: orderId,
          amount: _totalAkhir,
          name: _sesi.username.isNotEmpty ? _sesi.username : 'Pelanggan',
          email: user?.email ?? 'pelanggan@racik.in',
        );
        setState(() => _isProses = false);

        if (hasil['sukses'] == true && mounted) {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => EwalletPaymentScreen(
                ewallet: 'ShopeePay',
                deeplink: hasil['deeplink'] ?? '', // Link untuk buka app Shopee
                amount: _totalAkhir,
                orderId: orderId,
                onSelesai: () => _prosesCheckout(),
              ),
            ),
          );
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Gagal: ${hasil['error']}'),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      }
    } else {
      // ── COD ──
      // Langsung proses checkout tanpa pembayaran online
      _prosesCheckout();
    }
  }

  // =============================================
  // PROSES SIMPAN PESANAN KE FIRESTORE
  // =============================================
  // Dipanggil setelah user konfirmasi bayar di halaman pembayaran
  // Menyimpan data pesanan ke Firestore dan mengurangi koin jika dipakai
  Future<void> _prosesCheckout() async {
    if (_isProses) return;
    setState(() => _isProses = true);

    try {
      // Kurangi koin user jika dipakai untuk potongan harga
      if (_pakaiKoin && _koinDipakai > 0) {
        _koin.gunakanKoin(_koinDipakai, 'Potongan harga checkout');
      }

      // Generate kode pesanan unik berdasarkan timestamp
      final kode = 'INV/${DateTime.now().millisecondsSinceEpoch}';

      // Konversi item keranjang ke item pesanan
      final items = widget.itemDipesan
          .map((i) => ItemPesanan(
                namaProduk: i.namaProduk,
                hargaProduk: i.hargaProduk,
                jumlah: i.jumlah,
                fotoProduk: i.fotoProduk,
              ))
          .toList();

      // Buat objek pesanan baru
      final pesananBaru = RiwayatPesanan(
        kodePesanan: kode,
        userId: FirebaseAuth.instance.currentUser!.uid,
        waktuPesan: DateTime.now(),
        items: items,
        totalHarga: _totalAkhir,
        metodePembayaran: _labelMetode,
        alamatPengiriman: _antarKeRumah && _sesi.alamatUtama != null
            ? '${_sesi.alamatUtama!.alamatLengkap}, ${_sesi.alamatUtama!.kota}'
            : 'Ambil di Toko',
        isAntarKeRumah: _antarKeRumah,
        statusSaatIni: StatusPesanan.menungguKonfirmasi,
      );

      // Simpan pesanan ke Firestore
      await _orderService.simpanPesanan(pesananBaru);

      // Hapus item yang sudah dibeli dari keranjang
      final keranjang = KeranjangManager();
      final idDibeli = widget.itemDipesan.map((i) => i.idProduk).toSet();
      keranjang.items.removeWhere((i) => idDibeli.contains(i.idProduk));

      // Tambah koin reward untuk pembelian ini
      final koinDidapat = _koin.tambahKoinPembelian(pesananBaru.kodePesanan);

      // Tampilkan dialog sukses
      if (mounted) _tampilBerhasil(pesananBaru, koinDidapat);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal membuat pesanan: $e'),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isProses = false);
    }
  }

  // =============================================
  // DIALOG SUKSES SETELAH PESANAN BERHASIL
  // =============================================
  void _tampilBerhasil(RiwayatPesanan pesanan, int koinDidapat) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            // Ikon centang hijau
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                  shape: BoxShape.circle, color: ctaGreen.withOpacity(0.1)),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration:
                    BoxDecoration(shape: BoxShape.circle, color: ctaGreen),
                child: const Icon(Icons.check, color: Colors.white, size: 40),
              ),
            ),
            const SizedBox(height: 20),
            const Text('Pesanan Berhasil!',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text('Kode: ${pesanan.kodePesanan}',
                style: TextStyle(
                    color: ctaGreen,
                    fontWeight: FontWeight.w600,
                    fontSize: 13)),
            const SizedBox(height: 12),
            // Banner koin yang didapat
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                    colors: [goldAccent, Colors.orange.shade400]),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(children: [
                const Text('🪙', style: TextStyle(fontSize: 28)),
                const SizedBox(width: 12),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text('Selamat! Kamu mendapat $koinDidapat Koin',
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14)),
                      Text(
                          'Total: ${_koin.totalKoin} koin = Rp ${_fmt(_koin.nilaiRupiah)}',
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 12)),
                    ])),
              ]),
            ),
            const SizedBox(height: 8),
            const Text(
                'Koin dapat digunakan untuk potongan harga pada pembelian berikutnya.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey, fontSize: 12)),
            const SizedBox(height: 20),
            // Tombol lihat pesanan → ke halaman riwayat pesanan
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                    backgroundColor: ctaGreen,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12))),
                onPressed: () {
                  Navigator.pop(ctx);
                  Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                          builder: (_) => MainNavigation(key: mainNavKey)),
                      (route) => false);
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const OrderHistoryScreen()));
                  });
                },
                icon: const Icon(Icons.receipt_long, color: Colors.white),
                label: const Text('Lihat Pesanan',
                    style: TextStyle(color: Colors.white)),
              ),
            ),
            const SizedBox(height: 10),
            // Tombol kembali ke beranda
            SizedBox(
              width: double.infinity,
              height: 46,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                    side: BorderSide(color: primaryGreen),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12))),
                onPressed: () {
                  Navigator.pop(ctx);
                  Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (_) => const MainNavigation()),
                      (route) => false);
                },
                icon: Icon(Icons.home_outlined, color: primaryGreen),
                label: Text('Kembali ke Beranda',
                    style: TextStyle(color: primaryGreen)),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  // =============================================
  // BUILD UI HALAMAN CHECKOUT
  // =============================================
  @override
  Widget build(BuildContext context) {
    final alamatUtama = _sesi.alamatUtama;
    return Scaffold(
      backgroundColor: bgCream,
      appBar: AppBar(
        title: const Text('Checkout',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: primaryGreen,
        elevation: 0,
        leading: IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back, color: Colors.white)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Toggle antar ke rumah / ambil di toko
          Container(
            decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200)),
            child: Row(children: [
              Expanded(child: _tombolToggle('Antar ke Rumah', true)),
              Expanded(child: _tombolToggle('Ambil di Toko', false)),
            ]),
          ),
          const SizedBox(height: 16),
          // Tampilkan form alamat jika pilih antar ke rumah
          if (_antarKeRumah) _seksAlamat(alamatUtama),
          _judulSeksi('Pesanan Anda'),
          // Daftar item yang dipesan
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 8,
                    offset: const Offset(0, 2))
              ],
            ),
            child: Column(
                children: widget.itemDipesan.map((item) {
              return ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: item.fotoProduk != null && item.fotoProduk!.isNotEmpty
                      ? Image.network(item.fotoProduk!,
                          width: 46,
                          height: 46,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => _ikonPlaceholder())
                      : _ikonPlaceholder(),
                ),
                title: Text(item.namaProduk,
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w500),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis),
                subtitle: Text('${item.jumlah}x',
                    style: TextStyle(color: Colors.grey[600])),
                trailing: Text('Rp ${_fmt(item.hargaProduk * item.jumlah)}',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 13)),
              );
            }).toList()),
          ),
          const SizedBox(height: 16),
          // Tampilkan opsi pengiriman jika pilih antar ke rumah
          if (_antarKeRumah) ...[
            _judulSeksi('Opsi Pengiriman'),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 8,
                      offset: const Offset(0, 2))
                ],
              ),
              child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Reguler (1-2 Jam)'),
                    Text('Rp ${_fmt(ongkir)}',
                        style: TextStyle(
                            color: ctaGreen, fontWeight: FontWeight.bold)),
                  ]),
            ),
            const SizedBox(height: 16),
          ],
          _judulSeksi('Metode Pembayaran'),
          _seksPembayaran(),
          const SizedBox(height: 16),
          _ringkasanHarga(),
          const SizedBox(height: 16),
        ]),
      ),
      bottomNavigationBar: _tombolBeli(),
    );
  }

  // Placeholder foto produk jika gambar tidak ada
  Widget _ikonPlaceholder() => Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
          color: Colors.grey[100], borderRadius: BorderRadius.circular(8)),
      child: Icon(Icons.eco, color: ctaGreen, size: 24));

  // Tombol toggle antar ke rumah / ambil di toko
  Widget _tombolToggle(String judul, bool nilai) {
    final dipilih = _antarKeRumah == nilai;
    return InkWell(
      onTap: () => setState(() => _antarKeRumah = nilai),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
            color: dipilih ? primaryGreen : Colors.transparent,
            borderRadius: BorderRadius.circular(12)),
        child: Center(
            child: Text(judul,
                style: TextStyle(
                    color: dipilih ? Colors.white : Colors.grey,
                    fontWeight: FontWeight.bold))),
      ),
    );
  }

  // Seksi alamat pengiriman
  Widget _seksAlamat(AlamatModel? alamat) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 8,
              offset: const Offset(0, 2))
        ],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('Alamat Pengiriman',
              style:
                  TextStyle(fontWeight: FontWeight.bold, color: primaryGreen)),
          TextButton(
            onPressed: () async {
              await Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const AddressScreen()));
              setState(() {});
            },
            child: Text(alamat == null ? 'Tambah' : 'Ubah',
                style: TextStyle(color: ctaGreen)),
          ),
        ]),
        alamat == null
            ? Row(children: [
                Icon(Icons.info_outline, color: Colors.orange[700], size: 16),
                const SizedBox(width: 6),
                Text('Belum ada alamat. Silakan tambah alamat.',
                    style: TextStyle(color: Colors.orange[700], fontSize: 13)),
              ])
            : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${alamat.namaPenerima} • ${alamat.noTelp}',
                    style: const TextStyle(fontWeight: FontWeight.w500)),
                const SizedBox(height: 4),
                Text(
                    '${alamat.alamatLengkap}, ${alamat.kota} ${alamat.kodePos}',
                    style: const TextStyle(color: Colors.grey, fontSize: 13)),
              ]),
      ]),
    );
  }

  // Judul seksi dengan garis hijau di kiri
  Widget _judulSeksi(String judul) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(children: [
        Container(
            width: 4,
            height: 16,
            decoration: BoxDecoration(
                color: ctaGreen, borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 8),
        Text(judul,
            style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: primaryGreen)),
      ]));

  // Seksi metode pembayaran: COD, E-Wallet, Transfer Bank
  Widget _seksPembayaran() {
    return Column(children: [
      // COD: tidak ada sub pilihan
      _kartuPembayaran(
          kategori: 'cod',
          ikon: Icons.payments_outlined,
          judul: 'COD (Bayar di Tempat)',
          warna: Colors.orange),
      const SizedBox(height: 10),
      // E-Wallet: ada sub pilihan GoPay, Dana, ShopeePay
      _kartuPembayaranDenganSub(
        kategori: 'ewallet',
        ikon: Icons.account_balance_wallet_outlined,
        judul: 'E-Wallet',
        warna: Colors.purple,
        daftarSub: _daftarEwallet,
        infoTambahan:
            'Halaman pembayaran akan muncul setelah klik "Beli Sekarang".',
      ),
      const SizedBox(height: 10),
      // Transfer Bank: ada sub pilihan BCA, BRI, BNI, Mandiri, BSI
      _kartuPembayaranDenganSub(
        kategori: 'bank',
        ikon: Icons.account_balance_outlined,
        judul: 'Transfer Bank',
        warna: Colors.blue,
        daftarSub: _daftarBank,
        infoTambahan:
            'Nomor Virtual Account akan muncul setelah klik "Beli Sekarang".',
      ),
    ]);
  }

  // Kartu metode pembayaran tanpa sub pilihan (COD)
  Widget _kartuPembayaran({
    required String kategori,
    required IconData ikon,
    required String judul,
    required Color warna,
  }) {
    final dipilih = _kategoriPembayaran == kategori;
    return GestureDetector(
      onTap: () => setState(() {
        _kategoriPembayaran = kategori;
        _subPilihan = '';
      }),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              color: dipilih ? ctaGreen : Colors.grey.shade200,
              width: dipilih ? 1.5 : 1),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 8,
                offset: const Offset(0, 2))
          ],
        ),
        child: Row(children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
                color: warna.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8)),
            child: Icon(ikon, color: warna, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
              child: Text(judul,
                  style: const TextStyle(fontWeight: FontWeight.w600))),
          Radio<String>(
            value: kategori,
            groupValue: _kategoriPembayaran,
            activeColor: ctaGreen,
            onChanged: (val) => setState(() {
              _kategoriPembayaran = val!;
              _subPilihan = '';
            }),
          ),
        ]),
      ),
    );
  }

  // Kartu metode pembayaran dengan sub pilihan (E-Wallet & Transfer Bank)
  Widget _kartuPembayaranDenganSub({
    required String kategori,
    required IconData ikon,
    required String judul,
    required Color warna,
    required List<String> daftarSub,
    required String infoTambahan,
  }) {
    final dipilih = _kategoriPembayaran == kategori;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
            color: dipilih ? ctaGreen : Colors.grey.shade200,
            width: dipilih ? 1.5 : 1),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 8,
              offset: const Offset(0, 2))
        ],
      ),
      child: Column(children: [
        GestureDetector(
          onTap: () => setState(() {
            _kategoriPembayaran = kategori;
            _subPilihan = '';
          }),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                    color: warna.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8)),
                child: Icon(ikon, color: warna, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                  child: Text(judul,
                      style: const TextStyle(fontWeight: FontWeight.w600))),
              Radio<String>(
                value: kategori,
                groupValue: _kategoriPembayaran,
                activeColor: ctaGreen,
                onChanged: (val) => setState(() {
                  _kategoriPembayaran = val!;
                  _subPilihan = '';
                }),
              ),
            ]),
          ),
        ),
        // Sub pilihan muncul jika kategori ini dipilih
        if (dipilih) ...[
          Divider(height: 1, color: Colors.grey.shade200),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Pilih ${kategori == "ewallet" ? "E-Wallet" : "Bank"}:',
                  style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500)),
              const SizedBox(height: 10),
              // Chip pilihan e-wallet atau bank
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: daftarSub.map((sub) {
                  final terpilih = _subPilihan == sub;
                  return GestureDetector(
                    onTap: () => setState(() => _subPilihan = sub),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: terpilih ? ctaGreen : Colors.grey[100],
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: terpilih ? ctaGreen : Colors.grey.shade300),
                      ),
                      child: Text(sub,
                          style: TextStyle(
                            color: terpilih ? Colors.white : Colors.black87,
                            fontWeight:
                                terpilih ? FontWeight.bold : FontWeight.normal,
                            fontSize: 13,
                          )),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 10),
              // Info tambahan di bawah chip
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                    color: ctaGreen.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: ctaGreen.withOpacity(0.2))),
                child: Row(children: [
                  Icon(Icons.info_outline, color: ctaGreen, size: 14),
                  const SizedBox(width: 6),
                  Expanded(
                      child: Text(infoTambahan,
                          style: TextStyle(color: ctaGreen, fontSize: 11))),
                ]),
              ),
            ]),
          ),
        ],
      ]),
    );
  }

  // Ringkasan harga: daftar item, ongkir, dan total
  Widget _ringkasanHarga() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 8,
              offset: const Offset(0, 2))
        ],
      ),
      child: Column(children: [
        // Daftar item dengan harga
        ...widget.itemDipesan.map((item) => _baris(
            '${item.jumlah}x ${item.namaProduk}',
            'Rp ${_fmt(item.hargaProduk * item.jumlah)}')),
        if (_antarKeRumah) ...[
          const SizedBox(height: 4),
          _baris('Ongkos Kirim', 'Rp ${_fmt(ongkir)}'),
        ],
        const Divider(height: 20),
        // Total akhir dengan bold
        _baris('Total Pembayaran', 'Rp ${_fmt(_totalAkhir)}', isBold: true),
      ]),
    );
  }

  // Baris label dan nilai untuk ringkasan harga
  Widget _baris(String label, String nilai, {bool isBold = false}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Expanded(
            child: Text(label,
                style: TextStyle(
                    fontSize: isBold ? 15 : 13,
                    fontWeight: isBold ? FontWeight.bold : FontWeight.normal),
                overflow: TextOverflow.ellipsis)),
        Text(nilai,
            style: TextStyle(
                fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
                fontSize: isBold ? 16 : 13,
                color: isBold ? ctaGreen : Colors.black87)),
      ]));

  // Bottom bar: total harga dan tombol beli sekarang
  Widget _tombolBeli() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 8,
              offset: const Offset(0, -2))
        ],
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        // Pesan error jika metode belum lengkap
        if (!_bisaPesan)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              !_metodeLengkap
                  ? (_kategoriPembayaran == 'ewallet' ||
                              _kategoriPembayaran == 'bank') &&
                          _subPilihan.isEmpty
                      ? 'Pilih ${_kategoriPembayaran == "ewallet" ? "e-wallet" : "bank"} terlebih dahulu'
                      : 'Lengkapi metode pembayaran terlebih dahulu'
                  : 'Tambah alamat pengiriman terlebih dahulu',
              style: TextStyle(color: Colors.orange[700], fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ),
        Row(children: [
          // Tampilan total harga
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                const Text('Total',
                    style: TextStyle(color: Colors.grey, fontSize: 12)),
                Text('Rp ${_fmt(_totalAkhir)}',
                    style: TextStyle(
                        color: ctaGreen,
                        fontSize: 18,
                        fontWeight: FontWeight.bold)),
              ])),
          const SizedBox(width: 12),
          // Tombol beli sekarang — disabled jika belum lengkap
          SizedBox(
            height: 50,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    (_bisaPesan && !_isProses) ? ctaGreen : Colors.grey,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(horizontal: 24),
              ),
              onPressed: (_bisaPesan && !_isProses) ? _tekanBeli : null,
              child: _isProses
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : const Text('Beli Sekarang',
                      style: TextStyle(color: Colors.white, fontSize: 15)),
            ),
          ),
        ]),
      ]),
    );
  }
}
