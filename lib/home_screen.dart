import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'cart_model.dart';
import 'menu_service.dart';
import 'product_detail_screen.dart';
import 'lokasi_manager.dart';
import 'notification_screen.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback? onKeranjangBerubah;
  const HomeScreen({super.key, this.onKeranjangBerubah});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final Color primaryGreen = const Color(0xFF1A4229);
  final Color ctaGreen = const Color(0xFF69A939);
  final Color bgCream = const Color(0xFFFFFFFF);
  final Color goldAccent = const Color(0xFFC9A84C);

  final KeranjangManager _keranjang = KeranjangManager();
  final LokasiManager _lokasi = LokasiManager();

  String? _filterKategori;
  String? _filterProgram;
  String? _filterPaket;
  int? _hargaMin;
  int? _hargaMax;

  final List<String> _daftarKategori = ['Berkuah', 'Tumis', 'Goreng'];
  final List<String> _daftarProgram = ['Diet', 'Bulking'];
  final List<String> _daftarPaket = ['Satuan', 'Bundling'];

  final TextEditingController _cariController = TextEditingController();
  final TextEditingController _hargaMinController = TextEditingController();
  final TextEditingController _hargaMaxController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  String _kataCari = '';
  bool _tampilTombolAtas = false;

  List<Produk> _semuaProduk = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();

    MenuService.streamSemuaMenu().listen((produk) {
      if (mounted) {
        setState(() {
          _semuaProduk = produk;
          _isLoading = false;
        });
      }
    }, onError: (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    });

    _scrollController.addListener(() {
      if (_scrollController.offset > 300 && !_tampilTombolAtas) {
        setState(() => _tampilTombolAtas = true);
      } else if (_scrollController.offset <= 300 && _tampilTombolAtas) {
        setState(() => _tampilTombolAtas = false);
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!LokasiManager().sudahDitanya) {
        LokasiManager().tandaiSudahDitanya();
        _tampilIzinLokasi();
      }
    });
  }

  @override
  void dispose() {
    _cariController.dispose();
    _scrollController.dispose();
    _hargaMinController.dispose();
    _hargaMaxController.dispose();
    super.dispose();
  }

  // ── LOKASI ──────────────────────────────────────────────

  Future<void> _tampilIzinLokasi() async {
    final izin = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(children: [
          Icon(Icons.location_on, color: primaryGreen),
          const SizedBox(width: 8),
          const Text('Izin Lokasi'),
        ]),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: primaryGreen.withOpacity(0.08),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(children: [
                Icon(Icons.my_location, color: primaryGreen, size: 28),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Racik.In ingin mendeteksi lokasi Anda untuk mengetahui outlet terdekat.',
                    style: TextStyle(fontSize: 13),
                  ),
                ),
              ]),
            ),
            const SizedBox(height: 12),
            const Text(
              'Lokasi digunakan untuk memastikan Anda berada dalam jangkauan pengiriman kami.',
              style: TextStyle(color: Colors.grey, fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Tidak Sekarang',
                style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: ctaGreen,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8))),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Izinkan', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (!mounted) return;

    if (izin == true) {
      await _deteksiLokasi();
    } else {
      _tampilkanPilihLokasi(wajib: true);
    }
  }

  Future<void> _deteksiLokasi() async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) =>
          Center(child: CircularProgressIndicator(color: ctaGreen)),
    );

    final status = await LokasiManager().cekGPS();
    if (!mounted) return;
    Navigator.pop(context);

    switch (status) {
      case LokasiStatus.terjangkau:
        _tampilKonfirmasiKota(LokasiManager().kotaDipilih!);
        break;
      case LokasiStatus.diluarJangkauan:
        _tampilDiluarJangkauan();
        break;
      case LokasiStatus.layananMati:
        _tampilDialogLokasiMati();
        break;
      case LokasiStatus.izinDitolak:
        _tampilDialogIzinDitolak();
        break;
      case LokasiStatus.gagal:
        _tampilkanPilihLokasi(wajib: true);
        break;
    }
  }

  void _tampilKonfirmasiKota(KotaOutlet kota) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(children: [
          Icon(Icons.location_on, color: primaryGreen),
          const SizedBox(width: 8),
          const Text('Lokasi Terdeteksi'),
        ]),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: primaryGreen.withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(children: [
                Icon(Icons.storefront, color: primaryGreen, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(kota.namaOutlet,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 14)),
                      const SizedBox(height: 4),
                      Text(kota.alamatOutlet,
                          style: const TextStyle(
                              color: Colors.grey, fontSize: 12)),
                      const SizedBox(height: 4),
                      Row(children: [
                        Icon(Icons.access_time, size: 12, color: ctaGreen),
                        const SizedBox(width: 4),
                        Text(kota.jamBuka,
                            style: TextStyle(color: ctaGreen, fontSize: 12)),
                      ]),
                    ],
                  ),
                ),
              ]),
            ),
            const SizedBox(height: 12),
            Text(
              'Kamu berada di sekitar ${kota.nama}. Apakah ini benar?',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey, fontSize: 13),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _tampilkanPilihLokasi(wajib: false);
            },
            child: const Text('Bukan di sini'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: ctaGreen,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8))),
            onPressed: () {
              LokasiManager().pilihKota(kota);
              setState(() {});
              Navigator.pop(ctx);
            },
            child:
                const Text('Ya, Benar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _tampilDiluarJangkauan() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(children: [
          Icon(Icons.location_off, color: Colors.red),
          SizedBox(width: 8),
          Expanded(child: Text('Di Luar Jangkauan')),
        ]),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Lokasi Anda berada di luar area layanan kami.'),
            const SizedBox(height: 12),
            const Text('Racik.In saat ini hanya tersedia di:',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Row(children: [
              Icon(Icons.location_city, color: primaryGreen, size: 16),
              const SizedBox(width: 8),
              const Text('Bondowoso, Jawa Timur'),
            ]),
            const SizedBox(height: 12),
            const Text(
              'Silakan pilih lokasi Bondowoso secara manual untuk melanjutkan pemesanan.',
              style: TextStyle(color: Colors.grey, fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _tampilkanPilihLokasi(wajib: false);
            },
            child: Text('Pilih Kota Manual',
                style: TextStyle(color: primaryGreen)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.grey),
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Lihat Menu Saja',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _tampilDialogLokasiMati() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(children: [
          Icon(Icons.location_disabled, color: Colors.orange),
          SizedBox(width: 8),
          Text('Lokasi Tidak Aktif'),
        ]),
        content: const Text(
            'Aktifkan layanan lokasi agar kami dapat mendeteksi jangkauan pengiriman.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _tampilkanPilihLokasi(wajib: true);
            },
            child: const Text('Pilih Manual'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: ctaGreen),
            onPressed: () async {
              Navigator.pop(ctx);
              await Geolocator.openLocationSettings();
              if (!mounted) return;
              _tampilkanPilihLokasi(wajib: true);
            },
            child:
                const Text('Aktifkan', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _tampilDialogIzinDitolak() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(children: [
          Icon(Icons.location_off, color: Colors.red),
          SizedBox(width: 8),
          Text('Izin Lokasi Ditolak'),
        ]),
        content: const Text(
            'Racik.In membutuhkan izin lokasi untuk mendeteksi jangkauan pengiriman.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _tampilkanPilihLokasi(wajib: true);
            },
            child: const Text('Pilih Manual'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: ctaGreen),
            onPressed: () async {
              Navigator.pop(ctx);
              await Geolocator.openAppSettings();
              if (!mounted) return;
              _tampilkanPilihLokasi(wajib: true);
            },
            child: const Text('Buka Pengaturan',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // ── FILTER & SEARCH ──────────────────────────────────────

  void _scrollKeAtas() {
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
  }

  List<Produk> _filterProduk(List<Produk> semua) {
    List<Produk> hasil = semua;
    if (_kataCari.isNotEmpty) {
      hasil = hasil
          .where((p) => p.nama.toLowerCase().contains(_kataCari.toLowerCase()))
          .toList();
    }
    if (_filterKategori != null) {
      hasil = hasil.where((p) => p.kategori == _filterKategori).toList();
    }
    if (_filterProgram != null) {
      hasil = hasil.where((p) {
        final text = '${p.nama} ${p.deskripsi}'.toLowerCase();
        if (_filterProgram == 'Diet') {
          return text.contains('diet') ||
              text.contains('rendah kalori') ||
              text.contains('sehat');
        } else {
          return text.contains('bulking') ||
              text.contains('protein') ||
              text.contains('kalori tinggi');
        }
      }).toList();
    }
    if (_filterPaket != null) {
      if (_filterPaket == 'Bundling') {
        hasil = hasil.where((p) => p.kategori == 'Bundle').toList();
      } else {
        hasil = hasil.where((p) => p.kategori != 'Bundle').toList();
      }
    }
    if (_hargaMin != null) {
      hasil = hasil.where((p) => p.harga >= _hargaMin!).toList();
    }
    if (_hargaMax != null) {
      hasil = hasil.where((p) => p.harga <= _hargaMax!).toList();
    }
    return hasil;
  }

  void _tampilkanPilihLokasi({bool wajib = false}) {
    showModalBottomSheet(
      context: context,
      isDismissible: !wajib,
      enableDrag: !wajib,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _DialogPilihLokasi(
        primaryGreen: primaryGreen,
        ctaGreen: ctaGreen,
        kotaDipilih: _lokasi.kotaDipilih,
        onPilih: (kota) {
          _lokasi.pilihKota(kota);
          setState(() {});
          Navigator.pop(context);
        },
      ),
    );
  }

  void _keNotifikasi() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const NotificationScreen()),
    );
  }

  void _tampilkanFilter() {
    _hargaMinController.text = _hargaMin != null ? _hargaMin.toString() : '';
    _hargaMaxController.text = _hargaMax != null ? _hargaMax.toString() : '';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setStateSheet) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(2)),
                  ),
                ),
                Row(children: [
                  Icon(Icons.filter_list, color: primaryGreen),
                  const SizedBox(width: 8),
                  const Text('Filter Produk',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ]),
                const SizedBox(height: 20),
                const Text('Program',
                    style:
                        TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _chipFilter('Semua', _filterProgram == null,
                        () => setStateSheet(() => _filterProgram = null)),
                    ..._daftarProgram.map((p) => _chipFilter(
                          p,
                          _filterProgram == p,
                          () => setStateSheet(() => _filterProgram = p),
                        )),
                  ],
                ),
                const SizedBox(height: 20),
                const Text('Paket',
                    style:
                        TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _chipFilter('Semua', _filterPaket == null,
                        () => setStateSheet(() => _filterPaket = null)),
                    ..._daftarPaket.map((p) => _chipFilter(
                          p,
                          _filterPaket == p,
                          () => setStateSheet(() => _filterPaket = p),
                        )),
                  ],
                ),
                const SizedBox(height: 20),
                const Text('Kisaran Harga',
                    style:
                        TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _hargaMinController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Harga Min',
                          hintText: '5.000',
                          prefixText: 'Rp ',
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10)),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 12),
                        ),
                        onChanged: (val) => setStateSheet(() {}),
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 10),
                      child: Text('—',
                          style: TextStyle(fontSize: 18, color: Colors.grey)),
                    ),
                    Expanded(
                      child: TextFormField(
                        controller: _hargaMaxController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Harga Max',
                          hintText: '50.000',
                          prefixText: 'Rp ',
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10)),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 12),
                        ),
                        onChanged: (val) => setStateSheet(() {}),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          setStateSheet(() {
                            _filterProgram = null;
                            _filterPaket = null;
                            _hargaMinController.clear();
                            _hargaMaxController.clear();
                          });
                          setState(() {
                            _hargaMin = null;
                            _hargaMax = null;
                          });
                        },
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: primaryGreen),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: Text('Reset',
                            style: TextStyle(color: primaryGreen)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _hargaMin = _hargaMinController.text.isNotEmpty
                                ? int.tryParse(_hargaMinController.text)
                                : null;
                            _hargaMax = _hargaMaxController.text.isNotEmpty
                                ? int.tryParse(_hargaMaxController.text)
                                : null;
                          });
                          Navigator.pop(ctx);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: ctaGreen,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: const Text('Terapkan Filter',
                            style:
                                TextStyle(color: Colors.white, fontSize: 16)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _chipFilter(String label, bool dipilih, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: dipilih ? ctaGreen : Colors.grey[100],
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: dipilih ? ctaGreen : Colors.grey.shade300,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: dipilih ? Colors.white : Colors.black87,
            fontWeight: dipilih ? FontWeight.bold : FontWeight.normal,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  void _tambahKeKeranjang(Produk produk) {
    _keranjang.tambahItem(
      idProduk: produk.id,
      namaProduk: produk.nama,
      hargaProduk: produk.harga,
      fotoProduk: produk.fotoProduk,
    );
    widget.onKeranjangBerubah?.call();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('${produk.nama} ditambahkan ke keranjang'),
        duration: const Duration(seconds: 1),
        backgroundColor: ctaGreen,
      ));
    }
  }

  void _keDetailProduk(Produk produk) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProductDetailScreen(
          produk: produk,
          onTambahKeranjang: _tambahKeKeranjang,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final kota = _lokasi.kotaDipilih;
    final produkTampil = _filterProduk(_semuaProduk);

    return Scaffold(
      backgroundColor: bgCream,
      floatingActionButton: _tampilTombolAtas
          ? FloatingActionButton.small(
              onPressed: _scrollKeAtas,
              backgroundColor: ctaGreen,
              child: const Icon(Icons.keyboard_arrow_up, color: Colors.white),
            )
          : null,
      body: SafeArea(
        child: ScrollConfiguration(
          behavior: const ScrollBehavior().copyWith(scrollbars: false),
          child: NestedScrollView(
            controller: _scrollController,
            headerSliverBuilder: (context, innerBoxIsScrolled) => [
              // ── HEADER ──────────────────────────────────
              SliverToBoxAdapter(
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
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(28),
                      bottomRight: Radius.circular(28),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: primaryGreen.withOpacity(0.4),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // ── WIDGET LOKASI ──────────────
                          GestureDetector(
                            onTap: () => _tampilkanPilihLokasi(),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(Icons.location_on,
                                      color: Colors.white, size: 16),
                                ),
                                const SizedBox(width: 8),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Baris 1: nama kecamatan / kota
                                    Row(children: [
                                      Text(
                                        _lokasi.namaLokasi.isNotEmpty
                                            ? _lokasi.namaLokasi
                                            : kota != null
                                                ? kota.nama
                                                : 'Pilih Lokasi',
                                        style: const TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white),
                                      ),
                                      const SizedBox(width: 2),
                                      const Icon(Icons.keyboard_arrow_down,
                                          size: 18, color: Colors.white70),
                                    ]),
                                    // Baris 2: alamat lengkap (lebih rinci)
                                    if (_lokasi.alamatUser.isNotEmpty)
                                      SizedBox(
                                        width: 210,
                                        child: Text(
                                          _lokasi.alamatUser,
                                          style: const TextStyle(
                                              color: Colors.white70,
                                              fontSize: 11,
                                              height: 1.3),
                                          overflow: TextOverflow.ellipsis,
                                          maxLines: 2,
                                        ),
                                      )
                                    else if (kota != null)
                                      SizedBox(
                                        width: 210,
                                        child: Text(
                                          kota.alamatOutlet,
                                          style: const TextStyle(
                                              color: Colors.white60,
                                              fontSize: 11,
                                              height: 1.3),
                                          overflow: TextOverflow.ellipsis,
                                          maxLines: 2,
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          // ── IKON NOTIFIKASI ────────────
                          GestureDetector(
                            onTap: _keNotifikasi,
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Stack(children: [
                                const Icon(Icons.notifications_none,
                                    color: Colors.white, size: 24),
                                Positioned(
                                  right: 0,
                                  top: 0,
                                  child: Container(
                                    width: 7,
                                    height: 7,
                                    decoration: const BoxDecoration(
                                        color: Color(0xFFFF6B6B),
                                        shape: BoxShape.circle),
                                  ),
                                ),
                              ]),
                            ),
                          ),
                        ],
                      ),
                      if (kota != null) ...[
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                                color: Colors.white.withOpacity(0.25),
                                width: 1),
                          ),
                          child: Row(children: [
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(Icons.storefront,
                                  color: Colors.white, size: 16),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(kota.namaOutlet,
                                      style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13)),
                                  Text(kota.alamatOutlet,
                                      style: TextStyle(
                                          color: Colors.white.withOpacity(0.7),
                                          fontSize: 11)),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 5),
                              decoration: BoxDecoration(
                                color: ctaGreen.withOpacity(0.8),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(kota.jamBuka,
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 0.3)),
                            ),
                          ]),
                        ),
                      ],
                      const SizedBox(height: 16),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.06),
                              blurRadius: 12,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: TextField(
                          controller: _cariController,
                          onChanged: (val) => setState(() => _kataCari = val),
                          decoration: InputDecoration(
                            hintText: 'Cari sayur segar hari ini...',
                            hintStyle: TextStyle(
                                color: Colors.grey[400], fontSize: 14),
                            prefixIcon:
                                Icon(Icons.search, color: ctaGreen, size: 22),
                            suffixIcon: _kataCari.isNotEmpty
                                ? IconButton(
                                    icon: Icon(Icons.close,
                                        color: Colors.grey[400], size: 20),
                                    onPressed: () {
                                      _cariController.clear();
                                      setState(() => _kataCari = '');
                                    })
                                : null,
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide.none),
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding:
                                const EdgeInsets.symmetric(vertical: 14),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ── BANNER ──────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.asset(
                      'assets/banner.png',
                      height: 150,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        height: 150,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [primaryGreen, ctaGreen],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_photo_alternate,
                                color: Colors.white, size: 40),
                            SizedBox(height: 8),
                            Text('Upload foto banner ke assets/banner.png',
                                style: TextStyle(color: Colors.white),
                                textAlign: TextAlign.center),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // ── STICKY FILTER ────────────────────────────
              SliverPersistentHeader(
                pinned: true,
                delegate: _StickyFilterDelegate(
                  primaryGreen: primaryGreen,
                  ctaGreen: ctaGreen,
                  bgCream: bgCream,
                  onFilterTap: _tampilkanFilter,
                  filterKategori: _filterKategori,
                  filterProgram: _filterProgram,
                  filterPaket: _filterPaket,
                  adaFilterHarga: _hargaMin != null || _hargaMax != null,
                  labelHarga: (_hargaMin != null || _hargaMax != null)
                      ? 'Rp ${_hargaMin ?? 0} - Rp ${_hargaMax ?? '∞'}'
                      : null,
                  daftarKategori: _daftarKategori,
                  filterKategoriDipilih: _filterKategori,
                  onPilihKategori: (k) => setState(() => _filterKategori = k),
                  onHapusProgram: () => setState(() => _filterProgram = null),
                  onHapusPaket: () => setState(() => _filterPaket = null),
                  onHapusHarga: () => setState(() {
                    _hargaMin = null;
                    _hargaMax = null;
                    _hargaMinController.clear();
                    _hargaMaxController.clear();
                  }),
                ),
              ),
            ],
            body: _buildBody(produkTampil),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(List<Produk> produkTampil) {
    if (_isLoading) {
      return Center(child: CircularProgressIndicator(color: ctaGreen));
    }
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 40),
            const SizedBox(height: 8),
            Text('Gagal memuat menu: $_error',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }
    if (produkTampil.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 50, color: Colors.grey[400]),
            const SizedBox(height: 10),
            Text(
              _semuaProduk.isEmpty
                  ? 'Belum ada menu. Tambah menu via Firebase.'
                  : 'Produk tidak ditemukan',
              style: TextStyle(color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${produkTampil.length} produk ditemukan',
              style: TextStyle(color: Colors.grey[600], fontSize: 13)),
          const SizedBox(height: 10),
          Expanded(
            child: GridView.builder(
              padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).padding.bottom + 80),
              itemCount: produkTampil.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 0.68,
              ),
              itemBuilder: (context, index) =>
                  _kartuProduk(produkTampil[index]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _kartuProduk(Produk produk) {
    final bool isBundle = produk.kategori == 'Bundle';
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
            color: isBundle ? goldAccent.withOpacity(0.5) : Colors.grey[200]!,
            width: isBundle ? 1.5 : 1),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.10),
              blurRadius: 12,
              offset: const Offset(0, 4)),
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 4,
              offset: const Offset(0, 1)),
        ],
      ),
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => _keDetailProduk(produk),
              child: Stack(children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: _fotoWidget(produk.fotoProduk, double.infinity, null),
                ),
                if (isBundle)
                  Positioned(
                    top: 6,
                    left: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 3),
                      decoration: BoxDecoration(
                        color: goldAccent,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text('BUNDLE',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.bold)),
                    ),
                  ),
              ]),
            ),
          ),
          const SizedBox(height: 8),
          Text(produk.nama,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              maxLines: 2,
              overflow: TextOverflow.ellipsis),
          const SizedBox(height: 2),
          Text('Rp ${_fmt(produk.harga)}',
              style: TextStyle(
                  color: primaryGreen,
                  fontWeight: FontWeight.w600,
                  fontSize: 13)),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _keDetailProduk(produk),
                  style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      side: BorderSide(color: primaryGreen)),
                  child: Text('Detail',
                      style: TextStyle(color: primaryGreen, fontSize: 12)),
                ),
              ),
              const SizedBox(width: 5),
              Container(
                decoration: BoxDecoration(
                  color: ctaGreen,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: IconButton(
                  onPressed: () => _tambahKeKeranjang(produk),
                  icon: const Icon(Icons.add_shopping_cart,
                      color: Colors.white, size: 18),
                  padding: const EdgeInsets.all(6),
                  constraints: const BoxConstraints(),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }

  String _fmt(int harga) => harga.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.');
}

// ── Sticky Header ─────────────────────────────────────────
class _StickyFilterDelegate extends SliverPersistentHeaderDelegate {
  final Color primaryGreen;
  final Color ctaGreen;
  final Color bgCream;
  final VoidCallback onFilterTap;
  final String? filterKategori;
  final String? filterProgram;
  final String? filterPaket;
  final bool adaFilterHarga;
  final String? labelHarga;
  final List<String> daftarKategori;
  final String? filterKategoriDipilih;
  final Function(String?) onPilihKategori;
  final VoidCallback onHapusProgram;
  final VoidCallback onHapusPaket;
  final VoidCallback onHapusHarga;

  _StickyFilterDelegate({
    required this.primaryGreen,
    required this.ctaGreen,
    required this.bgCream,
    required this.onFilterTap,
    required this.filterKategori,
    required this.filterProgram,
    required this.filterPaket,
    required this.adaFilterHarga,
    required this.labelHarga,
    required this.daftarKategori,
    required this.filterKategoriDipilih,
    required this.onPilihKategori,
    required this.onHapusProgram,
    required this.onHapusPaket,
    required this.onHapusHarga,
  });

  bool get _adaFilterAktif =>
      filterProgram != null || filterPaket != null || adaFilterHarga;

  @override
  double get minExtent => 90;
  @override
  double get maxExtent => 90;
  @override
  bool shouldRebuild(_StickyFilterDelegate old) => true;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: 4,
                height: 20,
                decoration: BoxDecoration(
                  color: ctaGreen,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              const Text('Produk Segar',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const Spacer(),
              GestureDetector(
                onTap: onFilterTap,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: ctaGreen.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: ctaGreen.withOpacity(0.4)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.filter_list, color: ctaGreen, size: 16),
                      const SizedBox(width: 4),
                      Text('Filter',
                          style: TextStyle(
                              color: ctaGreen,
                              fontWeight: FontWeight.w600,
                              fontSize: 13)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _chipKategori('Semua', filterKategoriDipilih == null,
                    () => onPilihKategori(null)),
                const SizedBox(width: 6),
                ...daftarKategori.map((k) => Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: _chipKategori(
                        k,
                        filterKategoriDipilih == k,
                        () => onPilihKategori(
                            filterKategoriDipilih == k ? null : k),
                      ),
                    )),
                if (_adaFilterAktif) ...[
                  Container(
                    width: 1,
                    height: 20,
                    margin: const EdgeInsets.symmetric(horizontal: 6),
                    color: Colors.grey.shade300,
                  ),
                  if (filterProgram != null)
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: _chipAktif(filterProgram!, onHapusProgram),
                    ),
                  if (filterPaket != null)
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: _chipAktif(filterPaket!, onHapusPaket),
                    ),
                  if (adaFilterHarga)
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: _chipAktif(labelHarga ?? 'Harga', onHapusHarga),
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _chipKategori(String label, bool dipilih, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: dipilih ? ctaGreen : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: dipilih ? ctaGreen : Colors.grey.shade300,
          ),
          boxShadow: dipilih
              ? [
                  BoxShadow(
                      color: ctaGreen.withOpacity(0.3),
                      blurRadius: 4,
                      offset: const Offset(0, 2))
                ]
              : [],
        ),
        child: Text(
          label,
          style: TextStyle(
            color: dipilih ? Colors.white : Colors.black87,
            fontWeight: dipilih ? FontWeight.bold : FontWeight.normal,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  Widget _chipAktif(String label, VoidCallback onHapus) {
    return GestureDetector(
      onTap: onHapus,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: ctaGreen.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: ctaGreen.withOpacity(0.4)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label, style: TextStyle(color: ctaGreen, fontSize: 12)),
            const SizedBox(width: 4),
            Icon(Icons.close, color: ctaGreen, size: 14),
          ],
        ),
      ),
    );
  }
}

