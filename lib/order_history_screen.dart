// order_history_screen.dart
import 'package:flutter/material.dart';
import 'order_model.dart';
import 'order_service.dart';

class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  final Color primaryGreen = const Color(0xFF1A4229);
  final Color ctaGreen = const Color(0xFF69A939);

  final OrderService _service = OrderService();
  List<RiwayatPesanan> _daftarPesanan = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _muatPesanan();
  }

  Future<void> _muatPesanan() async {
    setState(() => _isLoading = true);
    try {
      final data = await _service.ambilPesananSaya();
      RiwayatPesananManager().daftarPesanan = data;
      setState(() => _daftarPesanan = data);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal memuat pesanan: $e'),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: const Color(0xFFF7F7F2),
        appBar: PreferredSize(
          preferredSize:
              const Size.fromHeight(kToolbarHeight + kTextTabBarHeight),
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF1A4229),
                  Color(0xFF2A5C3F),
                  Color(0xFF3A7A52)
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              iconTheme: const IconThemeData(color: Colors.white),
              title: const Text(
                "Riwayat Pesanan",
                style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 17),
              ),
              actions: [
                IconButton(
                  onPressed: _muatPesanan,
                  icon:
                      const Icon(Icons.refresh_rounded, color: Colors.white70),
                  tooltip: 'Refresh',
                ),
              ],
              bottom: TabBar(
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white60,
                indicatorColor: ctaGreen,
                indicatorWeight: 3,
                labelStyle: const TextStyle(fontWeight: FontWeight.bold),
                tabs: const [
                  Tab(text: "Semua"),
                  Tab(text: "Diproses"),
                  Tab(text: "Selesai"),
                ],
              ),
            ),
          ),
        ),
        body: _isLoading
            ? Center(
                child: CircularProgressIndicator(color: ctaGreen),
              )
            : _daftarPesanan.isEmpty
                ? _tampilKosong()
                : RefreshIndicator(
                    color: ctaGreen,
                    onRefresh: _muatPesanan,
                    child: TabBarView(
                      children: [
                        _daftarPesananWidget(context, _daftarPesanan),
                        _daftarPesananWidget(
                          context,
                          _daftarPesanan
                              .where((p) =>
                                  p.statusSaatIni != StatusPesanan.selesai)
                              .toList(),
                        ),
                        _daftarPesananWidget(
                          context,
                          _daftarPesanan
                              .where((p) =>
                                  p.statusSaatIni == StatusPesanan.selesai)
                              .toList(),
                        ),
                      ],
                    ),
                  ),
      ),
    );
  }

  Widget _tampilKosong() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: ctaGreen.withOpacity(0.08),
            ),
            child: Icon(Icons.receipt_long_outlined, size: 70, color: ctaGreen),
          ),
          const SizedBox(height: 20),
          Text(
            "Belum ada pesanan",
            style: TextStyle(
                fontSize: 17, fontWeight: FontWeight.bold, color: primaryGreen),
          ),
          const SizedBox(height: 8),
          Text(
            "Mulai belanja dan pesanan Anda\nakan muncul di sini",
            style: TextStyle(color: Colors.grey[500], height: 1.5),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _daftarPesananWidget(
      BuildContext context, List<RiwayatPesanan> pesanan) {
    if (pesanan.isEmpty) {
      return Center(
        child: Text(
          "Tidak ada pesanan di kategori ini",
          style: TextStyle(color: Colors.grey[500]),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: pesanan.length,
      itemBuilder: (context, index) => _kartuPesanan(context, pesanan[index]),
    );
  }

  Widget _kartuPesanan(BuildContext context, RiwayatPesanan pesanan) {
    final namaItems = pesanan.items.map((i) => i.namaProduk).take(2).join(', ');
    final sisaItems =
        pesanan.items.length > 2 ? ' +${pesanan.items.length - 2} lainnya' : '';

    // ✅ PERBAIKAN: ambil foto dari item pertama
    final fotoPertama =
        pesanan.items.isNotEmpty ? pesanan.items.first.fotoProduk : null;

    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 12,
              offset: const Offset(0, 5))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(_formatTanggal(pesanan.waktuPesan),
                  style: TextStyle(color: Colors.grey[500], fontSize: 12)),
              _badgeStatus(pesanan.statusSaatIni),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            pesanan.kodePesanan,
            style: TextStyle(
                color: primaryGreen, fontWeight: FontWeight.bold, fontSize: 13),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              // ✅ PERBAIKAN: tampilkan foto produk
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: fotoPertama != null && fotoPertama.isNotEmpty
                    ? Image.network(
                        fotoPertama,
                        width: 62,
                        height: 62,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _fotoPlaceholder(),
                      )
                    : _fotoPlaceholder(),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "$namaItems$sisaItems",
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: primaryGreen,
                          height: 1.4),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Text("Total Belanja",
                        style:
                            TextStyle(color: Colors.grey[500], fontSize: 12)),
                    const SizedBox(height: 2),
                    Text(
                      "Rp ${_formatHarga(pesanan.totalHarga)}",
                      style: TextStyle(
                          color: ctaGreen,
                          fontWeight: FontWeight.bold,
                          fontSize: 15),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 18),
            child: Divider(color: Colors.grey.shade200),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              OutlinedButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => DetailPesananScreen(pesanan: pesanan)),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: primaryGreen,
                  side: BorderSide(color: ctaGreen.withOpacity(0.6)),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                child: const Text("Lihat Detail",
                    style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ✅ TAMBAHAN: widget placeholder foto
  Widget _fotoPlaceholder() {
    return Container(
      width: 62,
      height: 62,
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: const Color(0xFFF0F3EC)),
      child: Icon(Icons.shopping_bag_outlined, color: ctaGreen, size: 28),
    );
  }

  Widget _badgeStatus(StatusPesanan status) {
    Color warna;
    switch (status) {
      case StatusPesanan.selesai:
        warna = ctaGreen;
        break;
      case StatusPesanan.dikirim:
        warna = ctaGreen;
        break;
      case StatusPesanan.diproses:
        warna = Colors.orange;
        break;
      default:
        warna = Colors.grey;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
          color: warna.withOpacity(0.12),
          borderRadius: BorderRadius.circular(30)),
      child: Text(
        status.label,
        style:
            TextStyle(color: warna, fontSize: 11, fontWeight: FontWeight.bold),
      ),
    );
  }

  String _formatTanggal(DateTime dt) {
    final bulan = [
      '',
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des'
    ];
    return "${dt.day} ${bulan[dt.month]} ${dt.year} • "
        "${dt.hour.toString().padLeft(2, '0')}:"
        "${dt.minute.toString().padLeft(2, '0')} WIB";
  }

  String _formatHarga(int harga) {
    return harga.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (m) => '${m[1]}.',
        );
  }
}

