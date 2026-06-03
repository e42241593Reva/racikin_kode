import 'package:cloud_firestore/cloud_firestore.dart';
import 'ulasan_model.dart';

class UlasanService {
  static final UlasanService _instance = UlasanService._internal();
  factory UlasanService() => _instance;
  UlasanService._internal();

  final CollectionReference _col =
      FirebaseFirestore.instance.collection('ulasan');

  /// Simpan ulasan baru → return ID dokumen
  Future<String> simpanUlasan(UlasanModel ulasan) async {
    final doc = await _col.add(ulasan.toMap());
    return doc.id;
  }

  /// Ambil semua ulasan, urut terbaru
  Future<List<UlasanModel>> ambilSemuaUlasan() async {
    final snap = await _col.orderBy('createdAt', descending: true).get();

    return snap.docs
        .map((d) => UlasanModel.fromMap(d.id, d.data() as Map<String, dynamic>))
        .toList();
  }

  /// Stream realtime (opsional)
  Stream<List<UlasanModel>> streamUlasan() {
    return _col.orderBy('createdAt', descending: true).snapshots().map((snap) =>
        snap.docs
            .map((d) =>
                UlasanModel.fromMap(d.id, d.data() as Map<String, dynamic>))
            .toList());
  }
}
