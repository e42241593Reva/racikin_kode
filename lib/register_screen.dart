import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  static const Color primaryGreen = Color(0xFF1A4229);
  static const Color ctaGreen = Color(0xFF69A939);

  bool _setujuSyarat = false;
  bool _sembunyiSandi = true;
  bool _sembunyiKonfirmasi = true;

  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _nohpController = TextEditingController();
  final _sandiController = TextEditingController();
  final _konfirmasiSandiController = TextEditingController();

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _nohpController.dispose();
    _sandiController.dispose();
    _konfirmasiSandiController.dispose();
    super.dispose();
  }

  Future<void> _daftarSekarang() async {
    if (!_formKey.currentState!.validate() || !_setujuSyarat) {
      if (!_setujuSyarat) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Harap setujui syarat & ketentuan'),
          ),
        );
      }
      return;
    }

    try {
      final credential =
          await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _sandiController.text.trim(),
      );

      await FirebaseFirestore.instance
          .collection('users')
          .doc(credential.user!.uid)
          .set({
        'username': _usernameController.text.trim(),
        'email': _emailController.text.trim(),
        'noHp': _nohpController.text.trim(),
        'fotoProfil': '',
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => LoginScreen(
            emailTerdaftar: _emailController.text.trim(),
            usernameTerdaftar: _usernameController.text.trim(),
          ),
        ),
        (route) => false,
      );
    } on FirebaseAuthException catch (e) {
      String pesan = 'Pendaftaran gagal';

      if (e.code == 'email-already-in-use') {
        pesan = 'Email sudah terdaftar';
      }

      if (e.code == 'weak-password') {
        pesan = 'Kata sandi minimal 6 karakter';
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(pesan),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final waveH = size.height * 0.26;

    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          // ================= HEADER =================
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
                  Positioned(
                    top: -30,
                    left: -30,
                    child: Container(
                      width: 110,
                      height: 110,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.06),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  Positioned(
                    top: -10,
                    right: -20,
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.05),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    bottom: waveH * 0.18,
                    child: SafeArea(
                      bottom: false,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Row(
                          children: [
                            GestureDetector(
                              onTap: () => Navigator.pop(context),
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.18),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: Colors.white.withOpacity(0.25),
                                  ),
                                ),
                                child: const Icon(
                                  Icons.arrow_back,
                                  color: Colors.white,
                                  size: 18,
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                RichText(
                                  text: const TextSpan(
                                    children: [
                                      TextSpan(
                                        text: 'Racik',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 24,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                      TextSpan(
                                        text: '.In',
                                        style: TextStyle(
                                          color: primaryGreen,
                                          fontSize: 24,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  'Bahan Segar, Masakan Lezat',
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.7),
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ================= FORM =================
          Positioned(
            top: waveH - 2,
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              color: Colors.white,
              child: SafeArea(
                top: false,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(28, 18, 28, 20),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Buat Akun Baru ✨',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: primaryGreen,
                          ),
                        ),

                        const SizedBox(height: 2),

                        Text(
                          'Daftar dan mulai meracik hidangan favorit Anda.',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[500],
                          ),
                        ),

                        const SizedBox(height: 18),

                        // username
                        _inputField(
                          controller: _usernameController,
                          hint: 'Username',
                          icon: Icons.person_outline_rounded,
                          validator: (v) =>
                              v == null || v.isEmpty ? 'Wajib diisi' : null,
                        ),

                        const SizedBox(height: 12),

                        // email
                        _inputField(
                          controller: _emailController,
                          hint: 'Email',
                          icon: Icons.alternate_email,
                          inputType: TextInputType.emailAddress,
                          validator: (v) {
                            if (v == null || v.isEmpty) {
                              return 'Wajib diisi';
                            }

                            if (!v.contains('@')) {
                              return 'Format email tidak valid';
                            }

                            return null;
                          },
                        ),

                        const SizedBox(height: 12),

                        // nomor hp
                        _inputField(
                          controller: _nohpController,
                          hint: 'Nomor HP',
                          icon: Icons.phone_outlined,
                          inputType: TextInputType.phone,
                          validator: (v) {
                            if (v == null || v.isEmpty) {
                              return 'Wajib diisi';
                            }

                            if (v.length < 10) {
                              return 'Nomor HP tidak valid';
                            }

                            return null;
                          },
                        ),

                        const SizedBox(height: 12),

                        // password
                        _inputField(
                          controller: _sandiController,
                          hint: 'Kata Sandi',
                          icon: Icons.lock_outline_rounded,
                          obscure: _sembunyiSandi,
                          suffixIcon: IconButton(
                            icon: Icon(
                              _sembunyiSandi
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              color: Colors.grey[400],
                              size: 18,
                            ),
                            onPressed: () => setState(
                              () => _sembunyiSandi = !_sembunyiSandi,
                            ),
                          ),
                          validator: (v) {
                            if (v == null || v.isEmpty) {
                              return 'Wajib diisi';
                            }

                            if (v.length < 6) {
                              return 'Min. 6 karakter';
                            }

                            return null;
                          },
                        ),

                        const SizedBox(height: 12),

                        // konfirmasi password
                        _inputField(
                          controller: _konfirmasiSandiController,
                          hint: 'Konfirmasi Kata Sandi',
                          icon: Icons.lock_clock_outlined,
                          obscure: _sembunyiKonfirmasi,
                          suffixIcon: IconButton(
                            icon: Icon(
                              _sembunyiKonfirmasi
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              color: Colors.grey[400],
                              size: 18,
                            ),
                            onPressed: () => setState(
                              () => _sembunyiKonfirmasi = !_sembunyiKonfirmasi,
                            ),
                          ),
                          validator: (v) {
                            if (v == null || v.isEmpty) {
                              return 'Wajib diisi';
                            }

                            if (v != _sandiController.text) {
                              return 'Tidak cocok';
                            }

                            return null;
                          },
                        ),

                        const SizedBox(height: 14),

                        // checkbox
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: 20,
                              height: 20,
                              child: Checkbox(
                                value: _setujuSyarat,
                                activeColor: ctaGreen,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                materialTapTargetSize:
                                    MaterialTapTargetSize.shrinkWrap,
                                onChanged: (val) => setState(
                                  () => _setujuSyarat = val!,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            const Expanded(
                              child: Text(
                                'Saya menyetujui Syarat & Ketentuan serta Kebijakan Privasi.',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.black45,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),

                        // tombol daftar
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryGreen,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: _daftarSekarang,
                            child: const Text(
                              'Daftar Sekarang',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 24),

                        Center(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Sudah punya akun?  ',
                                style: TextStyle(
                                  color: Colors.grey[500],
                                  fontSize: 13,
                                ),
                              ),
                              GestureDetector(
                                onTap: () => Navigator.pop(context),
                                child: const Text(
                                  'Masuk',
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

                        const SizedBox(height: 14),

                        Center(
                          child: Text(
                            '© 2024 Racik.In Indonesia',
                            style: TextStyle(
                              color: Colors.grey[300],
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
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
    TextInputType inputType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      keyboardType: inputType,
      style: const TextStyle(
        fontSize: 13,
        color: Color(0xFF1A4229),
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
          color: Colors.grey[400],
          fontSize: 13,
        ),
        prefixIcon: Icon(
          icon,
          color: Colors.grey[400],
          size: 18,
        ),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: const Color(0xFFF7F7F2),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: Colors.grey.shade200,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: ctaGreen,
            width: 1.5,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: Colors.red,
            width: 1.5,
          ),
        ),
        errorStyle: const TextStyle(
          fontSize: 10,
          height: 1,
        ),
      ),
      validator: validator,
    );
  }
}

// ================= WAVE CLIPPER =================

class _WaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();

    path.lineTo(0, size.height - 45);

    path.cubicTo(
      size.width * 0.10,
      size.height - 5,
      size.width * 0.30,
      size.height + 15,
      size.width * 0.50,
      size.height - 18,
    );

    path.cubicTo(
      size.width * 0.70,
      size.height - 55,
      size.width * 0.88,
      size.height - 10,
      size.width,
      size.height - 30,
    );

    path.lineTo(size.width, 0);

    path.close();

    return path;
  }

  @override
  bool shouldReclip(_WaveClipper old) => false;
}