// ── Foto Widget ───────────────────────────────────────────
Widget _fotoWidget(String? url, double width, double? height) {
  if (url != null && url.isNotEmpty) {
    return Image.network(
      url,
      width: width,
      height: height,
      fit: BoxFit.cover,
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (wasSynchronouslyLoaded) return child;
        return AnimatedOpacity(
          opacity: frame == null ? 0 : 1,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeIn,
          child: frame == null ? _placeholder() : child,
        );
      },
      errorBuilder: (_, __, ___) => _placeholder(),
    );
  }
  return _placeholder();
}

Widget _placeholder() {
  return Container(
    width: double.infinity,
    color: Colors.grey[100]!,
    child: Center(
      child: Icon(Icons.eco,
          size: 36, color: const Color(0xFF69A939).withOpacity(0.4)),
    ),
  );
}

// ── Dialog Pilih Lokasi ───────────────────────────────────
class _DialogPilihLokasi extends StatelessWidget {
  final Color primaryGreen;
  final Color ctaGreen;
  final KotaOutlet? kotaDipilih;
  final Function(KotaOutlet) onPilih;

  const _DialogPilihLokasi({
    required this.primaryGreen,
    required this.ctaGreen,
    required this.onPilih,
    this.kotaDipilih,
  });

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      minChildSize: 0.4,
      maxChildSize: 0.92,
      builder: (_, scrollController) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: ListView(
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2)),
              ),
            ),
            Row(children: [
              Icon(Icons.location_on, color: primaryGreen),
              const SizedBox(width: 8),
              const Text('Pilih Lokasi Anda',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ]),
            const SizedBox(height: 6),
            const Text(
              'Pilih kota tempat Anda berada agar kami bisa mengarahkan ke outlet terdekat.',
              style: TextStyle(color: Colors.grey, fontSize: 13),
            ),
            const SizedBox(height: 20),
            ...daftarKota.map((kota) {
              final bool dipilih = kotaDipilih?.id == kota.id;
              return GestureDetector(
                onTap: () => onPilih(kota),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: dipilih
                        ? primaryGreen.withOpacity(0.07)
                        : Colors.grey[50],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: dipilih ? primaryGreen : Colors.grey.shade200,
                      width: dipilih ? 1.5 : 1,
                    ),
                  ),
                  child: Row(children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: dipilih
                            ? primaryGreen.withOpacity(0.15)
                            : Colors.grey[200],
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.storefront,
                          color: dipilih ? primaryGreen : Colors.grey,
                          size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [
                            Text(kota.nama,
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                    color:
                                        dipilih ? primaryGreen : Colors.black)),
                            const SizedBox(width: 6),
                            Text(kota.provinsi,
                                style: const TextStyle(
                                    color: Colors.grey, fontSize: 12)),
                          ]),
                          const SizedBox(height: 2),
                          Text(kota.namaOutlet,
                              style: const TextStyle(
                                  color: Colors.grey, fontSize: 12)),
                          Text(kota.jamBuka,
                              style: TextStyle(
                                  color: ctaGreen,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                    if (dipilih)
                      Icon(Icons.check_circle, color: ctaGreen, size: 22),
                  ]),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
