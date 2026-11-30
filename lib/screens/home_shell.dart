import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/session_service.dart';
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

  Future<void> _logout() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Keluar'),
        content: const Text('Yakin ingin keluar dari akun ini?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Keluar')),
        ],
      ),
    );
    if (ok != true) return;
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
    // Anggota memakai tampilan sendiri (katalog, pinjaman saya, profil)
    if (!widget.user.isAdmin) return MemberShell(user: widget.user);
    final pages = <Widget>[
      DashboardPage(key: ValueKey('d${_tick[0]}'), user: widget.user),
      BukuPage(key: ValueKey('b${_tick[1]}')),
      AnggotaPage(key: ValueKey('a${_tick[2]}')),
      PinjamPage(key: ValueKey('p${_tick[3]}')),
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_index]),
        actions: [
          IconButton(tooltip: 'Keluar', icon: const Icon(Icons.logout), onPressed: _logout),
        ],
      ),
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() {
          _index = i;
          _tick[i]++;
        }),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard), label: 'Dashboard'),
          NavigationDestination(icon: Icon(Icons.menu_book), label: 'Buku'),
          NavigationDestination(icon: Icon(Icons.people), label: 'Anggota'),
          NavigationDestination(icon: Icon(Icons.swap_horiz), label: 'Pinjam'),
        ],
      ),
    );
  }
}
