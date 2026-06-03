import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'register_screen.dart';
import 'main_navigation.dart';
import 'user_session.dart';

class LoginScreen extends StatefulWidget {
  final String? emailTerdaftar;
  final String? usernameTerdaftar;

  const LoginScreen({super.key, this.emailTerdaftar, this.usernameTerdaftar});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _rememberMe = false;
  bool _sembunyikanSandi = true;

  static const Color primaryGreen = Color(0xFF1A4229);
  static const Color ctaGreen = Color(0xFF69A939);

  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _sandiController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.emailTerdaftar != null) {
      _emailController.text = widget.emailTerdaftar!;
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _sandiController.dispose();
    super.dispose();
  }

  Future<void> _masuk() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _sandiController.text.trim(),
      );

      await SesiPengguna().muatProfil();
      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const MainNavigation()),
        (route) => false,
      );
    } on FirebaseAuthException catch (e) {
      String pesan = 'Login gagal';
      if (e.code == 'user-not-found') pesan = 'Akun tidak ditemukan';
      if (e.code == 'wrong-password') pesan = 'Kata sandi salah';
      if (e.code == 'invalid-credential') pesan = 'Email atau kata sandi salah';
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(pesan), backgroundColor: Colors.red));
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final waveH = size.height * 0.40;

    return Scaffold(
      backgroundColor: Colors.white,
      // false supaya layout tidak bergeser saat keyboard muncul
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          // ══════════════════════════════
          // WAVE HEADER
          // ══════════════════════════════
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SizedBox(
              height: waveH,
              child: Stack(
                children: [
                  ClipPath(
                    clipper: _WaveClipper(),
                    child: Container(
                      height: waveH,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Color(0xFF69A939),
                            Color(0xFF4A8A25),
                            Color(0xFF2E6B10),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                    ),
                  ),

                  // dekorasi lingkaran
                  Positioned(
                    top: -40,
                    left: -40,
                    child: Container(
                      width: 150,
                      height: 150,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.06),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  Positioned(
                    top: -15,
                    right: -25,
                    child: Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.05),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),

                  // konten header
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    bottom: waveH * 0.22,
                    child: SafeArea(
                      bottom: false,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // ── LOGO ──
                          // Ganti dengan logo kamu:
                          // Image.asset('assets/logo.png', width: 62, height: 62)
                          Container(
                            width: 62,
                            height: 62,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.15),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white.withOpacity(0.3),
                                width: 1.5,
                              ),
                            ),
                            child: Center(
                              child: Image.network(
                                'https://res.cloudinary.com/dnajffsr6/image/upload/v1778592424/SATU_FOTO_AJA_ANJIR_ITU_KAN_ADA_3_2_hzbzp3.png',
                                height: 120,
                              ),
                            ),
                          ),

                          SizedBox(height: 12),

                          RichText(
                            text: const TextSpan(
                              children: [
                                TextSpan(
                                  text: 'Racik',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 30,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                TextSpan(
                                  text: '.In',
                                  style: TextStyle(
                                    color: primaryGreen,
                                    fontSize: 30,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 4),
                          Text(
                            'Bahan Segar, Masakan Lezat',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.7),
                              fontSize: 12,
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

          // ══════════════════════════════
          // FORM — fixed di bawah, tidak scroll
          // ══════════════════════════════
          Positioned(
            top: waveH - 2,
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(28, 22, 28, 0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // sapaan
                    const Text(
                      'Selamat Datang Kembali 👋',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: primaryGreen,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Masuk untuk melanjutkan pesanan Anda.',
                      style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                    ),

                    // notif akun baru
                    if (widget.emailTerdaftar != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 9),
                        decoration: BoxDecoration(
                          color: ctaGreen.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: ctaGreen.withOpacity(0.25)),
                        ),
                        child: Row(children: [
                          const Icon(Icons.check_circle_outline,
                              color: ctaGreen, size: 15),
                          const SizedBox(width: 8),
                          Text(
                            'Akun berhasil dibuat! Silakan masuk.',
                            style: TextStyle(
                                color: Colors.green[800], fontSize: 12),
                          ),
                        ]),
                      ),
                    ],

                    const SizedBox(height: 20),

                    // email
                    _inputField(
                      controller: _emailController,
                      hint: 'Username atau Email',
                      icon: Icons.alternate_email,
                      validator: (v) =>
                          v == null || v.isEmpty ? 'Email wajib diisi' : null,
                    ),

                    const SizedBox(height: 12),

                    // kata sandi
                    _inputField(
                      controller: _sandiController,
                      hint: 'Kata Sandi',
                      icon: Icons.lock_outline_rounded,
                      obscure: _sembunyikanSandi,
                      suffixIcon: IconButton(
                        icon: Icon(
                          _sembunyikanSandi
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: Colors.grey[400],
                          size: 20,
                        ),
                        onPressed: () => setState(
                            () => _sembunyikanSandi = !_sembunyikanSandi),
                      ),
                      validator: (v) => v == null || v.isEmpty
                          ? 'Kata sandi wajib diisi'
                          : null,
                    ),

                    const SizedBox(height: 10),

                    // ingat saya + lupa sandi
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(children: [
                          SizedBox(
                            width: 20,
                            height: 20,
                            child: Checkbox(
                              value: _rememberMe,
                              activeColor: ctaGreen,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(4)),
                              materialTapTargetSize:
                                  MaterialTapTargetSize.shrinkWrap,
                              onChanged: (val) =>
                                  setState(() => _rememberMe = val!),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text('Ingat saya',
                              style: TextStyle(
                                  fontSize: 12, color: Colors.grey[600])),
                        ]),
                        GestureDetector(
                          onTap: () {},
                          child: const Text(
                            'Lupa sandi?',
                            style: TextStyle(
                              color: ctaGreen,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 22),

                    // tombol masuk
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryGreen,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: _masuk,
                        child: const Text(
                          'Masuk',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),

                    // spacer mendorong link daftar ke bawah
                    const Spacer(),

                    Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('Belum punya akun?  ',
                              style: TextStyle(
                                  color: Colors.grey[500], fontSize: 13)),
                          GestureDetector(
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const RegisterScreen()),
                            ),
                            child: const Text(
                              'Daftar',
                              style: TextStyle(
                                color: ctaGreen,
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),

                    Center(
                      child: Text(
                        '© 2024 Racik.In Indonesia',
                        style: TextStyle(color: Colors.grey[300], fontSize: 11),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _inputField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool obscure = false,
    Widget? suffixIcon,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      style: const TextStyle(fontSize: 14, color: Color(0xFF1A4229)),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
        prefixIcon: Icon(icon, color: Colors.grey[400], size: 20),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: const Color(0xFFF7F7F2),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: ctaGreen, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red, width: 1.5),
        ),
      ),
      validator: validator,
    );
  }
}

// ══════════════════════════════════════════
// WAVE CLIPPER
// ══════════════════════════════════════════
class _WaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height - 55);

    path.cubicTo(
      size.width * 0.10,
      size.height - 10,
      size.width * 0.30,
      size.height + 18,
      size.width * 0.50,
      size.height - 22,
    );

    path.cubicTo(
      size.width * 0.70,
      size.height - 65,
      size.width * 0.88,
      size.height - 12,
      size.width,
      size.height - 38,
    );

    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(_WaveClipper old) => false;
}
