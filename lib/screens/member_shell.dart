import 'package:flutter/material.dart';
import '../models/models.dart';
import 'katalog_page.dart';
import 'member_home_page.dart';
import 'pinjaman_saya_page.dart';
import 'profil_page.dart';

/// Kerangka untuk user ber-role 'anggota'.
class MemberShell extends StatefulWidget {
  final User user;
  const MemberShell({super.key, required this.user});
  @override
  State<MemberShell> createState() => _MemberShellState();
}

class _MemberShellState extends State<MemberShell> {
  int _index = 0;
  final _tick = List<int>.filled(4, 0);
  final _titles = const ['Beranda', 'Katalog Buku', 'Pinjaman Saya', 'Profil'];

  void _selectTab(int i) {
    setState(() {
      _index = i;
      _tick[i]++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      MemberHomePage(
        key: ValueKey('h${_tick[0]}'),
        user: widget.user,
        onSelectTab: _selectTab,
      ),
      KatalogPage(key: ValueKey('k${_tick[1]}')),
      PinjamanSayaPage(key: ValueKey('p${_tick[2]}'), user: widget.user),
      ProfilPage(user: widget.user),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(_titles[_index])),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        child: KeyedSubtree(
          key: ValueKey('member-tab-$_index-${_tick[_index]}'),
          child: pages[_index],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _selectTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book),
            label: 'Katalog',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmark_outline),
            selectedIcon: Icon(Icons.bookmark),
            label: 'Pinjaman',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
