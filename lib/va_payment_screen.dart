import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class VaPaymentScreen extends StatelessWidget {
  final String vaNumber;
  final String bank;
  final int amount;
  final String orderId;
  final VoidCallback onSelesai;

  const VaPaymentScreen({
    super.key,
    required this.vaNumber,
    required this.bank,
    required this.amount,
    required this.orderId,
    required this.onSelesai,
  });

  static const Color primaryGreen = Color(0xFF1A4229);
  static const Color ctaGreen = Color(0xFF69A939);

  String _fmt(int h) => h.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.');

  String get _namaBank => bank.toUpperCase();

  IconData get _ikonBank {
    switch (bank.toLowerCase()) {
      case 'bca':
        return Icons.account_balance;
      case 'bri':
        return Icons.account_balance;
      case 'bni':
        return Icons.account_balance;
      case 'mandiri':
        return Icons.account_balance;
      case 'bsi':
        return Icons.account_balance;
      default:
        return Icons.account_balance;
    }
  }

  Color get _warnaBank {
    switch (bank.toLowerCase()) {
      case 'bca':
        return const Color(0xFF0066AE);
      case 'bri':
        return const Color(0xFF00529B);
      case 'bni':
        return const Color(0xFF004B87);
      case 'mandiri':
        return const Color(0xFF003087);
      case 'bsi':
        return const Color(0xFF008000);
      default:
        return primaryGreen;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text('Pembayaran Virtual Account',
            style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold)),
        backgroundColor: primaryGreen,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          // Header bank
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [_warnaBank, _warnaBank.withOpacity(0.7)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(children: [
              Icon(_ikonBank, color: Colors.white, size: 40),
              const SizedBox(height: 8),
              Text('Bank $_namaBank Virtual Account',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text('Order: $orderId',
                  style: const TextStyle(color: Colors.white70, fontSize: 11)),
            ]),
          ),

          const SizedBox(height: 16),

          // Total bayar
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 8)
              ],
            ),
            child: Column(children: [
              Text('Total Pembayaran',
                  style: TextStyle(color: Colors.grey[600], fontSize: 13)),
              const SizedBox(height: 4),
              Text('Rp ${_fmt(amount)}',
                  style: const TextStyle(
                      color: primaryGreen,
                      fontSize: 28,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20)),
                child: const Text('Bayar dalam 24 jam',
                    style: TextStyle(
                        color: Colors.orange,
                        fontSize: 11,
                        fontWeight: FontWeight.w600)),
              ),
            ]),
          ),

          const SizedBox(height: 16),

          // Nomor VA
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 8)
              ],
            ),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Nomor Virtual Account $_namaBank',
                  style: TextStyle(color: Colors.grey[600], fontSize: 13)),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(
                  child: Text(vaNumber,
                      style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: primaryGreen,
                          letterSpacing: 2)),
                ),
                GestureDetector(
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: vaNumber));
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Text('Nomor VA disalin!'),
                        backgroundColor: ctaGreen,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                    );
                  },
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                        color: ctaGreen,
                        borderRadius: BorderRadius.circular(8)),
                    child: const Row(children: [
                      Icon(Icons.copy, color: Colors.white, size: 14),
                      SizedBox(width: 4),
                      Text('Salin',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold)),
                    ]),
                  ),
                ),
              ]),
            ]),
          ),

          const SizedBox(height: 16),

          // Cara bayar
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 8)
              ],
            ),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Cara Pembayaran',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: primaryGreen)),
              const SizedBox(height: 12),
              _langkah('1', 'Buka aplikasi m-banking $_namaBank'),
              _langkah('2', 'Pilih menu "Transfer" atau "Virtual Account"'),
              _langkah('3', 'Masukkan nomor VA di atas'),
              _langkah('4', 'Pastikan nominal Rp ${_fmt(amount)}'),
              _langkah('5', 'Konfirmasi dan selesaikan pembayaran'),
            ]),
          ),

          const SizedBox(height: 24),

          // Tombol sudah bayar
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: ctaGreen,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () {
                Navigator.pop(context);
                onSelesai();
              },
              child: const Text('Saya Sudah Bayar',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.bold)),
            ),
          ),

          const SizedBox(height: 12),

          SizedBox(
            width: double.infinity,
            height: 50,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: primaryGreen),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () => Navigator.pop(context),
              child: const Text('Bayar Nanti',
                  style: TextStyle(color: primaryGreen, fontSize: 15)),
            ),
          ),

          const SizedBox(height: 20),
        ]),
      ),
    );
  }

  Widget _langkah(String nomor, String teks) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 22,
          height: 22,
          decoration:
              const BoxDecoration(color: ctaGreen, shape: BoxShape.circle),
          child: Center(
              child: Text(nomor,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold))),
        ),
        const SizedBox(width: 10),
        Expanded(
            child: Text(teks,
                style: const TextStyle(fontSize: 13, color: Colors.black87))),
      ]),
    );
  }
}
