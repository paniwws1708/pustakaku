import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/api_service.dart';
import '../utils/app_theme.dart';

class DashboardPage extends StatefulWidget {
  final User user;
  const DashboardPage({super.key, required this.user});
  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  late Future<Stats> _f = ApiService.getStats();

  Future<void> _refresh() async {
    setState(() => _f = ApiService.getStats());
    try {
      await _f;
    } catch (_) {}
  }

  Widget _card(String label, int value, IconData icon, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
          child: Icon(icon, color: fg, size: 22),
        ),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('$value', style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: fg)),
          Text(label, style: const TextStyle(color: AppTheme.teksGelap)),
        ]),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppTheme.hijau, AppTheme.pinkGradien],
              ),
            ),
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Halo, ${widget.user.nama}!',
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
                  const SizedBox(height: 4),
                  const Text('Ringkasan perpustakaan hari ini', style: TextStyle(color: Colors.white)),
                ]),
              ),
              const Icon(Icons.local_library, size: 52, color: Colors.white),
            ]),
          ),
          const SizedBox(height: 18),
          FutureBuilder<Stats>(
            future: _f,
            builder: (c, s) {
              if (s.connectionState != ConnectionState.done) {
                return const Padding(padding: EdgeInsets.all(48), child: Center(child: CircularProgressIndicator()));
              }
              if (s.hasError) {
                return Column(children: [
                  const SizedBox(height: 32),
                  Text('${s.error}'.replaceFirst('Exception: ', ''), textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  FilledButton(onPressed: _refresh, child: const Text('Coba lagi')),
                ]);
              }
              final d = s.data!;
              return GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.25,
                children: [
                  _card('Total Buku', d.totalBuku, Icons.menu_book, AppTheme.hijauMuda, AppTheme.hijau),
                  _card('Anggota', d.totalAnggota, Icons.people, AppTheme.pinkMuda, AppTheme.pink),
                  _card('Sedang Dipinjam', d.dipinjam, Icons.swap_horiz, const Color(0xFFFFEBD9), const Color(0xFFE08A3C)),
                  _card('Terlambat', d.terlambat, Icons.warning_amber_rounded, const Color(0xFFFFD9DE), const Color(0xFFD64560)),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
