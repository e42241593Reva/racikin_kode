import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class GopayPaymentScreen extends StatelessWidget {
  final String qrUrl;
  final String deeplink;
  final int amount;
  final String orderId;
  final VoidCallback onSelesai;

  const GopayPaymentScreen({
    super.key,
    required this.qrUrl,
    required this.deeplink,
    required this.amount,
    required this.orderId,
    required this.onSelesai,
  });

  static const Color primaryGreen = Color(0xFF1A4229);
  static const Color ctaGreen = Color(0xFF69A939);
  static const Color gopayBlue = Color(0xFF00AED6);

  String _fmt(int h) => h.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text('Pembayaran GoPay',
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
          // Header GoPay
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF00AED6), Color(0xFF0082A0)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle),
                child: const Icon(Icons.account_balance_wallet,
                    color: Colors.white, size: 36),
              ),
              const SizedBox(height: 8),
              const Text('GoPay',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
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
                child: const Text('Bayar dalam 15 menit',
                    style: TextStyle(
                        color: Colors.orange,
                        fontSize: 11,
                        fontWeight: FontWeight.w600)),
              ),
            ]),
          ),

          const SizedBox(height: 16),

          // QR Code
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
              const Text('Scan QR Code dengan GoPay',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: primaryGreen)),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                    border:
                        Border.all(color: gopayBlue.withOpacity(0.3), width: 2),
                    borderRadius: BorderRadius.circular(12)),
                child: qrUrl.isNotEmpty
                    ? Image.network(
                        qrUrl,
                        width: 200,
                        height: 200,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => const Icon(Icons.qr_code,
                            size: 100, color: Colors.grey),
                      )
                    : const Icon(Icons.qr_code, size: 100, color: Colors.grey),
              ),
              const SizedBox(height: 12),
              Text('Buka GoPay → Scan → Bayar',
                  style: TextStyle(color: Colors.grey[600], fontSize: 12)),
            ]),
          ),

          const SizedBox(height: 16),

          // Tombol buka GoPay
          if (deeplink.isNotEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.06), blurRadius: 8)
                ],
              ),
              child: Column(children: [
                const Text('Atau buka langsung di app GoPay',
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: primaryGreen)),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: gopayBlue,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: deeplink));
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content:
                                Text('Link GoPay disalin! Buka di browser.'),
                            backgroundColor: gopayBlue,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.open_in_new,
                        color: Colors.white, size: 18),
                    label: const Text('Buka GoPay',
                        style: TextStyle(
                            color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ),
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
              _langkah('1', 'Buka aplikasi Gojek di ponsel Anda'),
              _langkah('2', 'Pilih menu "GoPay" lalu "Scan"'),
              _langkah('3', 'Scan QR Code di atas'),
              _langkah('4', 'Pastikan nominal Rp ${_fmt(amount)}'),
              _langkah('5', 'Konfirmasi dan selesaikan pembayaran'),
            ]),
          ),

          const SizedBox(height: 24),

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
              const BoxDecoration(color: gopayBlue, shape: BoxShape.circle),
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
