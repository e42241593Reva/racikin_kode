import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class LokasiManager {
  static final LokasiManager _instance = LokasiManager._internal();
  factory LokasiManager() => _instance;
  LokasiManager._internal();

  KotaOutlet? _kotaDipilih;
  bool _terjangkau = false;
  bool _sudahTampilIzin = false;
  bool _sudahDitanya = false;

  // Hasil reverse geocoding
  String _namaLokasi = ''; // contoh: "Kecamatan Wonosari"
  String _alamatUser = ''; // contoh: "Jl. Melati, Wonosari, Bondowoso"
  double? _latUser;
  double? _lngUser;

  KotaOutlet? get kotaDipilih => _kotaDipilih;
  bool get sudahPilihLokasi => _kotaDipilih != null;
  bool get terjangkau => _terjangkau;
  bool get sudahTampilIzin => _sudahTampilIzin;
  bool get sudahDitanya => _sudahDitanya;
  String get namaLokasi => _namaLokasi;
  String get alamatUser => _alamatUser;
  double? get latUser => _latUser;
  double? get lngUser => _lngUser;

  void tandaiSudahIzin() => _sudahTampilIzin = true;
  void tandaiSudahDitanya() => _sudahDitanya = true;

  void pilihKota(KotaOutlet kota) {
    _kotaDipilih = kota;
    _terjangkau = true;
  }

  void reset() {
    _kotaDipilih = null;
    _terjangkau = false;
    _sudahTampilIzin = false;
    _sudahDitanya = false;
    _namaLokasi = '';
    _alamatUser = '';
    _latUser = null;
    _lngUser = null;
  }

  Future<LokasiStatus> cekGPS() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return LokasiStatus.layananMati;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return LokasiStatus.izinDitolak;
    }

    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
      );

      _latUser = position.latitude;
      _lngUser = position.longitude;

      await _reverseGeocode(position.latitude, position.longitude);

      // ── Simpan ke Firestore ──────────────────────────────
      await _simpanLokasiKeFirestore(position.latitude, position.longitude);

      for (final kota in daftarKota) {
        final jarak = Geolocator.distanceBetween(
          position.latitude,
          position.longitude,
          kota.lat,
          kota.lng,
        );
        if (jarak <= kota.radius) {
          _kotaDipilih = kota;
          _terjangkau = true;
          return LokasiStatus.terjangkau;
        }
      }

      _terjangkau = false;
      return LokasiStatus.diluarJangkauan;
    } catch (e) {
      return LokasiStatus.gagal;
    }
  }

  Future<void> _reverseGeocode(double lat, double lng) async {
    try {
      final placemarks = await placemarkFromCoordinates(lat, lng);
      if (placemarks.isNotEmpty) {
        final p = placemarks.first;

        // Nama singkat (kecamatan / kelurahan)
        _namaLokasi = p.subLocality?.isNotEmpty == true
            ? p.subLocality!
            : p.locality?.isNotEmpty == true
                ? p.locality!
                : '';

        // Alamat lengkap (jalan + kelurahan + kota)
        final bagian = [
          if (p.street?.isNotEmpty == true) p.street,
          if (p.subLocality?.isNotEmpty == true) p.subLocality,
          if (p.locality?.isNotEmpty == true) p.locality,
          if (p.subAdministrativeArea?.isNotEmpty == true)
            p.subAdministrativeArea,
        ];
        _alamatUser = bagian.join(', ');
      }
    } catch (_) {
      _namaLokasi = '';
      _alamatUser = '';
    }
  }

  // ── Simpan koordinat + alamat ke Firestore ───────────────
  Future<void> _simpanLokasiKeFirestore(double lat, double lng) async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return;

      await FirebaseFirestore.instance.collection('users').doc(uid).set(
        {
          'lokasi': {
            'lat': lat,
            'lng': lng,
            'namaLokasi': _namaLokasi,
            'alamatUser': _alamatUser,
            'updatedAt': DateTime.now().toIso8601String(),
          },
        },
        SetOptions(merge: true), // tidak menimpa field lain di dokumen user
      );
    } catch (_) {
      // Gagal simpan lokasi tidak perlu crash app
    }
  }
}

enum LokasiStatus {
  terjangkau,
  diluarJangkauan,
  layananMati,
  izinDitolak,
  gagal,
}

class KotaOutlet {
  final String id;
  final String nama;
  final String provinsi;
  final String namaOutlet;
  final String alamatOutlet;
  final String jamBuka;
  final double lat;
  final double lng;
  final double radius;

  const KotaOutlet({
    required this.id,
    required this.nama,
    required this.provinsi,
    required this.namaOutlet,
    required this.alamatOutlet,
    required this.jamBuka,
    required this.lat,
    required this.lng,
    this.radius = 25000,
  });
}

const List<KotaOutlet> daftarKota = [
  KotaOutlet(
    id: 'bondowoso',
    nama: 'Bondowoso',
    provinsi: 'Jawa Timur',
    namaOutlet: 'Racik.In Alun-Alun',
    alamatOutlet: 'Jl. Letnan Karsono No. 08, Bondowoso',
    jamBuka: '04:00 - 20:00 WIB',
    lat: -7.9074,
    lng: 113.8228,
    radius: 25000,
  ),
];