// =====================================================
// HALAMAN DETAIL PESANAN + TRACKING
// =====================================================

class DetailPesananScreen extends StatelessWidget {
  final RiwayatPesanan pesanan;
  const DetailPesananScreen({super.key, required this.pesanan});

  final Color primaryGreen = const Color(0xFF1A4229);
  final Color ctaGreen = const Color(0xFF69A939);

  static const List<StatusPesanan> _urutanStatus = [
    StatusPesanan.menungguKonfirmasi,
    StatusPesanan.dikonfirmasi,
    StatusPesanan.diproses,
    StatusPesanan.dikirim,
    StatusPesanan.selesai,
  ];

  @override
  Widget build(BuildContext context) {
    final indeksStatus = _urutanStatus.indexOf(pesanan.statusSaatIni);

    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F2),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(56),
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF1A4229), Color(0xFF2A5C3F), Color(0xFF3A7A52)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            iconTheme: const IconThemeData(color: Colors.white),
            title: const Text(
              "Detail Pesanan",
              style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 17),
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _kartuTracking(indeksStatus),
            const SizedBox(height: 18),
            _kartuInfo("Informasi Pesanan", [
              _barisInfo("Kode Pesanan", pesanan.kodePesanan, isBold: true),
              _barisInfo("Waktu Pemesanan", _formatTanggal(pesanan.waktuPesan)),
              _barisInfo("Metode Pengiriman",
                  pesanan.isAntarKeRumah ? "Antar ke Rumah" : "Ambil di Toko"),
              _barisInfo("Metode Pembayaran", pesanan.metodePembayaran),
            ]),
            _kartuInfo("Rincian Produk", [
              ...pesanan.items.map(
                (item) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      // ✅ PERBAIKAN: tampilkan foto produk di detail
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: item.fotoProduk != null &&
                                item.fotoProduk!.isNotEmpty
                            ? Image.network(
                                item.fotoProduk!,
                                width: 48,
                                height: 48,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) =>
                                    _fotoPlaceholderKecil(),
                              )
                            : _fotoPlaceholderKecil(),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(item.namaProduk,
                            style: TextStyle(
                                color: primaryGreen,
                                fontWeight: FontWeight.w600)),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text("${item.jumlah}x",
                              style: TextStyle(
                                  fontSize: 12, color: Colors.grey[500])),
                          const SizedBox(height: 2),
                          Text(
                            "Rp ${_formatHarga(item.hargaProduk * item.jumlah)}",
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: primaryGreen),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ]),
            if (pesanan.isAntarKeRumah)
              _kartuInfo("Alamat Pengiriman", [
                Row(
                  children: [
                    Icon(Icons.location_on_outlined, size: 18, color: ctaGreen),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(pesanan.alamatPengiriman,
                          style:
                              TextStyle(color: Colors.grey[600], height: 1.5)),
                    ),
                  ],
                )
              ]),
            _kartuInfo("Ringkasan Pembayaran", [
              ...pesanan.items.map(
                (item) => _barisInfo(
                  "${item.jumlah}x ${item.namaProduk}",
                  "Rp ${_formatHarga(item.hargaProduk * item.jumlah)}",
                ),
              ),
              Divider(color: Colors.grey.shade300),
              _barisInfo(
                "Total Pembayaran",
                "Rp ${_formatHarga(pesanan.totalHarga)}",
                isBold: true,
                warna: ctaGreen,
              ),
            ]),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // ✅ TAMBAHAN: placeholder foto untuk kartu history
  Widget _fotoPlaceholderKecil() {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
          color: const Color(0xFFF0F3EC),
          borderRadius: BorderRadius.circular(14)),
      child: Icon(Icons.eco, color: ctaGreen, size: 24),
    );
  }

  Widget _kartuTracking(int indeksStatus) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 10,
              offset: const Offset(0, 4))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Pelacakan Pesanan",
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: primaryGreen)),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                    color: ctaGreen.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(30)),
                child: Text(
                  pesanan.statusSaatIni.label,
                  style: TextStyle(
                      color: primaryGreen,
                      fontWeight: FontWeight.bold,
                      fontSize: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          ...List.generate(_urutanStatus.length, (index) {
            final bool sudahLewat = index <= indeksStatus;
            final bool isSaatIni = index == indeksStatus;
            final bool isLast = index == _urutanStatus.length - 1;

            return IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 36,
                    child: Column(
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: sudahLewat ? ctaGreen : Colors.grey[200],
                            border: isSaatIni
                                ? Border.all(color: ctaGreen, width: 2)
                                : null,
                          ),
                          child: Icon(
                            sudahLewat ? Icons.check : Icons.circle,
                            size: 14,
                            color: sudahLewat ? Colors.white : Colors.grey[400],
                          ),
                        ),
                        if (!isLast)
                          Expanded(
                            child: Container(
                              width: 2,
                              color: sudahLewat && index < indeksStatus
                                  ? ctaGreen
                                  : Colors.grey[300],
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(bottom: isLast ? 0 : 22, top: 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _urutanStatus[index].label,
                            style: TextStyle(
                                fontWeight: isSaatIni
                                    ? FontWeight.bold
                                    : FontWeight.w500,
                                color: sudahLewat ? primaryGreen : Colors.grey),
                          ),
                          if (isSaatIni) ...[
                            const SizedBox(height: 4),
                            Text(
                              _urutanStatus[index].deskripsi,
                              style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 12,
                                  height: 1.4),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _kartuInfo(String judul, List<Widget> isi) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 10,
              offset: const Offset(0, 4))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 4,
                height: 18,
                decoration: BoxDecoration(
                    color: ctaGreen, borderRadius: BorderRadius.circular(20)),
              ),
              const SizedBox(width: 8),
              Text(judul,
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: primaryGreen)),
            ],
          ),
          const SizedBox(height: 10),
          Divider(color: Colors.grey.shade200),
          ...isi,
        ],
      ),
    );
  }

  Widget _barisInfo(String label, String nilai,
      {bool isBold = false, Color? warna}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey[600])),
          Flexible(
            child: Text(
              nilai,
              textAlign: TextAlign.end,
              style: TextStyle(
                  fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
                  color: warna ?? primaryGreen),
            ),
          ),
        ],
      ),
    );
  }

  String _formatTanggal(DateTime dt) {
    final bulan = [
      '',
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember'
    ];
    return "${dt.day} ${bulan[dt.month]} ${dt.year}, "
        "${dt.hour.toString().padLeft(2, '0')}:"
        "${dt.minute.toString().padLeft(2, '0')} WIB";
  }

  String _formatHarga(int harga) {
    return harga.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (m) => '${m[1]}.',
        );
  }
}
