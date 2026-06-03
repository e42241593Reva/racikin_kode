import 'package:flutter/material.dart';
import 'home_screen.dart';
import 'cart_screen.dart';
import 'profile_screen.dart';
import 'cart_model.dart';

final GlobalKey<MainNavigationState> mainNavKey =
    GlobalKey<MainNavigationState>();

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  MainNavigationState createState() => MainNavigationState();
}

class MainNavigationState extends State<MainNavigation>
    with AutomaticKeepAliveClientMixin {
  int _indeksDipilih = 0;
  final KeranjangManager _keranjang = KeranjangManager();

  // PageController agar tidak scroll ke atas saat ganti tab
  final PageController _pageController = PageController();

  void pindahKe(int indeks) {
    setState(() => _indeksDipilih = indeks);
    _pageController.jumpToPage(indeks);
  }

  void _perbaruiHalaman() => setState(() {});

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return Scaffold(
      // PageView agar posisi scroll tiap tab tersimpan
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(), // nonaktif swipe
        onPageChanged: (index) => setState(() => _indeksDipilih = index),
        children: [
          HomeScreen(onKeranjangBerubah: _perbaruiHalaman),
          const CartScreen(),
          const ProfileScreen(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _indeksDipilih,
        selectedItemColor: const Color(0xFF1A5319),
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          setState(() => _indeksDipilih = index);
          _pageController.jumpToPage(index);
        },
        items: [
          const BottomNavigationBarItem(
              icon: Icon(Icons.storefront), label: 'Belanja'),
          BottomNavigationBarItem(
            icon: Stack(
              children: [
                const Icon(Icons.shopping_cart_outlined),
                if (_keranjang.totalItem > 0)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(
                          color: Colors.red, shape: BoxShape.circle),
                      constraints:
                          const BoxConstraints(minWidth: 14, minHeight: 14),
                      child: Text('${_keranjang.totalItem}',
                          style:
                              const TextStyle(color: Colors.white, fontSize: 9),
                          textAlign: TextAlign.center),
                    ),
                  ),
              ],
            ),
            label: 'Keranjang',
          ),
          const BottomNavigationBarItem(
              icon: Icon(Icons.person_outline), label: 'Profil'),
        ],
      ),
    );
  }
}
