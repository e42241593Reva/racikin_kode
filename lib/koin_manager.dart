import 'dart:math';

class KoinManager {
  static final KoinManager _instance = KoinManager._internal();
  factory KoinManager() => _instance;
  KoinManager._internal();

  int _totalKoin = 0;
  final List<RiwayatKoin> _riwayat = [];

  int get totalKoin => _totalKoin;
  List<RiwayatKoin> get riwayat => List.unmodifiable(_riwayat);

  // 1 koin = Rp 10
  static const int nilaiPerKoin = 1;

  int get nilaiRupiah => _totalKoin * nilaiPerKoin;
  int koinKeRupiah(int koin) => koin * nilaiPerKoin;

  // Tambah koin setelah pembelian (acak 5-10 koin)
  int tambahKoinPembelian(String kodePesanan) {
    final koinDidapat = Random().nextInt(6) + 5;
    _totalKoin += koinDidapat;
    _riwayat.insert(
        0,
        RiwayatKoin(
          keterangan: 'Reward pembelian $kodePesanan',
          jumlah: koinDidapat,
          tipe: TipeKoin.masuk,
          waktu: DateTime.now(),
        ));
    return koinDidapat;
  }

  // Gunakan koin untuk potongan harga
  bool gunakanKoin(int jumlahKoin, String keterangan) {
    if (jumlahKoin > _totalKoin) return false;
    _totalKoin -= jumlahKoin;
    _riwayat.insert(
        0,
        RiwayatKoin(
          keterangan: keterangan,
          jumlah: jumlahKoin,
          tipe: TipeKoin.keluar,
          waktu: DateTime.now(),
        ));
    return true;
  }

  void reset() {
    _totalKoin = 0;
    _riwayat.clear();
  }
}

enum TipeKoin { masuk, keluar }

class RiwayatKoin {
  final String keterangan;
  final int jumlah;
  final TipeKoin tipe;
  final DateTime waktu;

  RiwayatKoin({
    required this.keterangan,
    required this.jumlah,
    required this.tipe,
    required this.waktu,
  });
}
