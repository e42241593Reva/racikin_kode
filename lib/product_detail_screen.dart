import 'package:flutter/material.dart';
import 'menu_service.dart';

class ProductDetailScreen extends StatefulWidget {
  final Produk produk;
  final Function(Produk) onTambahKeranjang;

  const ProductDetailScreen({
    super.key,
    required this.produk,
    required this.onTambahKeranjang,
  });

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int jumlah = 1;

  static const Color primaryGreen = Color(0xFF1A4229);
  static const Color ctaGreen = Color(0xFF69A939);
  static const Color bgWhite = Color(0xFFFFFFFF);

  void _tambahKeKeranjang() {
    for (int i = 0; i < jumlah; i++) {
      widget.onTambahKeranjang(widget.produk);
    }
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(
        content:
            Text('$jumlah x ${widget.produk.nama} ditambahkan ke keranjang'),
        backgroundColor: ctaGreen,
        duration: const Duration(seconds: 2),
      ));
  }

  @override
  Widget build(BuildContext context) {
    final produk = widget.produk;

    return Scaffold(
      backgroundColor: bgWhite,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              // ── HERO FOTO + APPBAR ──
              SliverAppBar(
                expandedHeight: 280,
                pinned: true,
                backgroundColor: primaryGreen,
                leading: GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    margin: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.9),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.arrow_back, color: primaryGreen),
                  ),
                ),
                title: const Text('Racik.In',
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18)),
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      // Foto produk
                      produk.fotoProduk != null && produk.fotoProduk!.isNotEmpty
                          ? Image.network(
                              produk.fotoProduk!,
                              fit: BoxFit.cover,
                              loadingBuilder: (context, child, progress) {
                                if (progress == null) return child;
                                return Container(
                                  color: Colors.grey[100],
                                  child: Center(
                                      child: CircularProgressIndicator(
                                          color: ctaGreen, strokeWidth: 2)),
                                );
                              },
                              errorBuilder: (_, __, ___) => _fotoPlaceholder(),
                            )
                          : _fotoPlaceholder(),
                      // Gradient bawah agar teks appbar terbaca
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: Container(
                          height: 80,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.bottomCenter,
                              end: Alignment.topCenter,
                              colors: [
                                primaryGreen.withOpacity(0.6),
                                Colors.transparent
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ── KONTEN ──
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── INFO UTAMA ──
                    Container(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Nama & Harga
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(produk.nama,
                                    style: const TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold,
                                        color: primaryGreen,
                                        height: 1.2)),
                              ),
                              const SizedBox(width: 12),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: ctaGreen,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text('Rp ${_fmt(produk.harga)}',
                                    style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // Porsi badge
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: primaryGreen.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                  color: primaryGreen.withOpacity(0.2)),
                            ),
                            child:
                                Row(mainAxisSize: MainAxisSize.min, children: [
                              Icon(Icons.people_outline,
                                  size: 16, color: primaryGreen),
                              const SizedBox(width: 6),
                              Text(produk.porsi,
                                  style: TextStyle(
                                      color: primaryGreen,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500)),
                            ]),
                          ),

                          // Deskripsi
                          if (produk.deskripsi.isNotEmpty) ...[
                            const SizedBox(height: 14),
                            Text(
                              produk.deskripsi
                                  .replaceAll('**', ''), // ✅ PERBAIKAN
                              style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 14,
                                  height: 1.5),
                            ),
                          ],
                        ],
                      ),
                    ),

                    const _Divider(),

                    // ── INFORMASI GIZI ──
                    _judulSeksi('Informasi Gizi', Icons.monitor_heart_outlined,
                        ctaGreen),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      child: _gridNilaiGizi(),
                    ),

                    const _Divider(),

                    // ── BAHAN & BUMBU ──
                    if (produk.bahan.isNotEmpty || produk.bumbu.isNotEmpty) ...[
                      _judulSeksi(
                          'Bahan & Bumbu', Icons.eco_outlined, ctaGreen),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Daftar bahan
                            if (produk.bahan.isNotEmpty)
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(14),
                                  border:
                                      Border.all(color: Colors.grey.shade200),
                                  boxShadow: [
                                    BoxShadow(
                                        color: Colors.black.withOpacity(0.05),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2))
                                  ],
                                ),
                                child: Column(
                                  children: produk.bahan.map((b) {
                                    final parts = b.split(' - ');
                                    final nama = parts[0];
                                    final takaran =
                                        parts.length > 1 ? parts[1] : '';
                                    return _itemBahan(nama, takaran);
                                  }).toList(),
                                ),
                              ),

                            // Bumbu chips
                            if (produk.bumbu.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              const Text('Bumbu:',
                                  style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                      color: primaryGreen)),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: produk.bumbu
                                    .map((b) => Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 12, vertical: 6),
                                          decoration: BoxDecoration(
                                            color: ctaGreen.withOpacity(0.1),
                                            borderRadius:
                                                BorderRadius.circular(20),
                                            border: Border.all(
                                                color:
                                                    ctaGreen.withOpacity(0.35)),
                                          ),
                                          child: Text(b,
                                              style: const TextStyle(
                                                  color: primaryGreen,
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w500)),
                                        ))
                                    .toList(),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const _Divider(),
                    ],

                    // ── CARA MEMASAK ──
                    if (produk.caraMasak.isNotEmpty) ...[
                      _judulSeksi('Cara Memasak', Icons.soup_kitchen_outlined,
                          ctaGreen),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        child: Column(
                          children:
                              produk.caraMasak.asMap().entries.map((entry) {
                            return _langkahMasak(
                                (entry.key + 1).toString(), entry.value);
                          }).toList(),
                        ),
                      ),
                    ],

                    // Ruang untuk bottomSheet
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ],
          ),

          // ── BOTTOM SHEET FIXED ──
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 12,
                      offset: const Offset(0, -3))
                ],
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Row(
                children: [
                  // Counter
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: ctaGreen.withOpacity(0.4)),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        _tombolCounter(
                            Icons.remove,
                            () => setState(
                                () => jumlah = jumlah > 1 ? jumlah - 1 : 1)),
                        Container(
                          constraints: const BoxConstraints(minWidth: 36),
                          alignment: Alignment.center,
                          child: Text('$jumlah',
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: primaryGreen)),
                        ),
                        _tombolCounter(
                            Icons.add, () => setState(() => jumlah++)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  // Tombol tambah
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ctaGreen,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      onPressed: _tambahKeKeranjang,
                      icon: const Icon(Icons.shopping_bag_outlined,
                          color: Colors.white, size: 20),
                      label: const Text('Tambah ke Keranjang',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 15)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── WIDGETS ──

  Widget _fotoPlaceholder() {
    return Container(
      color: Colors.grey[100],
      child: Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.eco, size: 80, color: ctaGreen.withOpacity(0.4)),
          const SizedBox(height: 8),
          Text('Foto tidak tersedia',
              style: TextStyle(color: Colors.grey[400])),
        ]),
      ),
    );
  }

  Widget _judulSeksi(String judul, IconData ikon, Color warna) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      child: Row(children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
              color: warna.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8)),
          child: Icon(ikon, color: warna, size: 18),
        ),
        const SizedBox(width: 10),
        Text(judul,
            style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: primaryGreen)),
      ]),
    );
  }

  Widget _gridNilaiGizi() {
    final n = widget.produk.nilaiGizi;
    final protein = n['protein'] ?? 0;
    final karbo = n['karbo'] ?? 0;
    final lemak = n['lemak'] ?? 0;
    final kalori = n['kalori'] ?? 0;

    if (protein == 0 && karbo == 0 && lemak == 0 && kalori == 0) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.grey[50],
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.info_outline, color: Colors.grey[400], size: 18),
          const SizedBox(width: 8),
          Text('Data gizi belum tersedia',
              style: TextStyle(color: Colors.grey[500])),
        ]),
      );
    }

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      childAspectRatio: 1.7,
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      children: [
        _itemGizi('Protein', '${protein}g', Icons.fitness_center,
            Colors.red.shade400),
        _itemGizi(
            'Karbohidrat', '${karbo}g', Icons.grain, Colors.orange.shade400),
        _itemGizi(
            'Lemak', '${lemak}g', Icons.water_drop, Colors.amber.shade700),
        _itemGizi(
            'Kalori', '$kalori kcal', Icons.local_fire_department, ctaGreen),
      ],
    );
  }

  Widget _itemGizi(String label, String nilai, IconData ikon, Color warna) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: warna.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
              color: warna.withOpacity(0.08),
              blurRadius: 8,
              offset: const Offset(0, 2))
        ],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
                color: warna.withOpacity(0.12),
                borderRadius: BorderRadius.circular(6)),
            child: Icon(ikon, color: warna, size: 14),
          ),
          const SizedBox(width: 6),
          Text(label,
              style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 11,
                  fontWeight: FontWeight.w500)),
        ]),
        const Spacer(),
        Text(nilai,
            style: TextStyle(
                color: warna, fontSize: 18, fontWeight: FontWeight.bold)),
      ]),
    );
  }

  Widget _itemBahan(String nama, String takaran) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(children: [
        Container(
            width: 6,
            height: 6,
            decoration:
                const BoxDecoration(color: ctaGreen, shape: BoxShape.circle)),
        const SizedBox(width: 10),
        Expanded(child: Text(nama, style: const TextStyle(fontSize: 14))),
        if (takaran.isNotEmpty)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              color: primaryGreen.withOpacity(0.07),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(takaran,
                style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: primaryGreen)),
          ),
      ]),
    );
  }

  Widget _langkahMasak(String nomor, String isi) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 28,
          height: 28,
          decoration:
              const BoxDecoration(color: ctaGreen, shape: BoxShape.circle),
          alignment: Alignment.center,
          child: Text(nomor,
              style: const TextStyle(
                  fontSize: 13,
                  color: Colors.white,
                  fontWeight: FontWeight.bold)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(isi,
                style: TextStyle(
                    color: Colors.grey[700], fontSize: 14, height: 1.4)),
          ),
        ),
      ]),
    );
  }

  Widget _tombolCounter(IconData ikon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: ctaGreen.withOpacity(0.08),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(ikon, size: 18, color: ctaGreen),
      ),
    );
  }

  String _fmt(int harga) => harga.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.');
}

class _Divider extends StatelessWidget {
  const _Divider();
  @override
  Widget build(BuildContext context) {
    return Container(height: 6, color: Colors.grey[50]);
  }
}
