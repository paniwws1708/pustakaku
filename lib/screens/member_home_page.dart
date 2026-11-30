import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/api_service.dart';
import '../utils/app_theme.dart';
import '../utils/format.dart';
import '../widgets/ui_helpers.dart';

class MemberHomePage extends StatefulWidget {
  final User user;
  const MemberHomePage({super.key, required this.user});
  @override
  State<MemberHomePage> createState() => _MemberHomePageState();
}

class _MemberHomePageState extends State<MemberHomePage> {
  late Future<List<Pinjaman>> _f = _fetch();

  Future<List<Pinjaman>> _fetch() async {
    final id = widget.user.memberId;
    if (id == null) throw Exception('Akun ini belum terhubung ke data anggota.');
    return ApiService.getPinjaman(memberId: id);
  }

  Future<void> _refresh() async {
    setState(() => _f = _fetch());
    try {
      await _f;
    } catch (_) {}
  }

  Widget _card(String label, String value, IconData icon, Color bg, Color fg) {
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
          Text(value, style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: fg)),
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
                  Text(widget.user.nim.isEmpty ? 'Anggota PustakaKu' : 'NIM ${widget.user.nim}',
                      style: const TextStyle(color: Colors.white)),
                ]),
              ),
              const Icon(Icons.local_library, size: 52, color: Colors.white),
            ]),
          ),
          const SizedBox(height: 18),
          FutureBuilder<List<Pinjaman>>(
            future: _f,
            builder: (c, s) {
              if (s.connectionState != ConnectionState.done) {
                return const Padding(padding: EdgeInsets.all(48), child: Center(child: CircularProgressIndicator()));
              }
              if (s.hasError) {
                return Column(children: [
                  const SizedBox(height: 32),
                  Text(errText(s.error!), textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  FilledButton(onPressed: _refresh, child: const Text('Coba lagi')),
                ]);
              }
              final all = s.data!;
              final aktif = all.where((p) => p.status == 'dipinjam').toList();
              final telat = aktif.where((p) => p.terlambat).toList();
              final denda = telat.fold<int>(0, (a, p) => a + p.denda);
              return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.25,
                  children: [
                    _card('Sedang Dipinjam', '${aktif.length}', Icons.menu_book, AppTheme.hijauMuda, AppTheme.hijau),
                    _card('Terlambat', '${telat.length}', Icons.warning_amber_rounded, const Color(0xFFFFD9DE), const Color(0xFFD64560)),
                    _card('Denda Berjalan', rupiah(denda), Icons.payments_outlined, AppTheme.pinkMuda, AppTheme.pink),
                    _card('Total Riwayat', '${all.length}', Icons.history, const Color(0xFFFFEBD9), const Color(0xFFE08A3C)),
                  ],
                ),
                const SizedBox(height: 20),
                const Text('Pinjaman aktif', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                if (aktif.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Text('Tidak ada buku yang sedang dipinjam.', style: TextStyle(color: Colors.grey)),
                  ),
                for (final p in aktif)
                  Card(
                    child: ListTile(
                      title: Text(p.judul, maxLines: 1, overflow: TextOverflow.ellipsis),
                      subtitle: Text('Jatuh tempo: ${tgl(p.tglJatuhTempo)}'),
                      trailing: p.terlambat
                          ? Text('Terlambat\n${rupiah(p.denda)}',
                              textAlign: TextAlign.right,
                              style: const TextStyle(color: Color(0xFFD64560), fontWeight: FontWeight.bold))
                          : const Text('Aman', style: TextStyle(color: AppTheme.hijau, fontWeight: FontWeight.bold)),
                    ),
                  ),
              ]);
            },
          ),
        ],
      ),
    );
  }
}
