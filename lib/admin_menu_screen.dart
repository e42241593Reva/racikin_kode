import 'package:flutter/material.dart';
import 'menu_service.dart';

// Halaman admin untuk mengelola seluruh daftar menu (lihat, tambah, edit, hapus).
// Menggunakan StatelessWidget karena data diambil via StreamBuilder secara reaktif.
class AdminMenuScreen extends StatelessWidget {
  const AdminMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final Color primaryGreen = const Color(0xFF1A5319);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text('Kelola Menu', style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      // FAB untuk navigasi ke FormMenuScreen dalam mode tambah baru
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: primaryGreen,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Tambah Menu', style: TextStyle(color: Colors.white)),
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const FormMenuScreen()),
        ),
      ),
      // StreamBuilder merender ulang otomatis setiap kali data menu di Firestore berubah
      body: StreamBuilder<List<Produk>>(
        stream: MenuService.streamSemuaMenu(),
        builder: (context, snapshot) {
          // Tampilkan loading indicator saat data pertama kali dimuat
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          // Tampilkan pesan error jika stream mengembalikan kesalahan
          if (snapshot.hasError) {
            return Center(
                child: Text('Error: ${snapshot.error}',
                    style: const TextStyle(color: Colors.red)));
          }

          final daftarMenu = snapshot.data ?? [];

          // Tampilkan ilustrasi kosong jika belum ada menu sama sekali
          if (daftarMenu.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.restaurant_menu,
                      size: 60, color: Colors.grey[400]),
                  const SizedBox(height: 12),
                  Text('Belum ada menu.',
                      style: TextStyle(color: Colors.grey[600])),
                  const SizedBox(height: 8),
                  Text('Tekan tombol + untuk menambah menu baru.',
                      style: TextStyle(color: Colors.grey[400])),
                ],
              ),
            );
          }

          // Render setiap produk sebagai kartu admin dengan tombol edit & hapus
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
            itemCount: daftarMenu.length,
            itemBuilder: (context, index) {
              final produk = daftarMenu[index];
              return _kartuAdminMenu(context, produk, primaryGreen);
            },
          );
        },
      ),
    );
  }

  // Membangun kartu satu baris untuk setiap [produk] di daftar admin.
  // Menampilkan foto, nama, kategori, harga, serta tombol edit dan hapus.
  Widget _kartuAdminMenu(
      BuildContext context, Produk produk, Color primaryGreen) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          // Foto produk: tampilkan dari URL jika ada, fallback ke ikon gambar
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: produk.fotoProduk != null && produk.fotoProduk!.isNotEmpty
                ? Image.network(
                    produk.fotoProduk!,
                    width: 65,
                    height: 65,
                    fit: BoxFit.cover,
                    // Fallback jika URL gambar gagal dimuat
                    errorBuilder: (_, __, ___) => Container(
                      width: 65,
                      height: 65,
                      color: Colors.grey[100],
                      child: Icon(Icons.image, color: Colors.grey[400]),
                    ),
                  )
                : Container(
                    width: 65,
                    height: 65,
                    color: Colors.grey[100],
                    child: Icon(Icons.image, color: Colors.grey[400]),
                  ),
          ),
          const SizedBox(width: 12),

          // Info produk: nama, kategori (badge), dan harga
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(produk.nama,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 14),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis),
                const SizedBox(height: 4),
                Row(children: [
                  // Badge kategori dengan warna latar primaryGreen transparan
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                        color: primaryGreen.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4)),
                    child: Text(produk.kategori,
                        style: TextStyle(
                            color: primaryGreen,
                            fontSize: 11,
                            fontWeight: FontWeight.w600)),
                  ),
                  const SizedBox(width: 8),
                  Text('Rp ${_fmt(produk.harga)}',
                      style: TextStyle(
                          color: primaryGreen, fontWeight: FontWeight.bold)),
                ]),
              ],
            ),
          ),

          // Tombol Edit & Hapus di sisi kanan kartu
          Column(
            children: [
              // Edit: navigasi ke FormMenuScreen dengan data produk yang dipilih
              IconButton(
                icon: const Icon(Icons.edit_outlined, color: Colors.blue),
                tooltip: 'Edit',
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => FormMenuScreen(produkDiEdit: produk)),
                ),
              ),
              // Hapus: tampilkan dialog konfirmasi sebelum menghapus
              IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                tooltip: 'Hapus',
                onPressed: () =>
                    _konfirmasiHapus(context, produk, primaryGreen),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Menampilkan dialog konfirmasi sebelum menghapus [produk] dari Firestore.
  // Penghapusan hanya dieksekusi setelah pengguna menekan tombol 'Hapus'.
  void _konfirmasiHapus(
      BuildContext context, Produk produk, Color primaryGreen) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Menu'),
        content: Text('Apakah Anda yakin ingin menghapus "${produk.nama}"?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(ctx);
              // Panggil service untuk hapus dokumen di Firestore berdasarkan ID
              await MenuService.hapusMenu(produk.id);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Menu berhasil dihapus'),
                    backgroundColor: Colors.red),
              );
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // Memformat angka harga menjadi format ribuan dengan titik sebagai pemisah.
  // Contoh: 25000 → '25.000', 1500000 → '1.500.000'
  String _fmt(int harga) => harga.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.');
}

