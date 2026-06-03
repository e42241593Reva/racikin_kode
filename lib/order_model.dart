enum StatusPesanan {
  menungguKonfirmasi,
  dikonfirmasi,
  diproses,
  dikirim,
  selesai,
}

extension StatusPesananExt on StatusPesanan {
  String get label {
    switch (this) {
      case StatusPesanan.menungguKonfirmasi:
        return 'Menunggu Konfirmasi';
      case StatusPesanan.dikonfirmasi:
        return 'Dikonfirmasi';
      case StatusPesanan.diproses:
        return 'Diproses';
      case StatusPesanan.dikirim:
        return 'Dikirim';
      case StatusPesanan.selesai:
        return 'Selesai';
    }
  }

  String get deskripsi {
    switch (this) {
      case StatusPesanan.menungguKonfirmasi:
        return 'Pesanan Anda sedang menunggu konfirmasi dari toko.';
      case StatusPesanan.dikonfirmasi:
        return 'Pesanan Anda telah dikonfirmasi oleh toko.';
      case StatusPesanan.diproses:
        return 'Pesanan Anda sedang disiapkan.';
      case StatusPesanan.dikirim:
        return 'Pesanan Anda sedang dalam perjalanan.';
      case StatusPesanan.selesai:
        return 'Pesanan Anda telah sampai. Terima kasih!';
    }
  }

  String get value {
    switch (this) {
      case StatusPesanan.menungguKonfirmasi:
        return 'menungguKonfirmasi';
      case StatusPesanan.dikonfirmasi:
        return 'dikonfirmasi';
      case StatusPesanan.diproses:
        return 'diproses';
      case StatusPesanan.dikirim:
        return 'dikirim';
      case StatusPesanan.selesai:
        return 'selesai';
    }
  }

  static StatusPesanan fromValue(String value) {
    return StatusPesanan.values.firstWhere(
      (e) => e.value == value,
      orElse: () => StatusPesanan.menungguKonfirmasi,
    );
  }
}

// ── Item dalam pesanan ────────────────────────────────────
class ItemPesanan {
  final String namaProduk;
  final int hargaProduk;
  final int jumlah;
  final String? fotoProduk; // ✅ TAMBAHAN

  ItemPesanan({
    required this.namaProduk,
    required this.hargaProduk,
    required this.jumlah,
    this.fotoProduk, // ✅ TAMBAHAN
  });

  Map<String, dynamic> toMap() => {
        'namaProduk': namaProduk,
        'hargaProduk': hargaProduk,
        'jumlah': jumlah,
        'fotoProduk': fotoProduk, // ✅ TAMBAHAN
      };

  factory ItemPesanan.fromMap(Map<String, dynamic> map) => ItemPesanan(
        namaProduk: map['namaProduk'] ?? '',
        hargaProduk: (map['hargaProduk'] as num).toInt(),
        jumlah: (map['jumlah'] as num).toInt(),
        fotoProduk: map['fotoProduk'], // ✅ TAMBAHAN
      );
}

// ── Pesanan utama ─────────────────────────────────────────
class RiwayatPesanan {
  final String? id;
  final String kodePesanan;
  final String userId;
  final List<ItemPesanan> items;
  final int totalHarga;
  final StatusPesanan statusSaatIni;
  final DateTime waktuPesan;
  final bool isAntarKeRumah;
  final String alamatPengiriman;
  final String metodePembayaran;

  RiwayatPesanan({
    this.id,
    required this.kodePesanan,
    required this.userId,
    required this.items,
    required this.totalHarga,
    required this.statusSaatIni,
    required this.waktuPesan,
    required this.isAntarKeRumah,
    required this.alamatPengiriman,
    required this.metodePembayaran,
  });

  Map<String, dynamic> toMap() => {
        'kodePesanan': kodePesanan,
        'userId': userId,
        'items': items.map((i) => i.toMap()).toList(),
        'totalHarga': totalHarga,
        'statusSaatIni': statusSaatIni.value,
        'waktuPesan': waktuPesan.toIso8601String(),
        'isAntarKeRumah': isAntarKeRumah,
        'alamatPengiriman': alamatPengiriman,
        'metodePembayaran': metodePembayaran,
      };

  factory RiwayatPesanan.fromMap(String id, Map<String, dynamic> map) =>
      RiwayatPesanan(
        id: id,
        kodePesanan: map['kodePesanan'] ?? '',
        userId: map['userId'] ?? '',
        items: (map['items'] as List<dynamic>)
            .map((i) => ItemPesanan.fromMap(Map<String, dynamic>.from(i)))
            .toList(),
        totalHarga: (map['totalHarga'] as num).toInt(),
        statusSaatIni: StatusPesananExt.fromValue(map['statusSaatIni'] ?? ''),
        waktuPesan: DateTime.parse(map['waktuPesan']),
        isAntarKeRumah: map['isAntarKeRumah'] ?? false,
        alamatPengiriman: map['alamatPengiriman'] ?? '',
        metodePembayaran: map['metodePembayaran'] ?? '',
      );
}

// ── Manager ───────────────────────────────────────────────
class RiwayatPesananManager {
  static final RiwayatPesananManager _instance =
      RiwayatPesananManager._internal();
  factory RiwayatPesananManager() => _instance;
  RiwayatPesananManager._internal();

  List<RiwayatPesanan> daftarPesanan = [];
}
