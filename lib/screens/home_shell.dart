import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/session_service.dart';
import '../widgets/ui_helpers.dart';
import 'anggota_page.dart';
import 'buku_page.dart';
import 'dashboard_page.dart';
import 'login_page.dart';
import 'member_shell.dart';
import 'pinjam_page.dart';

/// Kerangka utama dengan bottom navigation.
/// Setiap kali tab dipilih, halamannya dimuat ulang agar data (stok, statistik) selalu terbaru.
class HomeShell extends StatefulWidget {
  final User user;
  const HomeShell({super.key, required this.user});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;
  final _tick = List<int>.filled(4, 0);
  final _titles = const ['Dashboard', 'Buku', 'Anggota', 'Peminjaman'];

  void _selectTab(int i) {
    setState(() {
      _index = i;
      _tick[i]++;
    });
  }

  void _refreshAllTabs() {
    setState(() {
      for (var i = 0; i < _tick.length; i++) {
        _tick[i]++;
      }
    });
  }

  Future<void> _logout() async {
    final ok = await konfirmasi(context, 'Keluar', 'Yakin ingin keluar dari akun ini?');
    if (!ok) return;
    await SessionService.clear();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (r) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    // Anggota memakai tampilan sendiri (beranda, katalog, pinjaman saya, profil)
    if (!widget.user.isAdmin) return MemberShell(user: widget.user);

    final pages = <Widget>[
      DashboardPage(
        key: ValueKey('d${_tick[0]}'),
        user: widget.user,
        onSelectTab: _selectTab,
        onDataChanged: _refreshAllTabs,
      ),
      BukuPage(key: ValueKey('b${_tick[1]}')),
      AnggotaPage(key: ValueKey('a${_tick[2]}')),
      PinjamPage(key: ValueKey('p${_tick[3]}')),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_index]),
        actions: [
          IconButton(
            tooltip: 'Keluar',
            icon: const Icon(Icons.logout_rounded),
            onPressed: _logout,
          ),
        ],
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        child: KeyedSubtree(
          key: ValueKey('tab-$_index-${_tick[_index]}'),
          child: pages[_index],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _selectTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book),
            label: 'Buku',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people),
            label: 'Anggota',
          ),
          NavigationDestination(
            icon: Icon(Icons.swap_horiz_outlined),
            selectedIcon: Icon(Icons.swap_horiz),
            label: 'Pinjam',
          ),
        ],
      ),
    );
  }
}
