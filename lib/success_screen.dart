import 'package:flutter/material.dart';

class SuccessScreen extends StatelessWidget {
  const SuccessScreen({super.key});

  final Color primaryGreen = const Color(0xFF1A5319);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              // Icon Checkmark
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: primaryGreen.withOpacity(0.1),
                ),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                      shape: BoxShape.circle, color: primaryGreen),
                  child: const Icon(Icons.check, color: Colors.white, size: 50),
                ),
              ),
              const SizedBox(height: 30),

              // Text
              const Text("Pembayaran Berhasil",
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              const Text(
                  "Pesanan sayuran segar Anda sedang kami siapkan untuk dikirim.",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey)),
              const SizedBox(height: 30),

              // Order Info Box
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey[200]!),
                ),
                child: Column(
                  children: [
                    Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text("Kode Pesanan",
                              style: TextStyle(color: Colors.grey)),
                          const Text("#RCK-2938481",
                              style: TextStyle(fontWeight: FontWeight.bold)),
                        ]),
                    const Divider(height: 30),
                    Row(
                      children: [
                        Container(
                            width: 60,
                            height: 60,
                            color: Colors.grey[300],
                            child: const Icon(Icons.image)),
                        const SizedBox(width: 15),
                        const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("Paket Sayur Fresh",
                                  style:
                                      TextStyle(fontWeight: FontWeight.bold)),
                              Text("3 Items • Estimasi 45 Menit",
                                  style: TextStyle(
                                      color: Colors.grey, fontSize: 12)),
                            ]),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey[200]!)),
                      child: const Row(children: [
                        Icon(Icons.payment, size: 16),
                        SizedBox(width: 10),
                        Text("Metode Pembayaran"),
                        Spacer(),
                        Text("Gopay",
                            style: TextStyle(fontWeight: FontWeight.bold))
                      ]),
                    )
                  ],
                ),
              ),
              const Spacer(),

              // Buttons
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style:
                      ElevatedButton.styleFrom(backgroundColor: primaryGreen),
                  onPressed: () {},
                  child: const Text("Lihat Pesanan",
                      style: TextStyle(color: Colors.white)),
                ),
              ),
              const SizedBox(height: 15),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                      side: BorderSide(color: primaryGreen)),
                  onPressed: () {
                    // Kembali ke Home
                    Navigator.popUntil(context, (route) => route.isFirst);
                  },
                  child: Text("Kembali ke Home",
                      style: TextStyle(color: primaryGreen)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
