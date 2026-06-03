import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class Produk {
  final String id;
  final String nama;
  final int harga;
  final String kategori;
  final String porsi;
  final String deskripsi;
  final List<String> bahan;
  final List<String> bumbu;
  final List<String> caraMasak;
  final String? fotoProduk;
  final Map<String, int> nilaiGizi;

  Produk({
    required this.id,
    required this.nama,
    required this.harga,
    required this.kategori,
    this.porsi = '2-3 Orang',
    this.deskripsi = '',
    this.bahan = const [],
    this.bumbu = const [],
    this.caraMasak = const [],
    this.fotoProduk,
    this.nilaiGizi = const {},
  });

  factory Produk.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;

    debugPrint('KEYS: ${d.keys.toList()}');

    int bacaHarga() {
      final h = d['Harga'] ?? d['harga'] ?? d['HARGA'] ?? 0;
      if (h is int) return h;
      if (h is double) return h.toInt();
      if (h is String) return int.tryParse(h.trim()) ?? 0;
      return 0;
    }

    String? bacaFoto() {
      return d['Foto'] ??
          d['fotoProduk'] ??
          d['foto'] ??
          d['FotoProduk'] ??
          d['image'] ??
          d['gambar'] ??
          null;
    }

    List<String> bacaList(List<String> keys) {
      for (final key in keys) {
        final val = d[key];
        if (val != null && val is List && val.isNotEmpty) {
          return val.map((e) => e.toString()).toList();
        }
      }
      return [];
    }

    List<String> bacaCaraMasak() {
      final keys = [
        'Cara Memasak',
        'Cara memasak',
        'cara memasak',
        'CaraMemasak',
        'caraMemasak',
        'caraMasak',
        'CaraMasak',
        'cara_masak',
        'langkah',
        'Langkah',
        'steps',
      ];
      return bacaList(keys);
    }

    Map<String, int> bacaNilaiGizi() {
      final n = d['Nilai Gizi'] ??
          d['nilai gizi'] ?? // ✅ TAMBAHAN
          d['nilaiGizi'] ??
          d['NilaiGizi'] ??
          d['nilai_gizi'];

      if (n != null && n is Map) {
        int toInt(dynamic val) {
          if (val == null) return 0;
          if (val is int) return val;
          if (val is double) return val.round();
          if (val is String) {
            final s = val.trim();
            if (s.isEmpty) return 0;
            return int.tryParse(s) ?? double.tryParse(s)?.round() ?? 0;
          }
          return 0;
        }

        return {
          'protein': toInt(n['Protein'] ?? n['protein'] ?? 0),
          'karbo': toInt(n['Karbo'] ?? n['karbo'] ?? 0),
          'lemak': toInt(n['Lemak'] ?? n['lemak'] ?? 0),
          'kalori': toInt(n['Kalori'] ?? n['kalori'] ?? 0),
        };
      }
      return {'protein': 0, 'karbo': 0, 'lemak': 0, 'kalori': 0};
    }

    return Produk(
      id: doc.id,
      nama: d['Nama'] ?? d['nama'] ?? d['NAMA'] ?? '',
      harga: bacaHarga(),
      kategori: d['Kategori'] ?? d['kategori'] ?? d['KATEGORI'] ?? '',
      porsi: d['Porsi'] ?? d['porsi'] ?? '2-3 Orang',
      deskripsi: d['Deskripsi'] ?? d['deskripsi'] ?? '',
      bahan: bacaList(['Bahan', 'bahan', 'BAHAN']),
      bumbu: bacaList(['Bumbu', 'bumbu', 'BUMBU']),
      caraMasak: bacaCaraMasak(),
      fotoProduk: bacaFoto(),
      nilaiGizi: bacaNilaiGizi(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'Nama': nama,
      'Harga': harga,
      'Kategori': kategori,
      'Porsi': porsi,
      'Deskripsi': deskripsi,
      'Bahan': bahan,
      'Bumbu': bumbu,
      'Cara Memasak': caraMasak,
      'Foto': fotoProduk,
      'Nilai Gizi': nilaiGizi,
    };
  }
}

class MenuService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;
  static const String _koleksi = 'menu';

  static Stream<List<Produk>> streamSemuaMenu() {
    return _db.collection(_koleksi).snapshots().map((snapshot) {
      debugPrint('Firebase: ${snapshot.docs.length} dokumen');
      return snapshot.docs.map((doc) => Produk.fromFirestore(doc)).toList();
    });
  }

  static Future<List<Produk>> ambilSemuaMenu() async {
    final snapshot = await _db.collection(_koleksi).get();
    return snapshot.docs.map((doc) => Produk.fromFirestore(doc)).toList();
  }

  static Future<void> tambahMenu(Produk produk) async {
    await _db.collection(_koleksi).add(produk.toFirestore());
  }

  static Future<void> editMenu(String id, Produk produk) async {
    await _db.collection(_koleksi).doc(id).update(produk.toFirestore());
  }

  static Future<void> hapusMenu(String id) async {
    await _db.collection(_koleksi).doc(id).delete();
  }
}
