import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'ulasan_model.dart';
import 'ulasan_service.dart';

class ReviewScreen extends StatefulWidget {
  const ReviewScreen({super.key});

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  // ── Palette ───────────────────────────────────────────────
  static const Color _primaryGreen = Color(0xFF1A4229);
  static const Color _ctaGreen = Color(0xFF69A939);
  static const Color _goldAccent = Color(0xFFC9A84C);
  static const Color _bgPage = Color(0xFFF8FAF6);
  static const Color _surfaceCard = Color(0xFFFFFFFF);
  static const Color _borderSubtle = Color(0xFFE4EDE2);
  static const Color _textMuted = Color(0xFF8FA396);
  static const Color _badgeBg = Color(0xFFEBF6E1);
  // ──────────────────────────────────────────────────────────

  final UlasanService _service = UlasanService();
  List<UlasanModel> _daftarUlasan = [];
  bool _isLoading = true;

  // Ambil nama dari akun Firebase Auth yang sedang login
  String get _namaUser {
    final user = FirebaseAuth.instance.currentUser;
    return user?.displayName ?? user?.email?.split('@').first ?? 'Anonim';
  }

  @override
  void initState() {
    super.initState();
    _muatUlasan();
  }

  // ── Muat dari Firestore ───────────────────────────────────
  Future<void> _muatUlasan() async {
    setState(() => _isLoading = true);
    try {
      final data = await _service.ambilSemuaUlasan();
      setState(() => _daftarUlasan = data);
    } catch (e) {
      _showSnackbar('Gagal memuat ulasan: $e', isError: true);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  double get _rataRata {
    if (_daftarUlasan.isEmpty) return 0;
    final total = _daftarUlasan.fold(0.0, (sum, u) => sum + u.rating);
    return total / _daftarUlasan.length;
  }

  void _showSnackbar(String pesan, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isError ? Colors.redAccent : _ctaGreen,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        content: Row(
          children: [
            Icon(
              isError
                  ? Icons.error_outline_rounded
                  : Icons.check_circle_rounded,
              color: Colors.white,
              size: 18,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                pesan,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Bottom sheet tambah ulasan ────────────────────────────
  void _bukaTambahUlasan() {
    final isiCtrl = TextEditingController();
    int bintang = 5;
    bool isSaving = false;
    final formKey = GlobalKey<FormState>();
    final namaOtomatis = _namaUser; // ambil dari auth

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Container(
          decoration: const BoxDecoration(
            color: _surfaceCard,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 12,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 28,
          ),
          child: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Handle bar
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 20),
                      decoration: BoxDecoration(
                        color: _borderSubtle,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),

                  // Judul sheet
                  Row(
                    children: [
                      Container(
                        width: 4,
                        height: 28,
                        margin: const EdgeInsets.only(right: 10),
                        decoration: BoxDecoration(
                          color: _ctaGreen,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const Text(
                        'Tulis Ulasan',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: _primaryGreen,
                          letterSpacing: -0.3,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),

                  // Nama otomatis dari akun
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 11),
                    decoration: BoxDecoration(
                      color: _bgPage,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: _borderSubtle),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.person_outline_rounded,
                            color: _ctaGreen, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            namaOtomatis,
                            style: const TextStyle(
                              color: _primaryGreen,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: _badgeBg,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'Akun kamu',
                            style: TextStyle(
                              color: _ctaGreen,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Rating bintang
                  _buildLabel('Penilaian'),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: _bgPage,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: _borderSubtle),
                    ),
                    child: Row(
                      children: [
                        ...List.generate(
                            5,
                            (i) => GestureDetector(
                                  onTap: () => setSheet(() => bintang = i + 1),
                                  child: Padding(
                                    padding: const EdgeInsets.only(right: 4),
                                    child: Icon(
                                      i < bintang
                                          ? Icons.star_rounded
                                          : Icons.star_outline_rounded,
                                      color: _goldAccent,
                                      size: 34,
                                    ),
                                  ),
                                )),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: _badgeBg,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '$bintang / 5',
                            style: const TextStyle(
                              color: _ctaGreen,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Input isi ulasan
                  _buildLabel('Ulasan'),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: isiCtrl,
                    maxLines: 4,
                    style: const TextStyle(
                      color: _primaryGreen,
                      fontWeight: FontWeight.w500,
                    ),
                    decoration: _inputDecor(
                      hint: 'Ceritakan pengalaman belanja Anda...',
                      icon: Icons.chat_bubble_outline_rounded,
                    ),
                    validator: (v) => v == null || v.trim().length < 5
                        ? 'Ulasan wajib diisi'
                        : null,
                  ),
                  const SizedBox(height: 24),

                  // Tombol kirim
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _ctaGreen,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: _ctaGreen.withOpacity(0.5),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: isSaving
                          ? null
                          : () async {
                              if (!formKey.currentState!.validate()) return;
                              setSheet(() => isSaving = true);

                              try {
                                final ulasan = UlasanModel(
                                  namaUser: namaOtomatis,
                                  isiUlasan: isiCtrl.text.trim(),
                                  rating: bintang.toDouble(),
                                  createdAt: DateTime.now(),
                                );
                                await _service.simpanUlasan(ulasan);

                                if (ctx.mounted) Navigator.pop(ctx);
                                _showSnackbar('Ulasan berhasil dikirim!');
                                await _muatUlasan(); // refresh list
                              } catch (e) {
                                _showSnackbar('Gagal: $e', isError: true);
                              } finally {
                                if (ctx.mounted) {
                                  setSheet(() => isSaving = false);
                                }
                              }
                            },
                      child: isSaving
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: Colors.white,
                              ),
                            )
                          : const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.send_rounded, size: 18),
                                SizedBox(width: 8),
                                Text(
                                  'Kirim Ulasan',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.2,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Helper widgets ────────────────────────────────────────
  Widget _buildLabel(String label) => Text(
        label,
        style: const TextStyle(
          color: _primaryGreen,
          fontSize: 13,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.1,
        ),
      );

  InputDecoration _inputDecor({
    required String hint,
    required IconData icon,
  }) =>
      InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: _textMuted, fontSize: 13.5),
        prefixIcon: Padding(
          padding: const EdgeInsets.only(left: 14, right: 10),
          child: Icon(icon, color: _ctaGreen, size: 20),
        ),
        prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
        filled: true,
        fillColor: _bgPage,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _borderSubtle),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _borderSubtle),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _ctaGreen, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.redAccent),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
        ),
      );

  // ═══════════════════════ BUILD ═══════════════════════════
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgPage,

      // ── AppBar (gradient asli) ──
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(56),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                _primaryGreen,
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
              'Ulasan',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 17,
              ),
            ),
            actions: [
              IconButton(
                onPressed: _muatUlasan,
                icon: const Icon(Icons.refresh_rounded, color: Colors.white70),
                tooltip: 'Refresh',
              ),
            ],
          ),
        ),
      ),

      // ── FAB ──
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _bukaTambahUlasan,
        backgroundColor: _ctaGreen,
        elevation: 2,
        icon: const Icon(Icons.edit_rounded, color: Colors.white),
        label: const Text(
          'Tulis Ulasan',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),

      // ── Body ──
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: _ctaGreen),
            )
          : _daftarUlasan.isEmpty
              ? _tampilKosong()
              : RefreshIndicator(
                  color: _ctaGreen,
                  onRefresh: _muatUlasan,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                    children: [
                      // Ringkasan rating
                      _ringkasanRating(),
                      const SizedBox(height: 18),

                      // Label "Semua Ulasan"
                      Row(
                        children: [
                          Container(
                            width: 4,
                            height: 18,
                            decoration: BoxDecoration(
                              color: _ctaGreen,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'Semua Ulasan',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: _primaryGreen,
                              letterSpacing: -0.2,
                            ),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: _badgeBg,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '${_daftarUlasan.length} ulasan',
                              style: const TextStyle(
                                fontSize: 11,
                                color: _ctaGreen,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // List kartu ulasan
                      ..._daftarUlasan.map(_kartuUlasan),
                    ],
                  ),
                ),
    );
  }

  // ── Ringkasan rating ──────────────────────────────────────
  Widget _ringkasanRating() {
    final rata = _rataRata;
    final rataStr = rata.toStringAsFixed(1);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _surfaceCard,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _borderSubtle),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Angka rata-rata besar
          Column(
            children: [
              Text(
                rataStr,
                style: const TextStyle(
                  fontSize: 44,
                  fontWeight: FontWeight.w900,
                  color: _primaryGreen,
                  height: 1,
                  letterSpacing: -2,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: List.generate(
                    5,
                    (i) => Icon(
                          i < rata.round()
                              ? Icons.star_rounded
                              : Icons.star_outline_rounded,
                          color: _goldAccent,
                          size: 15,
                        )),
              ),
              const SizedBox(height: 5),
              Text(
                '${_daftarUlasan.length} ulasan',
                style: const TextStyle(
                  color: _textMuted,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),

          Container(
            width: 1,
            height: 80,
            margin: const EdgeInsets.symmetric(horizontal: 18),
            color: _borderSubtle,
          ),

          // Bar per bintang
          Expanded(
            child: Column(
              children: List.generate(5, (i) {
                final bintangKe = 5 - i;
                final jumlah = _daftarUlasan
                    .where((u) => u.rating.round() == bintangKe)
                    .length;
                final persen =
                    _daftarUlasan.isEmpty ? 0.0 : jumlah / _daftarUlasan.length;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 5),
                  child: Row(
                    children: [
                      Text(
                        '$bintangKe',
                        style: const TextStyle(
                          fontSize: 11,
                          color: _textMuted,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.star_rounded,
                          color: _goldAccent, size: 11),
                      const SizedBox(width: 6),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: persen,
                            backgroundColor: _bgPage,
                            valueColor:
                                const AlwaysStoppedAnimation(_goldAccent),
                            minHeight: 7,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      SizedBox(
                        width: 18,
                        child: Text(
                          '$jumlah',
                          style: const TextStyle(
                            fontSize: 11,
                            color: _textMuted,
                            fontWeight: FontWeight.w600,
                          ),
                          textAlign: TextAlign.right,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  // ── Kartu ulasan ──────────────────────────────────────────
  Widget _kartuUlasan(UlasanModel ulasan) {
    final initial =
        ulasan.namaUser.isNotEmpty ? ulasan.namaUser[0].toUpperCase() : 'U';

    // Format waktu
    final now = DateTime.now();
    final diff = now.difference(ulasan.createdAt);
    String waktuLabel;
    if (diff.inMinutes < 1) {
      waktuLabel = 'Baru saja';
    } else if (diff.inHours < 1) {
      waktuLabel = '${diff.inMinutes} menit lalu';
    } else if (diff.inDays < 1) {
      waktuLabel = '${diff.inHours} jam lalu';
    } else if (diff.inDays < 7) {
      waktuLabel = '${diff.inDays} hari lalu';
    } else {
      waktuLabel =
          '${ulasan.createdAt.day}/${ulasan.createdAt.month}/${ulasan.createdAt.year}';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _surfaceCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _borderSubtle),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Avatar inisial
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [_ctaGreen, _primaryGreen],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  initial,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // Nama + bintang
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ulasan.namaUser,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: _primaryGreen,
                        fontSize: 14,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: List.generate(
                          5,
                          (i) => Icon(
                                i < ulasan.rating.round()
                                    ? Icons.star_rounded
                                    : Icons.star_outline_rounded,
                                size: 14,
                                color: _goldAccent,
                              )),
                    ),
                  ],
                ),
              ),

              // Waktu
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: _bgPage,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: _borderSubtle),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.schedule_rounded,
                        size: 10, color: _textMuted),
                    const SizedBox(width: 3),
                    Text(
                      waktuLabel,
                      style: const TextStyle(
                        fontSize: 10,
                        color: _textMuted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Divider(height: 1, thickness: 0.8, color: _borderSubtle),
          const SizedBox(height: 10),
          Text(
            ulasan.isiUlasan,
            style: TextStyle(
              color: Colors.grey[700],
              fontSize: 13,
              height: 1.55,
            ),
          ),
        ],
      ),
    );
  }

  // ── Empty state ───────────────────────────────────────────
  Widget _tampilKosong() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 90,
            height: 90,
            decoration: BoxDecoration(
              color: _goldAccent.withOpacity(0.08),
              shape: BoxShape.circle,
              border: Border.all(
                color: _goldAccent.withOpacity(0.20),
                width: 1.5,
              ),
            ),
            child: Icon(
              Icons.star_outline_rounded,
              size: 44,
              color: _goldAccent.withOpacity(0.5),
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Belum ada ulasan',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: _primaryGreen,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Jadilah yang pertama memberi ulasan!',
            style: TextStyle(color: _textMuted, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
