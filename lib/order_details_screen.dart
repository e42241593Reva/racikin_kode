import 'package:flutter/material.dart';

class OrderDetailsScreen extends StatelessWidget {
  const OrderDetailsScreen({super.key});

  final Color primaryGreen = const Color(0xFF1A4229);
  final Color ctaGreen = const Color(0xFF69A939);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F2),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(56),
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF1A4229), Color(0xFF2A5C3F), Color(0xFF3A7A52)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            iconTheme: const IconThemeData(color: Colors.white),
            title: const Text(
              "Order Details",
              style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 17),
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildStatusTracker(),
            const SizedBox(height: 18),
            _buildInfoCard("Informasi Pesanan", [
              _buildRow("Nomor Pesanan", "INV/20231015/0102", isBold: true),
              _buildRow("Waktu Pemesanan", "15 Okt 2023, 08:45 WIB"),
            ]),
            _buildInfoCard("Rincian Produk", [
              _buildProductItem(
                  "Paket Sayur Sop & Tumis", "1x Rp 25.000", "Rp 25.000"),
              _buildProductItem(
                  "Sayur Hijau Organik", "2x Rp 15.000", "Rp 30.000"),
            ]),
            _buildInfoCard("Pengiriman", [
              Text("Budi Santoso",
                  style: TextStyle(
                      fontWeight: FontWeight.bold, color: primaryGreen)),
              const SizedBox(height: 2),
              const Text("0812-3456-7890"),
              const SizedBox(height: 8),
              const Text(
                "Jl. Kemuning No. 42, RT 05 RW 02, Kecamatan Serpong, Tangerang Selatan, Banten 15310",
                style: TextStyle(color: Colors.grey, fontSize: 12, height: 1.5),
              ),
            ]),
            _buildInfoCard("Pembayaran", [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: ctaGreen.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    // ← goldAccent → ctaGreen
                    child: Icon(Icons.account_balance_wallet_rounded,
                        size: 20, color: ctaGreen),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    "E-WALLET: Dana",
                    style: TextStyle(
                        color: primaryGreen, fontWeight: FontWeight.w600),
                  ),
                ],
              )
            ]),
            _buildInfoCard("Ringkasan Pembayaran", [
              _buildRow("Subtotal Produk", "Rp 55.000"),
              _buildRow("Ongkos Kirim", "Rp 5.000"),
              _buildRow("Biaya Layanan", "Rp 2.000"),
              Divider(color: Colors.grey.shade300),
              _buildRow("Total Pembayaran", "Rp 62.000",
                  isBold: true, color: ctaGreen),
            ]),
            const SizedBox(height: 20),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 10,
                offset: const Offset(0, -2))
          ],
        ),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: ctaGreen,
            elevation: 0,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            minimumSize: const Size(double.infinity, 54),
          ),
          onPressed: () {},
          child: const Text(
            "Hubungi Kurir",
            style: TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusTracker() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        // ← goldAccent.withOpacity(0.2) → ctaGreen.withOpacity(0.15)
        border: Border.all(color: ctaGreen.withOpacity(0.15)),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 12,
              offset: const Offset(0, 4))
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Status Saat Ini",
                  style: TextStyle(
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.w500)),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                    color: ctaGreen.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(30)),
                child: Text("IN TRANSIT",
                    style: TextStyle(
                        color: primaryGreen,
                        fontWeight: FontWeight.bold,
                        fontSize: 12)),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(
              5,
              (index) => Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: index < 4
                          ? ctaGreen.withOpacity(0.12)
                          : Colors.grey.shade200,
                    ),
                    child: Icon(
                      Icons.check_circle,
                      size: 24,
                      color: index < 4 ? ctaGreen : Colors.grey.shade400,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "Step",
                    style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        color: index < 4 ? primaryGreen : Colors.grey),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(String title, List<Widget> children) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 10,
              offset: const Offset(0, 4))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 4,
                height: 18,
                // ← goldAccent → ctaGreen
                decoration: BoxDecoration(
                    color: ctaGreen, borderRadius: BorderRadius.circular(10)),
              ),
              const SizedBox(width: 8),
              Text(title,
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: primaryGreen)),
            ],
          ),
          const SizedBox(height: 10),
          Divider(color: Colors.grey.shade200),
          ...children,
        ],
      ),
    );
  }

  Widget _buildRow(String label, String value,
      {bool isBold = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey.shade600)),
          Text(value,
              style: TextStyle(
                  fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
                  color: color ?? primaryGreen)),
        ],
      ),
    );
  }

  Widget _buildProductItem(String name, String qty, String price) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
                color: const Color(0xFFF0F3EC),
                borderRadius: BorderRadius.circular(14)),
            child: Icon(Icons.shopping_bag_outlined, color: ctaGreen),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(name,
                style: TextStyle(
                    color: primaryGreen, fontWeight: FontWeight.w600)),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(qty,
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
              const SizedBox(height: 2),
              Text(price,
                  style: TextStyle(
                      fontWeight: FontWeight.bold, color: primaryGreen)),
            ],
          ),
        ],
      ),
    );
  }
}
