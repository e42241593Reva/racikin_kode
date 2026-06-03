import 'package:flutter/material.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final Color primaryGreen = const Color(0xFF1A4229);
  final Color ctaGreen = const Color(0xFF69A939);

  bool izinLokasi = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F2),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(56),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                const Color(0xFF1A4229),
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
              'Pengaturan',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 17,
              ),
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _judulSeksi('Preferensi'),
            _settingCard(
              children: [
                _settingTile(
                  icon: Icons.language_outlined,
                  title: 'Bahasa',
                  subtitle: 'Indonesia',
                  onTap: _dialogPilihBahasa,
                ),
                Divider(
                    height: 1,
                    thickness: 0.5,
                    indent: 60,
                    endIndent: 16,
                    color: Colors.grey[100]),
                SwitchListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  secondary: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: ctaGreen.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Icons.location_on_outlined,
                        color: ctaGreen, size: 20),
                  ),
                  title: Text(
                    'Izin Lokasi',
                    style: TextStyle(
                        color: primaryGreen, fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    izinLokasi
                        ? 'Aktif untuk menemukan outlet terdekat'
                        : 'Nonaktif',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                  value: izinLokasi,
                  activeColor: ctaGreen,
                  onChanged: (v) => setState(() => izinLokasi = v),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _judulSeksi('Bantuan & Informasi'),
            _settingCard(
              children: [
                _menuItem(
                  Icons.help_outline_rounded,
                  'Pusat Bantuan',
                  'Hubungi bantuan dan FAQ',
                  onTap: _dialogPusatBantuan,
                ),
                Divider(
                    height: 1,
                    thickness: 0.5,
                    indent: 60,
                    endIndent: 16,
                    color: Colors.grey[100]),
                _menuItem(
                  Icons.privacy_tip_outlined,
                  'Kebijakan Privasi',
                  'Pelajari bagaimana data Anda digunakan',
                  onTap: _dialogKebijakanPrivasi,
                ),
                Divider(
                    height: 1,
                    thickness: 0.5,
                    indent: 60,
                    endIndent: 16,
                    color: Colors.grey[100]),
                _menuItem(
                  Icons.description_outlined,
                  'Syarat & Ketentuan',
                  'Aturan penggunaan aplikasi Racik.In',
                  onTap: _dialogSyaratKetentuan,
                ),
              ],
            ),
            const SizedBox(height: 30),
            Text('Racik.In v2.4.1',
                style: TextStyle(color: Colors.grey[500], fontSize: 12)),
          ],
        ),
      ),
    );
  }

  // ─── DIALOG PUSAT BANTUAN ───────────────────────────────────────────────────
  void _dialogPusatBantuan() {
    _showInfoSheet(
      icon: Icons.help_outline_rounded,
      title: 'Pusat Bantuan',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _faqItem(
            'Bagaimana cara memesan?',
            'Pilih produk yang diinginkan, tambahkan ke keranjang, lalu lanjutkan ke pembayaran.',
          ),
          const SizedBox(height: 12),
          _faqItem(
            'Bagaimana cara melacak pesanan?',
            'Buka menu "Pesanan Saya" di halaman utama untuk melihat status terkini.',
          ),
          const SizedBox(height: 12),
          _faqItem(
            'Hubungi Kami',
            'Email: support@racik.in\nWhatsApp: +62 812-3456-7890\nJam operasional: 08.00 – 17.00 WIB',
          ),
        ],
      ),
    );
  }

  // ─── DIALOG KEBIJAKAN PRIVASI ───────────────────────────────────────────────
  void _dialogKebijakanPrivasi() {
    _showInfoSheet(
      icon: Icons.privacy_tip_outlined,
      title: 'Kebijakan Privasi',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _privacySection(
            '1. Data yang Dikumpulkan',
            'Kami mengumpulkan data seperti nama, nomor telepon, alamat email, dan lokasi untuk memberikan layanan terbaik.',
          ),
          const SizedBox(height: 12),
          _privacySection(
            '2. Penggunaan Data',
            'Data digunakan hanya untuk keperluan layanan Racik.In, termasuk pemrosesan pesanan dan peningkatan pengalaman pengguna.',
          ),
          const SizedBox(height: 12),
          _privacySection(
            '3. Keamanan Data',
            'Kami melindungi data Anda dengan enkripsi dan tidak menjual data kepada pihak ketiga tanpa izin Anda.',
          ),
          const SizedBox(height: 12),
          _privacySection(
            '4. Hak Pengguna',
            'Anda berhak mengakses, memperbarui, atau menghapus data pribadi Anda kapan saja melalui pengaturan akun.',
          ),
        ],
      ),
    );
  }

  // ─── DIALOG SYARAT & KETENTUAN ──────────────────────────────────────────────
  void _dialogSyaratKetentuan() {
    _showInfoSheet(
      icon: Icons.description_outlined,
      title: 'Syarat & Ketentuan',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _privacySection(
            '1. Penggunaan Aplikasi',
            'Aplikasi Racik.In hanya boleh digunakan oleh pengguna yang telah terdaftar dan berusia minimal 17 tahun.',
          ),
          const SizedBox(height: 12),
          _privacySection(
            '2. Akun Pengguna',
            'Pengguna bertanggung jawab menjaga kerahasiaan akun. Jangan bagikan kata sandi kepada siapa pun.',
          ),
          const SizedBox(height: 12),
          _privacySection(
            '3. Transaksi',
            'Setiap transaksi bersifat mengikat. Pembatalan pesanan mengikuti kebijakan pembatalan yang berlaku.',
          ),
          const SizedBox(height: 12),
          _privacySection(
            '4. Perubahan Ketentuan',
            'Racik.In berhak mengubah syarat dan ketentuan sewaktu-waktu. Pengguna akan diberitahu melalui notifikasi aplikasi.',
          ),
        ],
      ),
    );
  }

  // ─── BOTTOM SHEET TEMPLATE ──────────────────────────────────────────────────
  void _showInfoSheet({
    required IconData icon,
    required String title,
    required Widget child,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.4,
        maxChildSize: 0.85,
        expand: false,
        builder: (_, scrollController) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle bar
              Container(
                width: 36,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              // Header
              Row(children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: ctaGreen.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: ctaGreen, size: 20),
                ),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: primaryGreen,
                  ),
                ),
              ]),
              const SizedBox(height: 16),
              // Scrollable content
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  child: child,
                ),
              ),
              const SizedBox(height: 14),
              // Tombol tutup
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  style: TextButton.styleFrom(
                    backgroundColor: ctaGreen.withOpacity(0.1),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(
                    'Tutup',
                    style:
                        TextStyle(color: ctaGreen, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── HELPER WIDGETS ISI SHEET ───────────────────────────────────────────────
  Widget _faqItem(String pertanyaan, String jawaban) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F7F2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.help_outline, size: 16, color: ctaGreen),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  pertanyaan,
                  style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      color: primaryGreen),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(left: 22),
            child: Text(
              jawaban,
              style:
                  TextStyle(fontSize: 12, color: Colors.grey[700], height: 1.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _privacySection(String judul, String isi) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          judul,
          style: TextStyle(
              fontWeight: FontWeight.w700, fontSize: 13, color: primaryGreen),
        ),
        const SizedBox(height: 4),
        Text(
          isi,
          style: TextStyle(fontSize: 12, color: Colors.grey[700], height: 1.6),
        ),
      ],
    );
  }

  // ─── EXISTING METHODS (tidak diubah) ────────────────────────────────────────
  void _dialogPilihBahasa() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 36,
              height: 4,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Row(children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: ctaGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.language_outlined, color: ctaGreen, size: 20),
              ),
              const SizedBox(width: 10),
              Text('Pilih Bahasa',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: primaryGreen)),
            ]),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              decoration: BoxDecoration(
                color: ctaGreen.withOpacity(0.07),
                borderRadius: BorderRadius.circular(14),
                border:
                    Border.all(color: ctaGreen.withOpacity(0.25), width: 1.5),
              ),
              child: Row(children: [
                const Text('🇮🇩', style: TextStyle(fontSize: 26)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Bahasa Indonesia',
                            style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: primaryGreen)),
                        Text('Bahasa Indonesia',
                            style: TextStyle(
                                fontSize: 11, color: Colors.grey[600])),
                      ]),
                ),
                Container(
                  width: 24,
                  height: 24,
                  decoration:
                      BoxDecoration(color: ctaGreen, shape: BoxShape.circle),
                  child: const Icon(Icons.check, size: 14, color: Colors.white),
                ),
              ]),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                style: TextButton.styleFrom(
                  backgroundColor: ctaGreen.withOpacity(0.1),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                onPressed: () => Navigator.pop(ctx),
                child: Text('Tutup',
                    style: TextStyle(
                        color: ctaGreen, fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _langOption({
    required String flag,
    required String name,
    required String tag,
    required bool isActive,
  }) {
    return Opacity(
      opacity: isActive ? 1.0 : 0.45,
      child: InkWell(
        onTap: isActive
            ? null
            : () => ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('Bahasa ini belum tersedia'),
                    backgroundColor: primaryGreen,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                ),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            color: isActive ? ctaGreen.withOpacity(0.07) : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Text(flag, style: const TextStyle(fontSize: 24)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name,
                          style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: primaryGreen)),
                      Text(tag,
                          style:
                              TextStyle(fontSize: 11, color: Colors.grey[600])),
                    ]),
              ),
              if (isActive)
                Container(
                  width: 22,
                  height: 22,
                  decoration:
                      BoxDecoration(color: ctaGreen, shape: BoxShape.circle),
                  child: const Icon(Icons.check, size: 14, color: Colors.white),
                )
              else
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.grey[300]!)),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _judulSeksi(String judul) => Align(
        alignment: Alignment.centerLeft,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(children: [
            Container(
              width: 4,
              height: 18,
              decoration: BoxDecoration(
                  color: ctaGreen, borderRadius: BorderRadius.circular(2)),
            ),
            const SizedBox(width: 8),
            Text(judul,
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: primaryGreen)),
          ]),
        ),
      );

  Widget _settingCard({required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 3)),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _menuItem(IconData icon, String title, String subtitle,
      {VoidCallback? onTap}) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: ctaGreen.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: ctaGreen, size: 20),
      ),
      title: Text(title,
          style: TextStyle(color: primaryGreen, fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle,
          style: TextStyle(fontSize: 12, color: Colors.grey[600])),
      trailing: Icon(Icons.chevron_right, color: Colors.grey[400]),
      onTap: onTap,
    );
  }

  Widget _settingTile({
    required IconData icon,
    required String title,
    required String subtitle,
    VoidCallback? onTap,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: ctaGreen.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: ctaGreen, size: 20),
      ),
      title: Text(title,
          style: TextStyle(color: primaryGreen, fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle,
          style: TextStyle(fontSize: 12, color: Colors.grey[600])),
      trailing: onTap != null
          ? Icon(Icons.chevron_right, color: Colors.grey[400])
          : null,
      onTap: onTap,
    );
  }
}