// =====================================================
// FORM TAMBAH / EDIT MENU
// =====================================================

// Form modal untuk menambah menu baru atau mengedit menu yang sudah ada.
// Jika [produkDiEdit] diisi, form berjalan dalam mode edit (pre-filled).
class FormMenuScreen extends StatefulWidget {
  final Produk? produkDiEdit;

  const FormMenuScreen({super.key, this.produkDiEdit});

  @override
  State<FormMenuScreen> createState() => _FormMenuScreenState();
}

class _FormMenuScreenState extends State<FormMenuScreen> {
  final _formKey = GlobalKey<FormState>();
  final Color primaryGreen = const Color(0xFF1A5319);
  bool _sedangSimpan =
      false; // Flag untuk mencegah double-submit saat proses simpan berlangsung

  // Controllers untuk field teks utama
  final _namaCtrl = TextEditingController();
  final _hargaCtrl = TextEditingController();
  final _porsiCtrl = TextEditingController();
  final _deskripsiCtrl = TextEditingController();
  final _fotoCtrl = TextEditingController();

  String _kategoriDipilih = 'Tumis'; // Nilai default dropdown kategori
  final List<String> _daftarKategori = ['Berkuah', 'Tumis', 'Goreng', 'Bundle'];

  // List controller dinamis untuk bahan & bumbu — bisa ditambah/hapus oleh user
  final List<TextEditingController> _bahanCtrl = [];
  final List<TextEditingController> _bumbuCtrl = [];

  // Getter untuk membedakan mode tambah vs edit tanpa perlu variabel terpisah
  bool get _isEdit => widget.produkDiEdit != null;

  // Mengisi semua controller dengan data produk jika mode edit,
  // atau memastikan minimal 1 field bahan & bumbu tersedia di mode tambah.
  @override
  void initState() {
    super.initState();
    if (_isEdit) {
      final p = widget.produkDiEdit!;
      _namaCtrl.text = p.nama;
      _hargaCtrl.text = p.harga.toString();
      _porsiCtrl.text = p.porsi;
      _deskripsiCtrl.text = p.deskripsi;
      _fotoCtrl.text = p.fotoProduk ?? '';
      _kategoriDipilih = p.kategori;

      // Pre-fill list bahan & bumbu dari data produk yang diedit
      for (var b in p.bahan) {
        _bahanCtrl.add(TextEditingController(text: b));
      }
      for (var b in p.bumbu) {
        _bumbuCtrl.add(TextEditingController(text: b));
      }
    }

    // Pastikan minimal 1 field kosong tersedia agar form tidak tampil blank
    if (_bahanCtrl.isEmpty) _bahanCtrl.add(TextEditingController());
    if (_bumbuCtrl.isEmpty) _bumbuCtrl.add(TextEditingController());
  }

