import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SesiPengguna {
  static final SesiPengguna _instance = SesiPengguna._internal();
  factory SesiPengguna() => _instance;
  SesiPengguna._internal();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Cache lokal supaya tidak perlu async setiap saat
  String _username = '';
  String _email = '';
  String _noHp = '';
  String _fotoProfil = '';
  List<AlamatModel> daftarAlamat = [];

  // Getter (sama seperti sebelumnya, bisa dipakai langsung)
  String get username => _username;
  String get email => _email;
  String get noHp => _noHp;
  String get fotoProfil => _fotoProfil;
  bool get sudahLogin => _auth.currentUser != null;

  // Muat data dari Firestore ke cache lokal
  Future<void> muatProfil() async {
    final user = _auth.currentUser;
    if (user == null) return;
    final doc = await _db.collection('users').doc(user.uid).get();
    if (doc.exists) {
      final data = doc.data()!;
      _username = data['username'] ?? '';
      _email = data['email'] ?? '';
      _noHp = data['noHp'] ?? '';
      _fotoProfil = data['fotoProfil'] ?? '';
    }
  }

  // Simpan perubahan profil ke Firestore
  Future<void> simpanProfil({
    required String username,
    required String email,
    required String noHp,
  }) async {
    final user = _auth.currentUser;
    if (user == null) return;
    _username = username;
    _email = email;
    _noHp = noHp;
    await _db.collection('users').doc(user.uid).update({
      'username': username,
      'email': email,
      'noHp': noHp,
    });
  }

  // Logout + bersihkan cache
  Future<void> reset() async {
    _username = '';
    _email = '';
    _noHp = '';
    _fotoProfil = '';
    daftarAlamat = [];
    await _auth.signOut();
  }

  AlamatModel? get alamatUtama {
    if (daftarAlamat.isEmpty) return null;
    return daftarAlamat.firstWhere(
      (a) => a.isUtama,
      orElse: () => daftarAlamat.first,
    );
  }
}

class AlamatModel {
  String tag;
  String namaPenerima;
  String noTelp;
  String alamatLengkap;
  String kota;
  String kodePos;
  bool isUtama;

  AlamatModel({
    required this.tag,
    required this.namaPenerima,
    required this.noTelp,
    required this.alamatLengkap,
    required this.kota,
    required this.kodePos,
    this.isUtama = false,
  });
}
