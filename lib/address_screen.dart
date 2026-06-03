import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'user_session.dart';

class AddressScreen extends StatefulWidget {
  const AddressScreen({super.key});

  @override
  State<AddressScreen> createState() => _AddressScreenState();
}

class _AddressScreenState extends State<AddressScreen> {
  final Color primaryGreen = const Color(0xFF1A4229);
  final Color ctaGreen = const Color(0xFF69A939);
  final SesiPengguna _sesi = SesiPengguna();

  // Membuka bottom sheet untuk tambah atau edit alamat.
  // Jika [alamatDiubah] dan [indeks] diisi, berarti mode edit.
  // Jika kosong, berarti mode tambah alamat baru.
  void _bukaTambahAlamat({AlamatModel? alamatDiubah, int? indeks}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _FormAlamat(
        primaryGreen: primaryGreen,
        ctaGreen: ctaGreen,
        alamatAwal: alamatDiubah,
        onSimpan: (AlamatModel alamatBaru) {
          setState(() {
            if (indeks != null) {
              // Mode edit: ganti alamat lama di indeks yang sama
              _sesi.daftarAlamat[indeks] = alamatBaru;
            } else {
              // Mode tambah: jika belum ada alamat, jadikan yang baru sebagai utama
              if (_sesi.daftarAlamat.isEmpty) {
                alamatBaru.isUtama = true;
              }
              _sesi.daftarAlamat.add(alamatBaru);
            }
          });
          Navigator.pop(context);
          ScaffoldMessenger.of(context)
            ..clearSnackBars()
            ..showSnackBar(SnackBar(
              content: Text(indeks != null
                  ? 'Alamat berhasil diperbarui'
                  : 'Alamat berhasil ditambahkan'),
              backgroundColor: ctaGreen,
            ));
        },
      ),
    );
  }

  // Menampilkan dialog konfirmasi sebelum menghapus alamat pada [indeks] tertentu.
  // Setelah dihapus, jika tidak ada alamat utama tersisa, alamat pertama dijadikan utama.
  void _hapusAlamat(int indeks) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Hapus Alamat',
          style: TextStyle(color: primaryGreen, fontWeight: FontWeight.bold),
        ),
        content: const Text('Apakah Anda yakin ingin menghapus alamat ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Batal', style: TextStyle(color: Colors.grey[600])),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              elevation: 0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () {
              setState(() {
                _sesi.daftarAlamat.removeAt(indeks);
                // Pastikan selalu ada satu alamat utama jika daftar tidak kosong
                if (_sesi.daftarAlamat.isNotEmpty &&
                    !_sesi.daftarAlamat.any((a) => a.isUtama)) {
                  _sesi.daftarAlamat.first.isUtama = true;
                }
              });
              Navigator.pop(ctx);
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // Mengatur alamat pada [indeks] sebagai alamat utama.
  // Semua alamat lain akan di-reset isUtama-nya menjadi false terlebih dahulu.
  void _aturSebagaiUtama(int indeks) {
    setState(() {
      for (var a in _sesi.daftarAlamat) {
        a.isUtama = false;
      }
      _sesi.daftarAlamat[indeks].isUtama = true;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Alamat utama berhasil diubah'),
        backgroundColor: ctaGreen,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final daftarAlamat = _sesi.daftarAlamat;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F2),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(56),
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
          ),
          child: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            iconTheme: const IconThemeData(color: Colors.white),
            title: const Text(
              'Alamat Saya',
              style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 17),
            ),
          ),
        ),
      ),
      body: daftarAlamat.isEmpty
          ? _tampilKosong()
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 4,
                        height: 18,
                        decoration: BoxDecoration(
                          color: ctaGreen,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Daftar Alamat',
                        style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: primaryGreen),
                      ),
                      const Spacer(),
                      Text(
                        '${daftarAlamat.length} alamat',
                        style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  ...List.generate(
                    daftarAlamat.length,
                    (index) => _kartuAlamat(daftarAlamat[index], index),
                  ),
                  const SizedBox(height: 12),
                  _infoBox(
                    Icons.local_shipping_outlined,
                    'Pengiriman Cepat',
                    'Pastikan alamat lengkap untuk kurir kami.',
                  ),
                  const SizedBox(height: 10),
                  _infoBox(
                    Icons.shield_outlined,
                    'Data Terlindung',
                    'Alamat Anda disimpan dengan enkripsi aman.',
                  ),
                ],
              ),
            ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 12,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: ctaGreen,
            minimumSize: const Size(double.infinity, 50),
            elevation: 0,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          onPressed: () => _bukaTambahAlamat(),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.25),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.add, color: Colors.white, size: 18),
              ),
              const SizedBox(width: 8),
              const Text(
                'Tambah Alamat Baru',
                style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Tampilan kosong saat belum ada alamat yang tersimpan.
  // Menyertakan tombol shortcut untuk langsung membuka form tambah alamat.
  Widget _tampilKosong() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: ctaGreen.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.location_off_outlined,
                  size: 48, color: ctaGreen.withOpacity(0.5)),
            ),
            const SizedBox(height: 20),
            Text(
              'Belum Ada Alamat',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: primaryGreen),
            ),
            const SizedBox(height: 8),
            Text(
              'Tambahkan alamat pengiriman agar proses pesanan lebih mudah.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[500], fontSize: 13),
            ),
            const SizedBox(height: 30),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: ctaGreen,
                elevation: 0,
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: () => _bukaTambahAlamat(),
              icon: const Icon(Icons.add_location_alt, color: Colors.white),
              label: const Text('Tambah Alamat Sekarang',
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  // Menampilkan kartu untuk satu entri [alamat] pada posisi [indeks].
  // Kartu berisi info penerima, telepon, dan alamat lengkap,
  // serta tombol aksi: Ubah, Hapus, dan Jadikan Utama (jika belum utama).
  Widget _kartuAlamat(AlamatModel alamat, int indeks) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color:
              alamat.isUtama ? ctaGreen.withOpacity(0.4) : Colors.transparent,
          width: alamat.isUtama ? 1.5 : 0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: ctaGreen.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.home_outlined, color: ctaGreen, size: 20),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    alamat.tag,
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: primaryGreen),
                  ),
                ),
                if (alamat.isUtama)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(
                      color: ctaGreen,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      'UTAMA',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Icon(Icons.person_outline, size: 14, color: Colors.grey[400]),
                  const SizedBox(width: 6),
                  Text(
                    alamat.namaPenerima,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                ]),
                const SizedBox(height: 3),
                Row(children: [
                  Icon(Icons.phone_outlined, size: 14, color: Colors.grey[400]),
                  const SizedBox(width: 6),
                  Text(
                    alamat.noTelp,
                    style: TextStyle(color: Colors.grey[500], fontSize: 12),
                  ),
                ]),
                const SizedBox(height: 6),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.location_on_outlined,
                        size: 14, color: Colors.grey[400]),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '${alamat.alamatLengkap}, ${alamat.kota} ${alamat.kodePos}',
                        style: TextStyle(color: Colors.grey[500], fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFFF7F7F2),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(18),
                bottomRight: Radius.circular(18),
              ),
            ),
            child: Row(
              children: [
                _aksiBtn(
                  'Ubah',
                  Icons.edit_outlined,
                  ctaGreen,
                  () => _bukaTambahAlamat(alamatDiubah: alamat, indeks: indeks),
                ),
                _dividerV(),
                _aksiBtn(
                  'Hapus',
                  Icons.delete_outline,
                  Colors.red,
                  () => _hapusAlamat(indeks),
                ),
                if (!alamat.isUtama) ...[
                  _dividerV(),
                  _aksiBtn(
                    'Jadikan Utama',
                    Icons.star_outline_rounded,
                    primaryGreen,
                    () => _aturSebagaiUtama(indeks),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Tombol aksi kecil di bawah kartu alamat (Ubah / Hapus / Jadikan Utama).
  // [label] teks tombol, [ikon] ikon kiri, [warna] warna teks & ikon, [onTap] callback.
  Widget _aksiBtn(
      String label, IconData ikon, Color warna, VoidCallback onTap) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(ikon, size: 14, color: warna),
              const SizedBox(width: 4),
              Text(label,
                  style: TextStyle(
                      color: warna, fontSize: 12, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }

  // Garis pemisah vertikal tipis antar tombol aksi di bawah kartu.
  Widget _dividerV() => Container(
        width: 0.5,
        height: 28,
        color: Colors.grey[200],
      );

  // Kotak informasi kecil di bagian bawah daftar alamat.
  // Menampilkan [ikon], [judul], dan [subjudul] dalam satu baris.
  Widget _infoBox(IconData ikon, String judul, String subjudul) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: ctaGreen.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(ikon, color: ctaGreen, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(judul,
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: primaryGreen,
                        fontSize: 13)),
                const SizedBox(height: 2),
                Text(subjudul,
                    style: TextStyle(fontSize: 11, color: Colors.grey[500])),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ==========================================
// Form Tambah/Edit Alamat (Bottom Sheet)
// ==========================================
class _FormAlamat extends StatefulWidget {
  final Color primaryGreen;
  final Color ctaGreen;
  final AlamatModel? alamatAwal;
  final Function(AlamatModel) onSimpan;

  const _FormAlamat({
    required this.primaryGreen,
    required this.ctaGreen,
    required this.onSimpan,
    this.alamatAwal,
  });

  @override
  State<_FormAlamat> createState() => _FormAlamatState();
}

class _FormAlamatState extends State<_FormAlamat> {
  final _formKey = GlobalKey<FormState>();
  final _tagController = TextEditingController();
  final _namaController = TextEditingController();
  final _telpController = TextEditingController();
  final _alamatController = TextEditingController();
  final _kotaController = TextEditingController();
  final _kodePosController = TextEditingController();
  bool _sedangDeteksiLokasi = false;

  // Inisialisasi controller dengan data alamat yang ada (mode edit),
  // atau dengan data sesi pengguna saat ini (mode tambah baru).
  @override
  void initState() {
    super.initState();
    if (widget.alamatAwal != null) {
      _tagController.text = widget.alamatAwal!.tag;
      _namaController.text = widget.alamatAwal!.namaPenerima;
      _telpController.text = widget.alamatAwal!.noTelp;
      _alamatController.text = widget.alamatAwal!.alamatLengkap;
      _kotaController.text = widget.alamatAwal!.kota;
      _kodePosController.text = widget.alamatAwal!.kodePos;
    } else {
      final sesi = SesiPengguna();
      _namaController.text = sesi.username;
      _telpController.text = sesi.noHp;
    }
  }

  // Memastikan semua controller dibuang dari memori saat widget dihapus
  // untuk menghindari memory leak.
  @override
  void dispose() {
    _tagController.dispose();
    _namaController.dispose();
    _telpController.dispose();
    _alamatController.dispose();
    _kotaController.dispose();
    _kodePosController.dispose();
    super.dispose();
  }

  // Mengambil lokasi GPS pengguna dan mengubahnya menjadi teks alamat
  // menggunakan reverse geocoding. Mendukung platform web dan non-web.
  // Hasil lokasi otomatis mengisi field alamat, kota, dan kode pos.
  Future<void> _ambilLokasiGPS() async {
    setState(() => _sedangDeteksiLokasi = true);

    try {
      // Cek apakah layanan lokasi (GPS) aktif di perangkat
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (mounted) {
          ScaffoldMessenger.of(context)
            ..clearSnackBars()
            ..showSnackBar(const SnackBar(
              content: Text('Aktifkan layanan lokasi (GPS) terlebih dahulu'),
              backgroundColor: Colors.orange,
            ));
        }
        setState(() => _sedangDeteksiLokasi = false);
        return;
      }

      // Cek dan minta izin lokasi jika belum diberikan
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        if (mounted) {
          ScaffoldMessenger.of(context)
            ..clearSnackBars()
            ..showSnackBar(const SnackBar(
              content: Text('Izin lokasi ditolak. Aktifkan di pengaturan.'),
              backgroundColor: Colors.red,
            ));
        }
        setState(() => _sedangDeteksiLokasi = false);
        return;
      }

      // Ambil posisi: di web langsung getCurrentPosition,
      // di non-web coba getLastKnownPosition dulu sebagai cache cepat,
      // lalu fallback ke getCurrentPosition jika hasilnya null.
      // Menggunakan 'final Position' (non-nullable) agar Dart analyzer
      // tidak memberi warning dead-code pada pengecekan null setelahnya.
      final Position position;
      if (kIsWeb) {
        position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.medium,
          timeLimit: const Duration(seconds: 10),
        );
      } else {
        position = await Geolocator.getLastKnownPosition() ??
            await Geolocator.getCurrentPosition(
              desiredAccuracy: LocationAccuracy.medium,
              timeLimit: const Duration(seconds: 10),
            );
      }

      // Lakukan reverse geocoding untuk mengubah koordinat menjadi teks alamat.
      // Jika gagal atau timeout, placemarks akan kosong dan fallback ke koordinat mentah.
      List<Placemark> placemarks = [];
      try {
        placemarks = await placemarkFromCoordinates(
          position.latitude,
          position.longitude,
        ).timeout(const Duration(seconds: 15), onTimeout: () => []);
      } catch (_) {
        // Gagal geocoding — lanjut ke fallback koordinat mentah di bawah
      }

      if (!mounted) return;

      if (placemarks.isNotEmpty) {
        final p = placemarks.first;

        final street = p.street ?? '';
        final subLocality = p.subLocality ?? '';
        final locality = p.locality ?? '';
        final subAdmin = p.subAdministrativeArea ?? '';
        final admin = p.administrativeArea ?? '';
        final postal = p.postalCode ?? '';

        // Gabungkan komponen alamat yang tidak kosong menjadi satu string
        final bagianAlamat =
            [street, subLocality, locality].where((s) => s.isNotEmpty).toList();

        // Jika tidak ada komponen alamat, gunakan koordinat mentah sebagai fallback
        final alamatLengkap = bagianAlamat.isNotEmpty
            ? bagianAlamat.join(', ')
            : '${position.latitude.toStringAsFixed(6)}, ${position.longitude.toStringAsFixed(6)}';

        // Pilih nama kota dari komponen yang tersedia, default ke 'Bondowoso'
        final kota = [subAdmin, locality, admin]
            .firstWhere((s) => s.isNotEmpty, orElse: () => 'Bondowoso');

        setState(() {
          _alamatController.text = alamatLengkap;
          _kotaController.text = kota;
          if (postal.isNotEmpty) _kodePosController.text = postal;
        });

        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(const SnackBar(
            content: Text('Lokasi berhasil dideteksi!'),
            backgroundColor: Color(0xFF69A939),
          ));
      } else {
        // Geocoding gagal: isi field dengan koordinat mentah dan beri pesan ke pengguna
        setState(() {
          _alamatController.text =
              '${position.latitude.toStringAsFixed(6)}, ${position.longitude.toStringAsFixed(6)}';
          _kotaController.text = 'Bondowoso';
        });
        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(const SnackBar(
            content: Text(
                'Koordinat terdeteksi. Alamat teks tidak tersedia, silakan isi manual.'),
            backgroundColor: Colors.orange,
            duration: Duration(seconds: 4),
          ));
      }
    } on TimeoutException {
      // GPS tidak merespons dalam batas waktu yang ditentukan
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(const SnackBar(
            content: Text('Lokasi terlalu lama dideteksi. Pastikan GPS aktif.'),
            backgroundColor: Colors.orange,
          ));
      }
    } catch (e) {
      // Error tak terduga saat proses deteksi lokasi
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(SnackBar(
            content: Text('Gagal mendeteksi lokasi: ${e.toString()}'),
            backgroundColor: Colors.red,
          ));
      }
    } finally {
      // Selalu matikan indikator loading, baik berhasil maupun gagal
      if (mounted) setState(() => _sedangDeteksiLokasi = false);
    }
  }

  // Memvalidasi semua field form, lalu membuat objek [AlamatModel] baru
  // dan meneruskannya ke callback [onSimpan] dari parent widget.
  void _simpan() {
    if (_formKey.currentState!.validate()) {
      final alamatBaru = AlamatModel(
        tag: _tagController.text.trim(),
        namaPenerima: _namaController.text.trim(),
        noTelp: _telpController.text.trim(),
        alamatLengkap: _alamatController.text.trim(),
        kota: _kotaController.text.trim(),
        kodePos: _kodePosController.text.trim(),
        isUtama: widget.alamatAwal?.isUtama ?? false,
      );
      widget.onSimpan(alamatBaru);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.alamatAwal != null;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 18),
                  decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(10)),
                ),
              ),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: widget.ctaGreen.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      isEdit
                          ? Icons.edit_location_alt_outlined
                          : Icons.add_location_alt_outlined,
                      color: widget.ctaGreen,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    isEdit ? 'Ubah Alamat' : 'Tambah Alamat Baru',
                    style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: widget.primaryGreen),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _inputField('Label Alamat', 'Contoh: Rumah, Kantor',
                  _tagController, Icons.label_outline),
              _inputField('Nama Penerima', 'Nama lengkap penerima',
                  _namaController, Icons.person_outline),
              _inputField('Nomor Telepon', '08xxxxxxxxxx', _telpController,
                  Icons.phone_outlined,
                  tipeInput: TextInputType.phone),
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: widget.ctaGreen, width: 1.5),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      backgroundColor: widget.ctaGreen.withOpacity(0.05),
                    ),
                    onPressed: _sedangDeteksiLokasi ? null : _ambilLokasiGPS,
                    icon: _sedangDeteksiLokasi
                        ? SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: widget.ctaGreen,
                            ),
                          )
                        : Icon(Icons.my_location_rounded,
                            color: widget.ctaGreen, size: 20),
                    label: Text(
                      _sedangDeteksiLokasi
                          ? 'Mendeteksi lokasi...'
                          : 'Gunakan Lokasi Saat Ini',
                      style: TextStyle(
                        color: widget.ctaGreen,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              ),
              _inputField(
                'Alamat Lengkap',
                'Nama jalan, nomor rumah, RT/RW, kelurahan',
                _alamatController,
                Icons.location_on_outlined,
                barisMax: 3,
              ),
              _inputField('Kota / Kabupaten', 'Contoh: Jember', _kotaController,
                  Icons.location_city_outlined),
              _inputField('Kode Pos', 'Contoh: 68416', _kodePosController,
                  Icons.pin_drop_outlined,
                  tipeInput: TextInputType.number),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: widget.ctaGreen,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: _simpan,
                  child: Text(
                    isEdit ? 'Simpan Perubahan' : 'Simpan Alamat',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Widget input field yang seragam dipakai di seluruh form.
  // [label] teks label, [petunjuk] placeholder, [controller] controller teks,
  // [ikon] ikon prefix, [tipeInput] jenis keyboard, [barisMax] jumlah baris (default 1).
  Widget _inputField(
    String label,
    String petunjuk,
    TextEditingController controller,
    IconData ikon, {
    TextInputType tipeInput = TextInputType.text,
    int barisMax = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        keyboardType: tipeInput,
        maxLines: barisMax,
        style:
            TextStyle(color: widget.primaryGreen, fontWeight: FontWeight.w500),
        decoration: InputDecoration(
          labelText: label,
          hintText: petunjuk,
          labelStyle: TextStyle(color: Colors.grey[500], fontSize: 13),
          prefixIcon: Icon(ikon, color: widget.ctaGreen, size: 20),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey[200]!),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: widget.ctaGreen, width: 1.5),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.red, width: 1),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.red, width: 1.5),
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          filled: true,
          fillColor: const Color(0xFFF7F7F2),
        ),
        validator: (value) =>
            value == null || value.isEmpty ? 'Wajib diisi' : null,
      ),
    );
  }
}
