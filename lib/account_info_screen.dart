import 'package:flutter/material.dart';
import 'user_session.dart';

class AccountInfoScreen extends StatefulWidget {
  const AccountInfoScreen({super.key});

  @override
  State<AccountInfoScreen> createState() => _AccountInfoScreenState();
}

class _AccountInfoScreenState extends State<AccountInfoScreen> {
  final Color primaryGreen = const Color(0xFF1A4229);
  final Color ctaGreen = const Color(0xFF69A939);

  final SesiPengguna _sesi = SesiPengguna();

  late final TextEditingController _namaController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;

  // Menginisialisasi controller dan langsung memuat data profil
  // dari sesi pengguna yang tersimpan secara asinkron.
  @override
  void initState() {
    super.initState();
    _namaController = TextEditingController();
    _emailController = TextEditingController();
    _phoneController = TextEditingController();
    _muatData();
  }

  // Memuat data profil pengguna dari sesi (SharedPreferences / penyimpanan lokal),
  // lalu mengisi controller dengan nilai terbaru agar form tampil terisi.
  Future<void> _muatData() async {
    await _sesi.muatProfil();
    setState(() {
      _namaController.text = _sesi.username;
      _emailController.text = _sesi.email;
      _phoneController.text = _sesi.noHp;
    });
  }