  // Membuang semua controller dari memori saat widget dihancurkan
  // untuk mencegah memory leak, termasuk list controller dinamis.
  @override
  void dispose() {
    _namaCtrl.dispose();
    _hargaCtrl.dispose();
    _porsiCtrl.dispose();
    _deskripsiCtrl.dispose();
    _fotoCtrl.dispose();
    for (var c in _bahanCtrl) c.dispose();
    for (var c in _bumbuCtrl) c.dispose();
    super.dispose();
  }

  // Memvalidasi form, membangun objek Produk dari input,
  // lalu memanggil MenuService untuk tambah atau edit ke Firestore.
  // Menggunakan flag [_sedangSimpan] untuk menonaktifkan tombol selama proses berlangsung.
  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _sedangSimpan = true);

    final produkBaru = Produk(
      // Mode edit: gunakan ID lama; mode tambah: biarkan kosong, Firestore akan generate
      id: _isEdit ? widget.produkDiEdit!.id : '',
      nama: _namaCtrl.text.trim(),
      harga: int.tryParse(_hargaCtrl.text.trim()) ?? 0,
      kategori: _kategoriDipilih,
      // Fallback ke '2-3 Orang' jika field porsi dikosongkan
      porsi:
          _porsiCtrl.text.trim().isEmpty ? '2-3 Orang' : _porsiCtrl.text.trim(),
      deskripsi: _deskripsiCtrl.text.trim(),
      // Filter list kosong agar tidak tersimpan sebagai string kosong
      bahan: _bahanCtrl
          .map((c) => c.text.trim())
          .where((s) => s.isNotEmpty)
          .toList(),
      bumbu: _bumbuCtrl
          .map((c) => c.text.trim())
          .where((s) => s.isNotEmpty)
          .toList(),
      // Simpan null jika URL foto dikosongkan
      fotoProduk: _fotoCtrl.text.trim().isEmpty ? null : _fotoCtrl.text.trim(),
    );

    try {
      if (_isEdit) {
        await MenuService.editMenu(widget.produkDiEdit!.id, produkBaru);
      } else {
        await MenuService.tambahMenu(produkBaru);
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(_isEdit
              ? 'Menu berhasil diperbarui!'
              : 'Menu berhasil ditambahkan!'),
          backgroundColor: primaryGreen,
        ));
      }
    } catch (e) {
      // Reset flag jika gagal agar tombol bisa ditekan kembali
      setState(() => _sedangSimpan = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Gagal menyimpan: $e'),
        backgroundColor: Colors.red,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Menu' : 'Tambah Menu Baru',
            style: const TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        actions: [
          // Tombol simpan di AppBar: dinonaktifkan saat proses simpan berlangsung
          TextButton(
            onPressed: _sedangSimpan ? null : _simpan,
            child: _sedangSimpan
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : Text('Simpan',
                    style: TextStyle(
                        color: primaryGreen, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Seksi foto: input URL Cloudinary + preview gambar jika URL terisi
              _kartuSeksi('Foto Menu', [
                TextFormField(
                  controller: _fotoCtrl,
                  decoration: _deko(
                    'URL foto dari Cloudinary',
                    Icons.link,
                    petunjuk: 'https://res.cloudinary.com/...',
                  ),
                ),
                // Preview hanya ditampilkan jika field foto tidak kosong
                if (_fotoCtrl.text.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      _fotoCtrl.text,
                      height: 150,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      // Fallback jika URL tidak valid atau gambar gagal dimuat
                      errorBuilder: (_, __, ___) => Container(
                        height: 60,
                        color: Colors.grey[100],
                        child: const Center(
                            child: Text('URL tidak valid',
                                style: TextStyle(color: Colors.grey))),
                      ),
                    ),
                  ),
                ],
              ]),

              // Seksi informasi dasar: nama, harga, kategori, porsi, deskripsi
              _kartuSeksi('Informasi Menu', [
                TextFormField(
                  controller: _namaCtrl,
                  decoration: _deko('Nama Menu', Icons.restaurant_menu),
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Nama wajib diisi' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _hargaCtrl,
                  keyboardType: TextInputType.number,
                  decoration: _deko('Harga (Rp)', Icons.payments_outlined),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Harga wajib diisi';
                    if (int.tryParse(v) == null) return 'Harga harus angka';
                    return null;
                  },
                ),
                const SizedBox(height: 12),

                // Dropdown kategori: nilai berubah langsung via setState
                DropdownButtonFormField<String>(
                  value: _kategoriDipilih,
                  decoration: _deko('Kategori', Icons.category_outlined),
                  items: _daftarKategori
                      .map((k) => DropdownMenuItem(value: k, child: Text(k)))
                      .toList(),
                  onChanged: (val) => setState(() => _kategoriDipilih = val!),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _porsiCtrl,
                  decoration: _deko('Porsi', Icons.people_outline,
                      petunjuk: '2-3 Orang'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _deskripsiCtrl,
                  maxLines: 3,
                  decoration: _deko('Deskripsi', Icons.description_outlined),
                ),
              ]),

              // Seksi bahan: list dinamis yang bisa ditambah dan dihapus per baris
              _kartuSeksiDinamis(
                judul: 'Bahan Segar',
                controllers: _bahanCtrl,
                petunjuk: 'Contoh: Brokoli - 250g',
                onTambah: () =>
                    setState(() => _bahanCtrl.add(TextEditingController())),
                onHapus: (i) => setState(() => _bahanCtrl.removeAt(i)),
              ),

              // Seksi bumbu: list dinamis serupa dengan seksi bahan di atas
              _kartuSeksiDinamis(
                judul: 'Racikan Bumbu',
                controllers: _bumbuCtrl,
                petunjuk: 'Contoh: Saus Tiram Spesial',
                onTambah: () =>
                    setState(() => _bumbuCtrl.add(TextEditingController())),
                onHapus: (i) => setState(() => _bumbuCtrl.removeAt(i)),
              ),

              const SizedBox(height: 20),
              // Tombol simpan di bawah sebagai alternatif tombol di AppBar
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                      backgroundColor: primaryGreen,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12))),
                  onPressed: _sedangSimpan ? null : _simpan,
                  child: _sedangSimpan
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(_isEdit ? 'Simpan Perubahan' : 'Tambah Menu',
                          style: const TextStyle(
                              color: Colors.white, fontSize: 16)),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // Container kartu putih dengan judul dan daftar widget [isi] di dalamnya.
  // Dipakai untuk mengelompokkan field yang berkaitan (foto, info dasar, dll).
  Widget _kartuSeksi(String judul, List<Widget> isi) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(judul,
              style:
                  const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          const Divider(height: 20),
          ...isi,
        ],
      ),
    );
  }

  // Kartu seksi dengan list field yang jumlahnya bisa berubah secara dinamis.
  // [controllers] list controller per baris, [onTambah] tambah baris baru,
  // [onHapus] hapus baris pada indeks tertentu.
  // Tombol hapus per baris hanya muncul jika jumlah baris lebih dari satu.
  Widget _kartuSeksiDinamis({
    required String judul,
    required List<TextEditingController> controllers,
    required String petunjuk,
    required VoidCallback onTambah,
    required Function(int) onHapus,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(judul,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 15)),
              // Tombol tambah baris di pojok kanan judul
              TextButton.icon(
                onPressed: onTambah,
                icon: Icon(Icons.add, color: primaryGreen, size: 18),
                label: Text('Tambah',
                    style: TextStyle(color: primaryGreen, fontSize: 13)),
              ),
            ],
          ),
          const Divider(height: 16),
          ...List.generate(controllers.length, (i) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: controllers[i],
                      decoration: InputDecoration(
                        hintText: petunjuk,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                  ),
                  // Tombol hapus baris hanya tampil jika ada lebih dari 1 baris
                  if (controllers.length > 1)
                    IconButton(
                      icon: const Icon(Icons.remove_circle_outline,
                          color: Colors.red),
                      onPressed: () => onHapus(i),
                    ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  // Membuat dekorasi input field yang seragam di seluruh form.
  // [label] teks label, [ikon] ikon prefix, [petunjuk] placeholder opsional.
  InputDecoration _deko(String label, IconData ikon, {String? petunjuk}) {
    return InputDecoration(
      labelText: label,
      hintText: petunjuk,
      prefixIcon: Icon(ikon, color: primaryGreen, size: 20),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
    );
  }
}
