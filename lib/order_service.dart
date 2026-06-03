import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'order_model.dart';

class OrderService {
  static final OrderService _instance = OrderService._internal();
  factory OrderService() => _instance;
  OrderService._internal();

  final CollectionReference _col =
      FirebaseFirestore.instance.collection('pesanan');

  // ── Ambil UID user yang sedang login ──────────────────────
  String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  // ── Simpan pesanan baru → return ID dokumen ───────────────
  Future<String> simpanPesanan(RiwayatPesanan pesanan) async {
    final doc = await _col.add(pesanan.toMap());
    return doc.id;
  }

  // ── Ambil semua pesanan milik user yang login ─────────────
  Future<List<RiwayatPesanan>> ambilPesananSaya() async {
    if (_uid == null) return [];

    final snap = await _col
        .where('userId', isEqualTo: _uid)
        .orderBy('waktuPesan', descending: true)
        .get();

    return snap.docs
        .map((d) => RiwayatPesanan.fromMap(
              d.id,
              d.data() as Map<String, dynamic>,
            ))
        .toList();
  }

  // ── Stream realtime pesanan milik user yang login ─────────
  Stream<List<RiwayatPesanan>> streamPesananSaya() {
    if (_uid == null) return const Stream.empty();

    return _col
        .where('userId', isEqualTo: _uid)
        .orderBy('waktuPesan', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => RiwayatPesanan.fromMap(
                  d.id,
                  d.data() as Map<String, dynamic>,
                ))
            .toList());
  }

  // ── Ambil satu pesanan by ID ──────────────────────────────
  Future<RiwayatPesanan?> ambilPesananById(String id) async {
    final doc = await _col.doc(id).get();
    if (!doc.exists) return null;
    return RiwayatPesanan.fromMap(doc.id, doc.data() as Map<String, dynamic>);
  }

  // ── Update status pesanan (untuk admin/testing) ───────────
  Future<void> updateStatus(String id, StatusPesanan status) async {
    await _col.doc(id).update({'statusSaatIni': status.value});
  }
}
