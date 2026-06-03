import 'package:flutter/material.dart';
import 'login_screen.dart';
import 'user_session.dart';
import 'koin_manager.dart';
import 'account_info_screen.dart';
import 'order_history_screen.dart';
import 'review_screen.dart';
import 'address_screen.dart';
import 'settings_screen.dart';
import 'outlet_location_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final Color primaryGreen = const Color(0xFF1A4229);
  final Color ctaGreen = const Color(0xFF69A939);
  final Color bgCream = const Color(0xFFFFFFFF);
  final Color goldAccent = const Color(0xFFC9A84C);

  SesiPengguna get _sesi => SesiPengguna();
  KoinManager get _koin => KoinManager();

  @override
  void initState() {
    super.initState();
    _muatProfil();
  }

  Future<void> _muatProfil() async {
    await SesiPengguna().muatProfil();
    if (mounted) setState(() {});
  }

  void _keInformasiAkun() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AccountInfoScreen()),
    );
    _muatProfil();
  }

  @override
  Widget build(BuildContext context) {
    final String nama = _sesi.username.isNotEmpty ? _sesi.username : 'Pengguna';
    final String email = _sesi.email.isNotEmpty ? _sesi.email : '-';
    final String inisial = nama.isNotEmpty ? nama[0].toUpperCase() : 'P';

    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F2),
      body: Column(
        children: [
          // ================= HEADER GRADIENT =================
          Container(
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
                bottomLeft: Radius.circular(26),
                bottomRight: Radius.circular(26),
              ),
              boxShadow: [
                BoxShadow(
                  color: primaryGreen.withOpacity(0.35),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            padding: EdgeInsets.fromLTRB(
              20,
              MediaQuery.of(context).padding.top + 16,
              20,
              20,
            ),
            child: Column(
              children: [
                // ── baris nama + edit ──
                Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: ctaGreen,
                      child: Text(
                        inisial,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Halo, $nama 👋',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            email,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.white60,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: _keInformasiAkun,
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.25),
                          ),
                        ),
                        child: const Icon(
                          Icons.edit_outlined,
                          size: 20,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // ── kartu koin (menempel di bawah header) ──
                _kartuKoin(),
              ],
            ),
          ),

          // ================= CONTENT =================
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
              child: Column(
                children: [
                  // ================= MENU =================
                  Container(
                    decoration: BoxDecoration(
                      color: bgCream,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        _itemMenu(
                          context,
                          Icons.person_outline_rounded,
                          'Informasi Akun',
                          _keInformasiAkun,
                        ),
                        _itemMenu(
                          context,
                          Icons.history_rounded,
                          'Riwayat Pesanan',
                          () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const OrderHistoryScreen(),
                            ),
                          ),
                        ),
                        _itemMenu(
                          context,
                          Icons.star_outline_rounded,
                          'Ulasan',
                          () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ReviewScreen(),
                            ),
                          ),
                        ),
                        _itemMenu(
                          context,
                          Icons.location_on_outlined,
                          'Alamat',
                          () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const AddressScreen(),
                              ),
                            );
                            setState(() {});
                          },
                        ),
                        _itemMenu(
                          context,
                          Icons.storefront_outlined,
                          'Lokasi Kami',
                          () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const OutletLocationScreen(),
                            ),
                          ),
                        ),
                        _itemMenu(
                          context,
                          Icons.settings_outlined,
                          'Pengaturan',
                          () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const SettingsScreen(),
                            ),
                          ),
                          showDivider: false,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 26),

                  // ================= LOGOUT =================
                  OutlinedButton.icon(
                    onPressed: () => _konfirmasiKeluar(context),
                    icon: Icon(
                      Icons.logout_rounded,
                      color: Colors.red[700],
                    ),
                    label: Text(
                      'Keluar Akun',
                      style: TextStyle(
                        color: Colors.red[700],
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: Colors.red.withOpacity(0.2)),
                      backgroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 36,
                        vertical: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),

                  Text(
                    'Versi 2.4.1',
                    style: TextStyle(
                      color: Colors.grey[500],
                      fontSize: 12,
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

  // ================= KARTU KOIN =================

  Widget _kartuKoin() {
    final int totalKoin = _koin.totalKoin;
    final int nilaiRupiah = _koin.nilaiRupiah;

    return GestureDetector(
      onTap: () => _tampilRiwayatKoin(),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              goldAccent,
              const Color(0xFFD7B35A),
            ],
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: goldAccent.withOpacity(0.25),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.18),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: const Text(
                '🪙',
                style: TextStyle(fontSize: 22),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Total Koin',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$totalKoin Koin',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    totalKoin > 0
                        ? 'Rp ${_formatHarga(nilaiRupiah)}'
                        : 'Belum ada koin',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: Colors.white,
            ),
          ],
        ),
      ),
    );
  }

  // ================= MENU ITEM =================

  Widget _itemMenu(
    BuildContext context,
    IconData ikon,
    String judul,
    VoidCallback onTap, {
    bool showDivider = true,
  }) {
    return Column(
      children: [
        ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 4,
          ),
          leading: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: ctaGreen.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              ikon,
              color: ctaGreen,
              size: 22,
            ),
          ),
          title: Text(
            judul,
            style: TextStyle(
              color: primaryGreen,
              fontWeight: FontWeight.w600,
            ),
          ),
          trailing: Icon(
            Icons.chevron_right_rounded,
            color: Colors.grey[400],
          ),
          onTap: onTap,
        ),
        if (showDivider)
          Divider(
            height: 1,
            thickness: 0.5,
            indent: 60,
            endIndent: 18,
            color: Colors.grey[100],
          ),
      ],
    );
  }

  // ================= RIWAYAT KOIN =================

  void _tampilRiwayatKoin() {
    final riwayat = _koin.riwayat;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true, // ✅ PERBAIKAN
      builder: (_) => DraggableScrollableSheet(
        // ✅ PERBAIKAN
        initialChildSize: 0.5,
        minChildSize: 0.3,
        maxChildSize: 0.85,
        expand: false,
        builder: (_, scrollController) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(28),
            ),
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 42,
                height: 4,
                margin: const EdgeInsets.only(bottom: 18),
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              Row(
                children: [
                  const Text(
                    '🪙',
                    style: TextStyle(fontSize: 24),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Riwayat Koin • ${_koin.totalKoin} koin',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: primaryGreen,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '1 koin = Rp 1 potongan harga',
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 18),
              riwayat.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.symmetric(vertical: 28),
                      child: Text(
                        'Belum ada riwayat koin.',
                        style: TextStyle(color: Colors.grey[500]),
                      ),
                    )
                  : Expanded(
                      // ✅ PERBAIKAN
                      child: ListView.separated(
                        controller: scrollController, // ✅ PERBAIKAN
                        itemCount: riwayat.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (_, i) {
                          final item = riwayat[i];
                          final masuk = item.tipe == TipeKoin.masuk;

                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: CircleAvatar(
                              backgroundColor: masuk
                                  ? goldAccent.withOpacity(0.15)
                                  : Colors.red.withOpacity(0.1),
                              child: Text(
                                masuk ? '🪙' : '🛒',
                                style: const TextStyle(fontSize: 18),
                              ),
                            ),
                            title: Text(
                              item.keterangan,
                              style: TextStyle(
                                fontSize: 13,
                                color: primaryGreen,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            subtitle: Text(
                              _formatTanggal(item.waktu),
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey[500],
                              ),
                            ),
                            trailing: Text(
                              '${masuk ? '+' : '-'}${item.jumlah} koin',
                              style: TextStyle(
                                color: masuk ? goldAccent : Colors.red,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }

  // ================= LOGOUT =================

  void _konfirmasiKeluar(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
        ),
        title: Text(
          'Keluar',
          style: TextStyle(
            color: primaryGreen,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: const Text('Apakah Anda yakin ingin keluar?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Batal',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              await SesiPengguna().reset();
              KoinManager().reset();

              if (!mounted) return;

              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Ya, Keluar',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  // ================= FORMAT HARGA =================

  String _formatHarga(int harga) {
    return harga.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (m) => '${m[1]}.',
        );
  }

  // ================= FORMAT TANGGAL =================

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

    return '${dt.day} ${bulan[dt.month]} ${dt.year}, '
        '${dt.hour.toString().padLeft(2, '0')}:'
        '${dt.minute.toString().padLeft(2, '0')}';
  }
}
