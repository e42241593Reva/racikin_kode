import 'package:flutter/material.dart';

class NotifikasiItem {
  final String judul;
  final String isi;
  final String waktu;
  final IconData ikon;
  final Color warna;
  bool sudahDibaca;

  NotifikasiItem({
    required this.judul,
    required this.isi,
    required this.waktu,
    required this.ikon,
    required this.warna,
    this.sudahDibaca = false,
  });
}

class NotifikasiManager {
  static final NotifikasiManager _instance = NotifikasiManager._internal();

  factory NotifikasiManager() => _instance;

  NotifikasiManager._internal();

  final List<NotifikasiItem> daftar = [
    NotifikasiItem(
      judul: 'Selamat Datang di Racik.In!',
      isi:
          'Temukan paket sayur segar dan bergizi untuk keluarga Anda setiap hari.',
      waktu: 'Baru saja',
      ikon: Icons.eco_rounded,
      warna: const Color(0xFF69A939),
    ),
    NotifikasiItem(
      judul: 'Promo Hari Ini',
      isi:
          'Dapatkan diskon spesial untuk paket bundle minggu ini. Segera pesan!',
      waktu: '1 jam lalu',
      ikon: Icons.local_offer_rounded,
      warna: const Color(0xFFC9A84C),
    ),
    NotifikasiItem(
      judul: 'Tips Memasak Sehat',
      isi:
          'Sayuran hijau mengandung vitamin dan mineral penting untuk imunitas tubuh.',
      waktu: '2 jam lalu',
      ikon: Icons.lightbulb_outline_rounded,
      warna: const Color(0xFF1A4229),
    ),
  ];

  int get belumDibaca => daftar.where((n) => !n.sudahDibaca).length;

  void tambahNotifikasi(NotifikasiItem item) => daftar.insert(0, item);

  void tandaiSemuaDibaca() {
    for (var n in daftar) {
      n.sudahDibaca = true;
    }
  }
}

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  // ── Palette baru ──────────────────────────────────────────
  final Color primaryGreen = const Color(0xFF1A4229);
  final Color ctaGreen = const Color(0xFF69A939);
  final Color bgCream = const Color(0xFFFFFFFF);

  // Warna tambahan untuk memperkaya tampilan
  static const Color _surfaceCard =
      Color(0xFFF8FAF6); // card off-white kehijauan
  static const Color _borderSubtle = Color(0xFFE4EDE2); // border lembut
  static const Color _textMuted = Color(0xFF8FA396); // teks sekunder
  static const Color _badgeBg = Color(0xFFEBF6E1); // badge unread bg
  // ──────────────────────────────────────────────────────────

  final NotifikasiManager _manager = NotifikasiManager();

  @override
  void initState() {
    super.initState();
    Future.delayed(
      const Duration(milliseconds: 500),
      () => setState(() => _manager.tandaiSemuaDibaca()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final daftar = _manager.daftar;

    return Scaffold(
      backgroundColor: bgCream,

      // ═══════════════════════ APPBAR ═══════════════════════
      appBar: AppBar(
        backgroundColor: bgCream,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: primaryGreen),
        titleSpacing: 0,
        title: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Kotak aksen kiri appbar
            Container(
              width: 4,
              height: 32,
              margin: const EdgeInsets.only(right: 10),
              decoration: BoxDecoration(
                color: ctaGreen,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Notifikasi',
                  style: TextStyle(
                    color: primaryGreen,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                Text(
                  'Informasi terbaru untuk Anda',
                  style: TextStyle(
                    color: _textMuted,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.1,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          if (daftar.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 14),
              child: GestureDetector(
                onTap: () => setState(() => _manager.tandaiSemuaDibaca()),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _badgeBg,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: ctaGreen.withOpacity(0.25),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    'Baca Semua',
                    style: TextStyle(
                      color: ctaGreen,
                      fontWeight: FontWeight.w700,
                      fontSize: 11.5,
                      letterSpacing: 0.1,
                    ),
                  ),
                ),
              ),
            ),
        ],
        // Garis pemisah tipis di bawah AppBar
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: _borderSubtle,
          ),
        ),
      ),

      // ═══════════════════════ BODY ═══════════════════════
      body: daftar.isEmpty
          // ── Empty state ──
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: _badgeBg,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _borderSubtle,
                        width: 1.5,
                      ),
                    ),
                    child: Icon(
                      Icons.notifications_none_rounded,
                      size: 44,
                      color: _textMuted,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Belum ada notifikasi',
                    style: TextStyle(
                      fontSize: 16,
                      color: primaryGreen,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Semua informasi terbaru akan muncul di sini',
                    style: TextStyle(
                      color: _textMuted,
                      fontSize: 13,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )

          // ── List ──
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              itemCount: daftar.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final item = daftar[index];
                final bool unread = !item.sudahDibaca;

                return GestureDetector(
                  onTap: () => setState(() => item.sudahDibaca = true),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      // Kartu unread sedikit lebih warm, kartu read netral
                      color: unread ? _surfaceCard : Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color:
                            unread ? ctaGreen.withOpacity(0.30) : _borderSubtle,
                        width: unread ? 1.4 : 1.0,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: primaryGreen.withOpacity(unread ? 0.06 : 0.03),
                          blurRadius: unread ? 16 : 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── ICON CONTAINER ──
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            // Gradient lembut sesuai warna ikon
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                item.warna.withOpacity(0.18),
                                item.warna.withOpacity(0.07),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: item.warna.withOpacity(0.20),
                              width: 1,
                            ),
                          ),
                          child: Icon(
                            item.ikon,
                            color: item.warna,
                            size: 22,
                          ),
                        ),

                        const SizedBox(width: 13),

                        // ── TEKS ──
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Judul + dot unread
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Text(
                                      item.judul,
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        height: 1.4,
                                        color: primaryGreen,
                                        fontWeight: unread
                                            ? FontWeight.w800
                                            : FontWeight.w600,
                                        letterSpacing: -0.2,
                                      ),
                                    ),
                                  ),
                                  if (unread) ...[
                                    const SizedBox(width: 8),
                                    // Pill badge "Baru" menggantikan titik polos
                                    Container(
                                      margin: const EdgeInsets.only(top: 2),
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 7, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: ctaGreen,
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: const Text(
                                        'Baru',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 0.2,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),

                              const SizedBox(height: 5),

                              // Isi
                              Text(
                                item.isi,
                                style: TextStyle(
                                  color: _textMuted,
                                  fontSize: 12.5,
                                  height: 1.55,
                                ),
                              ),

                              const SizedBox(height: 10),

                              // Waktu
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(3),
                                    decoration: BoxDecoration(
                                      color: _borderSubtle,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      Icons.schedule_rounded,
                                      size: 10,
                                      color: _textMuted,
                                    ),
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    item.waktu,
                                    style: TextStyle(
                                      color: _textMuted,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 0.1,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
