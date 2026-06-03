import 'package:flutter/material.dart';
import 'cart_model.dart';
import 'checkout_screen.dart';
import 'koin_manager.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  // ── PALET WARNA SAMA DENGAN HOME ─────────────────────
  final Color primaryGreen = const Color(0xFF1A4229);
  final Color ctaGreen = const Color(0xFF69A939);
  final Color bgCream = const Color(0xFFFFFFFF);
  final Color goldAccent = const Color(0xFFC9A84C); // Warna aksen ikon koin

  final KeranjangManager _keranjang = KeranjangManager(); // Singleton keranjang
  final KoinManager _koin = KoinManager(); // Singleton saldo koin pengguna

  bool _pakaiKoin = false; // Status toggle apakah koin sedang diaktifkan
  int _koinDipakai = 0; // Jumlah koin yang dipilih via slider

  // Hanya item yang dicentang (dipilih == true) yang masuk perhitungan
  List<ItemKeranjang> get _itemDipilih =>
      _keranjang.items.where((i) => i.dipilih).toList();

  // Total harga item yang dipilih sebelum potongan koin
  int get _subtotal => _keranjang.subtotal;

  // Nilai rupiah dari koin yang dipakai (konversi via KoinManager)
  int get _potonganKoin => _koin.koinKeRupiah(_koinDipakai);

  // Total akhir setelah dikurangi potongan koin; tidak bisa negatif (clamp ke 0)
  int get _totalAkhir => (_subtotal - _potonganKoin).clamp(0, _subtotal);

  // True jika keranjang tidak kosong dan semua item dalam keadaan dipilih
  bool get _semuaDipilih =>
      _keranjang.items.isNotEmpty && _keranjang.items.every((i) => i.dipilih);

  // Memformat angka rupiah dengan titik sebagai pemisah ribuan.
  // Contoh: 25000 → '25.000'
  String _fmt(int harga) => harga.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.');

  // Mengatur status dipilih semua item sekaligus berdasarkan nilai [val].
  // Dipanggil dari checkbox 'Semua' di bar bawah.
  void _toggleSemuaDipilih(bool val) {
    setState(() {
      for (var item in _keranjang.items) {
        item.dipilih = val;
      }
    });
  }

  // Navigasi ke CheckoutScreen hanya jika ada item yang dipilih.
  // Meneruskan item dipilih, total akhir, dan jumlah koin yang dipakai.
  // Koin hanya dikirim jika toggle _pakaiKoin aktif.
  void _keCheckout() {
    if (_itemDipilih.isEmpty) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CheckoutScreen(
          itemDipesan: _itemDipilih,
          totalHarga: _totalAkhir,
          koinDipakai: _pakaiKoin ? _koinDipakai : 0,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = _keranjang.items;

    return Scaffold(
      backgroundColor: bgCream,

      // ── APPBAR bergradient dengan sudut bawah melengkung ──
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(90),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                primaryGreen,
                const Color(0xFF2A5C3F),
                const Color(0xFF3A7A52),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: primaryGreen.withOpacity(0.35),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(24),
              bottomRight: Radius.circular(24),
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
              child: Row(
                children: [
                  // Judul halaman + subtitle jumlah item
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'Keranjang Belanja',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.3,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${items.length} item di keranjang',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.7),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Tombol hapus semua — hanya muncul jika keranjang tidak kosong
                  if (items.isNotEmpty)
                    GestureDetector(
                      onTap: () => showDialog(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          title: const Text('Kosongkan Keranjang'),
                          content: const Text(
                            'Apakah Anda yakin ingin menghapus semua item?',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx),
                              child: Text(
                                'Batal',
                                style: TextStyle(color: primaryGreen),
                              ),
                            ),
                            TextButton(
                              onPressed: () {
                                // Hapus semua item sekaligus dan tutup dialog
                                setState(() => _keranjang.items.clear());
                                Navigator.pop(ctx);
                              },
                              child: const Text(
                                'Hapus',
                                style: TextStyle(color: Colors.red),
                              ),
                            ),
                          ],
                        ),
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.15),
                          ),
                        ),
                        child: const Icon(
                          Icons.delete_outline,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),

      // Body: tampilkan empty state jika kosong, atau list + seksi koin + bar bawah
      body: items.isEmpty
          ? _tampilKosong()
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                    itemCount: items.length,
                    itemBuilder: (context, index) =>
                        _kartuItem(items[index], index),
                  ),
                ),
                // Seksi koin hanya ditampilkan jika pengguna punya saldo koin
                if (_koin.totalKoin > 0) _seksKoin(),
                _barBawah(),
              ],
            ),
    );
  }

  // ── KARTU ITEM ─────────────────────────────
  // Menampilkan satu item keranjang: checkbox, foto, nama, harga,
  // tombol hapus, dan counter jumlah (kurang/tambah).
  // Jika jumlah dikurangi hingga 0, item otomatis dihapus dari list.
  Widget _kartuItem(ItemKeranjang item, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.grey.shade200,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.10),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Checkbox untuk memilih/membatalkan item dari perhitungan total
          SizedBox(
            width: 24,
            height: 24,
            child: Checkbox(
              value: item.dipilih,
              activeColor: ctaGreen,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
              ),
              onChanged: (val) => setState(() => item.dipilih = val!),
            ),
          ),

          const SizedBox(width: 10),

          // Foto produk dari URL; tampilkan loading indicator saat dimuat,
          // fallback ke ikon eco jika URL kosong atau gagal dimuat.
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: item.fotoProduk != null && item.fotoProduk!.isNotEmpty
                ? Image.network(
                    item.fotoProduk!,
                    width: 78,
                    height: 78,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, progress) {
                      if (progress == null) return child;
                      // Tampilkan spinner selama gambar dimuat dari jaringan
                      return Container(
                        width: 78,
                        height: 78,
                        color: bgCream,
                        child: Center(
                          child: CircularProgressIndicator(
                            color: ctaGreen,
                            strokeWidth: 2,
                          ),
                        ),
                      );
                    },
                    errorBuilder: (_, __, ___) => Container(
                      width: 78,
                      height: 78,
                      color: bgCream,
                      child: Icon(
                        Icons.eco,
                        color: ctaGreen,
                        size: 34,
                      ),
                    ),
                  )
                : Container(
                    width: 78,
                    height: 78,
                    color: bgCream,
                    child: Icon(
                      Icons.eco,
                      color: ctaGreen,
                      size: 34,
                    ),
                  ),
          ),

          const SizedBox(width: 12),

          // Nama produk, harga, tombol hapus, dan counter jumlah
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.namaProduk,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: primaryGreen,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Text(
                  'Rp ${_fmt(item.hargaProduk)}',
                  style: TextStyle(
                    color: ctaGreen,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    // Tombol hapus langsung menghapus item dari list
                    GestureDetector(
                      onTap: () =>
                          setState(() => _keranjang.items.removeAt(index)),
                      child: const Icon(
                        Icons.delete_outline,
                        color: Colors.redAccent,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Counter kurang/tambah dalam border rounded
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: ctaGreen.withOpacity(0.25),
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          // Tombol kurang: hapus item jika jumlah sudah 1
                          _tombolCounter(
                            ikon: Icons.remove,
                            onTap: () => setState(() {
                              if (item.jumlah > 1) {
                                item.jumlah--;
                              } else {
                                _keranjang.items.removeAt(index);
                              }
                            }),
                          ),
                          // Label jumlah di tengah counter
                          Container(
                            constraints: const BoxConstraints(minWidth: 32),
                            alignment: Alignment.center,
                            child: Text(
                              '${item.jumlah}',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: primaryGreen,
                              ),
                            ),
                          ),
                          // Tombol tambah: increment jumlah tanpa batas atas
                          _tombolCounter(
                            ikon: Icons.add,
                            onTap: () => setState(() => item.jumlah++),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── TOMBOL COUNTER ─────────────────────────
  // Tombol bulat kecil untuk increment/decrement jumlah item.
  // [ikon] ikon yang ditampilkan, [onTap] aksi saat ditekan.
  Widget _tombolCounter({
    required IconData ikon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: ctaGreen.withOpacity(0.08),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Icon(
          ikon,
          size: 16,
          color: ctaGreen,
        ),
      ),
    );
  }

  // ── SEKSI KOIN ─────────────────────────────
  // Menampilkan toggle penggunaan koin dan slider jumlah koin yang ingin dipakai.
  // [batasKoin] adalah batas maksimal koin yang boleh dipakai:
  // tidak boleh melebihi saldo koin pengguna maupun 10% dari subtotal.
  // Slider hanya muncul jika toggle aktif dan batasKoin > 0.
  Widget _seksKoin() {
    final int koinTersedia = _koin.totalKoin;
    final int maxKoin = (_subtotal / 10).floor(); // Maksimal 10% dari subtotal
    final int batasKoin = koinTersedia > maxKoin ? maxKoin : koinTersedia;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                '🪙',
                style: TextStyle(
                  fontSize: 18,
                  color: goldAccent,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Gunakan Koin Saya',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: primaryGreen,
                      ),
                    ),
                    // Subtitle berubah: tampilkan penghematan jika koin aktif,
                    // atau tampilkan saldo tersedia jika toggle mati
                    Text(
                      _pakaiKoin && _koinDipakai > 0
                          ? 'Hemat Rp ${_fmt(_potonganKoin)}'
                          : '$koinTersedia koin tersedia',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              // Toggle dinonaktifkan jika tidak ada item yang dipilih
              Switch(
                value: _pakaiKoin,
                activeColor: ctaGreen,
                onChanged: _itemDipilih.isEmpty
                    ? null
                    : (val) {
                        setState(() {
                          _pakaiKoin = val;
                          // Reset koin ke batas maksimal saat diaktifkan, 0 saat dimatikan
                          _koinDipakai = val ? batasKoin : 0;
                        });
                      },
              ),
            ],
          ),
          // Slider hanya tampil saat toggle aktif dan ada koin yang bisa dipakai
          if (_pakaiKoin && batasKoin > 0) ...[
            Slider(
              value: _koinDipakai.toDouble(),
              min: 0,
              max: batasKoin.toDouble(),
              divisions:
                  batasKoin.clamp(1, 999), // Minimal 1 divisi agar slider valid
              activeColor: ctaGreen,
              inactiveColor: Colors.grey[300],
              onChanged: (val) {
                setState(() {
                  _koinDipakai = val.toInt();
                });
              },
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '$_koinDipakai koin digunakan',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey[600],
                  ),
                ),
                Text(
                  '- Rp ${_fmt(_potonganKoin)}',
                  style: TextStyle(
                    color: ctaGreen,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  // ── BAR BAWAH ──────────────────────────────
  // Panel sticky di bawah layar berisi:
  // checkbox pilih semua, total harga (dengan coretan jika ada potongan koin),
  // dan tombol checkout yang hanya aktif jika ada item dipilih.
  Widget _barBawah() {
    final bool adaDipilih = _itemDipilih.isNotEmpty;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(22),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Checkbox 'Semua' — centang/batal semua item sekaligus
          Row(
            children: [
              SizedBox(
                width: 22,
                height: 22,
                child: Checkbox(
                  value: _semuaDipilih,
                  activeColor: ctaGreen,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                  onChanged: (val) => _toggleSemuaDipilih(val ?? false),
                ),
              ),
              const SizedBox(width: 4),
              Text(
                'Semua',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[700],
                ),
              ),
            ],
          ),
          const SizedBox(width: 12),
          // Kolom total: tampilkan harga asli dicoret jika koin aktif,
          // lalu total akhir setelah potongan
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Total',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 11,
                  ),
                ),
                // Harga asli dicoret hanya jika koin dipakai dan ada item dipilih
                if (_pakaiKoin && _koinDipakai > 0 && adaDipilih)
                  Text(
                    'Rp ${_fmt(_subtotal)}',
                    style: const TextStyle(
                      decoration: TextDecoration.lineThrough,
                      color: Colors.grey,
                      fontSize: 11,
                    ),
                  ),
                Text(
                  adaDipilih ? 'Rp ${_fmt(_totalAkhir)}' : 'Rp 0',
                  style: TextStyle(
                    color: primaryGreen,
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                  ),
                ),
              ],
            ),
          ),
          // Tombol checkout: abu-abu dan disabled jika tidak ada item dipilih
          SizedBox(
            height: 48,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: adaDipilih ? ctaGreen : Colors.grey[400],
                elevation: adaDipilih ? 2 : 0,
                padding: const EdgeInsets.symmetric(horizontal: 22),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: adaDipilih ? _keCheckout : null,
              child: Text(
                'Checkout (${_itemDipilih.length})',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── EMPTY STATE ────────────────────────────
  // Tampilan tengah layar saat keranjang kosong.
  // Menampilkan ikon, judul, dan teks ajakan untuk menambah produk.
  Widget _tampilKosong() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.shopping_cart_outlined,
            size: 80,
            color: ctaGreen.withOpacity(0.25),
          ),
          const SizedBox(height: 16),
          Text(
            'Keranjang masih kosong',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: primaryGreen.withOpacity(0.7),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Yuk tambahkan produk ke keranjang!',
            style: TextStyle(
              color: Colors.grey[500],
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
