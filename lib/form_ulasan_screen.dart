import 'package:flutter/material.dart';
import 'ulasan_model.dart';
import 'ulasan_service.dart';

class FormUlasanScreen extends StatefulWidget {
  const FormUlasanScreen({super.key});

  @override
  State<FormUlasanScreen> createState() => _FormUlasanScreenState();
}

class _FormUlasanScreenState extends State<FormUlasanScreen> {
  // ── Palette (sama dengan NotificationScreen) ──────────────
  static const Color _primaryGreen = Color(0xFF1A4229);
  static const Color _ctaGreen = Color(0xFF69A939);
  static const Color _bgWhite = Color(0xFFFFFFFF);
  static const Color _surfaceCard = Color(0xFFF8FAF6);
  static const Color _borderSubtle = Color(0xFFE4EDE2);
  static const Color _textMuted = Color(0xFF8FA396);
  static const Color _badgeBg = Color(0xFFEBF6E1);
  // ──────────────────────────────────────────────────────────

  final _formKey = GlobalKey<FormState>();
  final _namaCtrl = TextEditingController();
  final _ulasanCtrl = TextEditingController();
  double _rating = 5;
  bool _isLoading = false;

  @override
  void dispose() {
    _namaCtrl.dispose();
    _ulasanCtrl.dispose();
    super.dispose();
  }

  // ── Kirim ke Firestore ────────────────────────────────────
  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final ulasan = UlasanModel(
        namaUser: _namaCtrl.text.trim(),
        isiUlasan: _ulasanCtrl.text.trim(),
        rating: _rating,
        createdAt: DateTime.now(),
      );

      await UlasanService().simpanUlasan(ulasan);

      if (!mounted) return;
      _showSuccessSnackbar();
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      _showErrorSnackbar(e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showSuccessSnackbar() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: _ctaGreen,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        content: const Row(
          children: [
            Icon(Icons.check_circle_rounded, color: Colors.white, size: 18),
            SizedBox(width: 8),
            Text(
              'Ulasan berhasil dikirim!',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showErrorSnackbar(String pesan) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.redAccent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        content: Text(
          'Gagal: $pesan',
          style: const TextStyle(color: Colors.white),
        ),
      ),
    );
  }

  // ── Build ─────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgWhite,

      // ═══════════════ APPBAR ═══════════════
      appBar: AppBar(
        backgroundColor: _bgWhite,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: _primaryGreen),
        titleSpacing: 0,
        title: Row(
          children: [
            Container(
              width: 4,
              height: 32,
              margin: const EdgeInsets.only(right: 10),
              decoration: BoxDecoration(
                color: _ctaGreen,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Tulis Ulasan',
                  style: TextStyle(
                    color: _primaryGreen,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                Text(
                  'Bagikan pengalaman Anda',
                  style: TextStyle(
                    color: _textMuted,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: _borderSubtle),
        ),
      ),

      // ═══════════════ BODY ═══════════════
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
          children: [
            // ── Nama ──────────────────────────────
            _SectionLabel(label: 'Nama Anda'),
            const SizedBox(height: 8),
            _InputField(
              controller: _namaCtrl,
              hint: 'Contoh: Budi Santoso',
              icon: Icons.person_outline_rounded,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Nama wajib diisi' : null,
            ),

            const SizedBox(height: 20),

            // ── Rating bintang ────────────────────
            _SectionLabel(label: 'Rating'),
            const SizedBox(height: 10),
            _StarRating(
              value: _rating,
              onChanged: (v) => setState(() => _rating = v),
            ),

            const SizedBox(height: 20),

            // ── Isi ulasan ────────────────────────
            _SectionLabel(label: 'Ulasan'),
            const SizedBox(height: 8),
            _InputField(
              controller: _ulasanCtrl,
              hint: 'Ceritakan pengalaman belanja Anda...',
              icon: Icons.chat_bubble_outline_rounded,
              maxLines: 4,
              validator: (v) => (v == null || v.trim().length < 10)
                  ? 'Ulasan minimal 10 karakter'
                  : null,
            ),

            const SizedBox(height: 32),

            // ── Tombol kirim ──────────────────────
            _SubmitButton(
              isLoading: _isLoading,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════
// Widget-widget pendukung
// ═══════════════════════════════════════════════

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: const TextStyle(
        color: _FormUlasanScreenState._primaryGreen,
        fontSize: 13,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.1,
      ),
    );
  }
}

class _InputField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final int maxLines;
  final String? Function(String?)? validator;

  const _InputField({
    required this.controller,
    required this.hint,
    required this.icon,
    this.maxLines = 1,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      validator: validator,
      style: const TextStyle(
        color: _FormUlasanScreenState._primaryGreen,
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
          color: _FormUlasanScreenState._textMuted,
          fontSize: 13.5,
        ),
        prefixIcon: Padding(
          padding: const EdgeInsets.only(left: 14, right: 10),
          child: Icon(
            icon,
            color: _FormUlasanScreenState._ctaGreen,
            size: 20,
          ),
        ),
        prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
        filled: true,
        fillColor: _FormUlasanScreenState._surfaceCard,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: _FormUlasanScreenState._borderSubtle,
            width: 1,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: _FormUlasanScreenState._borderSubtle,
            width: 1,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: _FormUlasanScreenState._ctaGreen,
            width: 1.5,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1.2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
        ),
      ),
    );
  }
}

class _StarRating extends StatelessWidget {
  final double value;
  final ValueChanged<double> onChanged;

  const _StarRating({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: _FormUlasanScreenState._surfaceCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _FormUlasanScreenState._borderSubtle,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // Bintang 1–5
          ...List.generate(5, (i) {
            final starVal = i + 1.0;
            return GestureDetector(
              onTap: () => onChanged(starVal),
              child: Padding(
                padding: const EdgeInsets.only(right: 6),
                child: Icon(
                  starVal <= value
                      ? Icons.star_rounded
                      : Icons.star_outline_rounded,
                  color: starVal <= value
                      ? const Color(0xFFC9A84C)
                      : _FormUlasanScreenState._textMuted,
                  size: 32,
                ),
              ),
            );
          }),
          const SizedBox(width: 8),
          // Label rating
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: _FormUlasanScreenState._badgeBg,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '${value.toInt()} / 5',
              style: const TextStyle(
                color: _FormUlasanScreenState._ctaGreen,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SubmitButton extends StatelessWidget {
  final bool isLoading;
  final VoidCallback onPressed;

  const _SubmitButton({required this.isLoading, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: _FormUlasanScreenState._ctaGreen,
          foregroundColor: Colors.white,
          disabledBackgroundColor:
              _FormUlasanScreenState._ctaGreen.withOpacity(0.5),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: isLoading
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
    );
  }
}
