// Model item di keranjang — sekarang menyimpan foto produk
class ItemKeranjang {
  final String
      idProduk; // ID unik produk, dipakai sebagai kunci pencarian di keranjang
  final String namaProduk; // Nama produk yang ditampilkan di UI keranjang
  final int hargaProduk; // Harga satuan produk dalam rupiah
  final String?
      fotoProduk; // URL foto produk dari Cloudinary (opsional, bisa null)
  int jumlah; // Jumlah item yang dipesan, bisa berubah (mutable)
  bool dipilih; // Status centang item saat checkout (default: dipilih semua)

  ItemKeranjang({
    required this.idProduk,
    required this.namaProduk,
    required this.hargaProduk,
    this.fotoProduk,
    this.jumlah = 1, // Default 1 saat pertama kali ditambahkan
    this.dipilih =
        true, // Default terpilih agar langsung masuk perhitungan subtotal
  });
}

// Singleton keranjang — memastikan hanya ada satu instance KeranjangManager
// di seluruh siklus hidup aplikasi, sehingga data keranjang konsisten lintas halaman.
class KeranjangManager {
  static final KeranjangManager _instance = KeranjangManager._internal();
  factory KeranjangManager() =>
      _instance; // Setiap KeranjangManager() selalu mengembalikan instance yang sama
  KeranjangManager._internal(); // Constructor privat agar tidak bisa diinstansiasi dari luar

  final List<ItemKeranjang> items =
      []; // Daftar semua item yang ada di keranjang

  // Menambahkan produk ke keranjang.
  // Jika produk dengan [idProduk] sudah ada, jumlahnya bertambah 1.
  // Jika belum ada, produk baru ditambahkan ke list dengan jumlah default 1.
  void tambahItem({
    required String idProduk,
    required String namaProduk,
    required int hargaProduk,
    String? fotoProduk,
  }) {
    final index = items.indexWhere((item) => item.idProduk == idProduk);
    if (index >= 0) {
      items[index].jumlah++; // Produk sudah ada → increment jumlah
    } else {
      items.add(ItemKeranjang(
        // Produk baru → tambahkan ke list
        idProduk: idProduk,
        namaProduk: namaProduk,
        hargaProduk: hargaProduk,
        fotoProduk: fotoProduk,
      ));
    }
  }

  // Total seluruh item di keranjang (semua produk, tanpa melihat status dipilih).
  // Dipakai untuk menampilkan badge jumlah di ikon keranjang.
  int get totalItem => items.fold(0, (sum, item) => sum + item.jumlah);

  // Total harga hanya dari item yang sedang dipilih (dipilih == true).
  // Dipakai sebagai dasar perhitungan tagihan saat checkout.
  int get subtotal => items
      .where((item) => item.dipilih)
      .fold(0, (sum, item) => sum + (item.hargaProduk * item.jumlah));

  // Mengosongkan seluruh isi keranjang.
  // Dipanggil setelah pesanan berhasil dibuat agar keranjang kembali bersih.
  void reset() => items.clear();
}