  // Menyimpan perubahan data profil (nama, email, nomor HP) ke sesi pengguna,
  // lalu menampilkan snackbar konfirmasi dan kembali ke halaman sebelumnya.
  Future<void> _simpanData() async {
    await _sesi.simpanProfil(
      username: _namaController.text.trim(),
      email: _emailController.text.trim(),
      noHp: _phoneController.text.trim(),
    );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: const Text('Data berhasil disimpan!'),
      backgroundColor: ctaGreen,
    ));
    Navigator.pop(context);
  }

  // Membuka dialog ganti kata sandi dengan tiga field:
  // sandi lama, sandi baru, dan konfirmasi sandi baru.
  // Validasi dilakukan sebelum menyimpan — minimal 6 karakter
  // dan konfirmasi harus cocok dengan sandi baru.
  void _dialogGantiSandi() {
    final sandiLamaCtrl = TextEditingController();
    final sandiBaru1Ctrl = TextEditingController();
    final sandiBaru2Ctrl = TextEditingController();
    final formKey = GlobalKey<FormState>();
    bool sembunyiLama = true;
    bool sembunyiBaru1 = true;
    bool sembunyiBaru2 = true;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        // StatefulBuilder dipakai agar toggle show/hide password
        // bisa memanggil setState hanya dalam lingkup dialog ini.
        builder: (ctx, setStateDialog) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: ctaGreen.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(Icons.lock_outline, color: ctaGreen, size: 20),
            ),
            const SizedBox(width: 10),
            const Text('Ganti Kata Sandi', style: TextStyle(fontSize: 17)),
          ]),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Field kata sandi lama — hanya wajib diisi, tanpa syarat panjang
                  _inputSandi(
                    'Kata Sandi Lama',
                    sandiLamaCtrl,
                    sembunyiLama,
                    () => setStateDialog(() => sembunyiLama = !sembunyiLama),
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Wajib diisi' : null,
                  ),
                  const SizedBox(height: 12),
                  // Field kata sandi baru — wajib diisi dan minimal 6 karakter
                  _inputSandi(
                    'Kata Sandi Baru',
                    sandiBaru1Ctrl,
                    sembunyiBaru1,
                    () => setStateDialog(() => sembunyiBaru1 = !sembunyiBaru1),
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Wajib diisi';
                      if (v.length < 6) return 'Minimal 6 karakter';
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  // Field konfirmasi — harus sama persis dengan sandi baru di atas
                  _inputSandi(
                    'Konfirmasi Kata Sandi Baru',
                    sandiBaru2Ctrl,
                    sembunyiBaru2,
                    () => setStateDialog(() => sembunyiBaru2 = !sembunyiBaru2),
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Wajib diisi';
                      if (v != sandiBaru1Ctrl.text)
                        return 'Kata sandi tidak cocok';
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text('Batal', style: TextStyle(color: Colors.grey[600])),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: ctaGreen,
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () {
                // Validasi semua field sebelum menutup dialog dan menampilkan konfirmasi
                if (formKey.currentState!.validate()) {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: const Text('Kata sandi berhasil diubah!'),
                    backgroundColor: ctaGreen,
                  ));
                }
              },
              child:
                  const Text('Simpan', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  // Membuka dialog pengaturan Autentikasi 2 Faktor (2FA).
  // Pengguna dapat mengaktifkan atau menonaktifkan fitur ini lewat Switch.
  // Status disimpan secara lokal dalam dialog menggunakan StatefulBuilder.
  void _dialogAutentikasi2FA() {
    bool aktif = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        // StatefulBuilder memungkinkan Switch di dalam dialog
        // dapat berubah state tanpa merender ulang seluruh halaman.
        builder: (ctx, setStateDialog) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: ctaGreen.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(Icons.security, color: ctaGreen, size: 20),
            ),
            const SizedBox(width: 10),
            const Text('Autentikasi 2 Faktor', style: TextStyle(fontSize: 16)),
          ]),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Menambahkan lapisan keamanan ekstra pada akun Anda.',
                style: TextStyle(color: Colors.grey, fontSize: 13),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Status',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  Row(children: [
                    // Label status berubah warna sesuai kondisi aktif/nonaktif
                    Text(
                      aktif ? 'Aktif' : 'Nonaktif',
                      style: TextStyle(
                        color: aktif ? ctaGreen : Colors.grey,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Switch(
                      value: aktif,
                      activeColor: ctaGreen,
                      onChanged: (val) => setStateDialog(() => aktif = val),
                    ),
                  ]),
                ],
              ),
              const SizedBox(height: 8),
              // Kotak info menjelaskan mekanisme pengiriman kode verifikasi via HP
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: ctaGreen.withOpacity(0.07),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: ctaGreen.withOpacity(0.2)),
                ),
                child: Row(children: [
                  Icon(Icons.info_outline, color: ctaGreen, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Kode verifikasi akan dikirim ke nomor HP Anda setiap kali masuk.',
                      style: TextStyle(color: primaryGreen, fontSize: 12),
                    ),
                  ),
                ]),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text('Tutup', style: TextStyle(color: Colors.grey[600])),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: ctaGreen,
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () {
                // Tutup dialog dan tampilkan snackbar sesuai status yang dipilih
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text(
                      'Autentikasi 2 faktor ${aktif ? 'diaktifkan' : 'dinonaktifkan'}!'),
                  backgroundColor: ctaGreen,
                ));
              },
              child:
                  const Text('Simpan', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Ambil inisial dari huruf pertama username untuk ditampilkan di avatar
    final String inisial =
        _sesi.username.isNotEmpty ? _sesi.username[0].toUpperCase() : 'P';
    // Fallback ke 'Pengguna' jika username belum terisi
    final String namaTampil =
        _sesi.username.isNotEmpty ? _sesi.username : 'Pengguna';

    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F2),
      // ── AppBar bergradient sesuai tema ──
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
              'Informasi Akun',
              style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 17),
            ),
            actions: [
              // Tombol simpan di AppBar sebagai shortcut selain tombol di bawah
              TextButton(
                onPressed: _simpanData,
                child: const Text(
                  'Simpan',
                  style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14),
                ),
              ),
            ],
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // ── Avatar: lingkaran bergradient dengan inisial nama pengguna ──
            Center(
              child: Stack(
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [ctaGreen, primaryGreen],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: primaryGreen.withOpacity(0.3),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      inisial,
                      style: const TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          color: Colors.white),
                    ),
                  ),
                  // Ikon edit kecil di sudut kanan bawah avatar
                  Positioned(
                    bottom: 2,
                    right: 2,
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: ctaGreen,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child:
                          const Icon(Icons.edit, size: 14, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              namaTampil,
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: primaryGreen),
            ),
            const SizedBox(height: 24),

            // ── Seksi Data Pribadi: field username, email, dan nomor HP ──
            _judulSeksi('Data Pribadi'),
            Container(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                children: [
                  _fieldEditable(
                      'Username', _namaController, Icons.person_outline),
                  _fieldEditable(
                      'Email', _emailController, Icons.email_outlined),
                  // isLast: true menghilangkan padding bawah pada field terakhir
                  _fieldEditable(
                      'Nomor HP', _phoneController, Icons.phone_outlined,
                      isLast: true),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // ── Seksi Keamanan: ganti sandi dan pengaturan 2FA ──
            _judulSeksi('Keamanan'),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                children: [
                  ListTile(
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: ctaGreen.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child:
                          Icon(Icons.lock_outline, color: ctaGreen, size: 20),
                    ),
                    title: Text(
                      'Ganti Kata Sandi',
                      style: TextStyle(
                          color: primaryGreen, fontWeight: FontWeight.w600),
                    ),
                    trailing:
                        Icon(Icons.chevron_right, color: Colors.grey[400]),
                    onTap: _dialogGantiSandi,
                  ),
                  // Garis pemisah tipis antar item list keamanan
                  Divider(
                      height: 1,
                      thickness: 0.5,
                      indent: 60,
                      endIndent: 16,
                      color: Colors.grey[100]),
                  ListTile(
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: ctaGreen.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(Icons.security, color: ctaGreen, size: 20),
                    ),
                    title: Text(
                      'Autentikasi 2 Faktor',
                      style: TextStyle(
                          color: primaryGreen, fontWeight: FontWeight.w600),
                    ),
                    trailing:
                        Icon(Icons.chevron_right, color: Colors.grey[400]),
                    onTap: _dialogAutentikasi2FA,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  // Judul seksi dengan aksen garis vertikal di sebelah kiri.
  // Dipakai untuk memberi label pada kelompok konten (Data Pribadi, Keamanan, dll).
  Widget _judulSeksi(String judul) => Align(
        alignment: Alignment.centerLeft,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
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
                judul,
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: primaryGreen),
              ),
            ],
          ),
        ),
      );

  // Field input yang bisa diedit dengan garis bawah (underline style).
  // [label] teks label, [controller] controller teks, [ikon] ikon prefix.
  // [isLast] jika true, padding bawah dihilangkan agar rapi di ujung container.
  Widget _fieldEditable(
    String label,
    TextEditingController controller,
    IconData ikon, {
    bool isLast = false,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 4),
      child: TextFormField(
        controller: controller,
        style: TextStyle(color: primaryGreen, fontWeight: FontWeight.w500),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: Colors.grey[500], fontSize: 13),
          prefixIcon: Icon(ikon, color: ctaGreen, size: 20),
          // Border normal menggunakan garis bawah tipis abu-abu
          enabledBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.grey[200]!),
          ),
          // Border fokus menggunakan garis bawah ctaGreen lebih tebal
          focusedBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: ctaGreen, width: 1.5),
          ),
        ),
      ),
    );
  }

  // Field input kata sandi dengan tombol toggle show/hide di sisi kanan.
  // [label] teks label, [ctrl] controller, [sembunyi] kondisi obscure teks,
  // [toggleSembunyi] callback untuk balik kondisi, [validator] opsional untuk validasi form.
  Widget _inputSandi(
    String label,
    TextEditingController ctrl,
    bool sembunyi,
    VoidCallback toggleSembunyi, {
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: ctrl,
      obscureText: sembunyi,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: ctaGreen, width: 1.5),
        ),
        prefixIcon: Icon(Icons.lock_outline, color: ctaGreen, size: 20),
        // Ikon mata: tertutup saat obscure, terbuka saat teks terlihat
        suffixIcon: IconButton(
          icon: Icon(sembunyi ? Icons.visibility_off : Icons.visibility,
              color: Colors.grey, size: 20),
          onPressed: toggleSembunyi,
        ),
      ),
    );
  }
}
