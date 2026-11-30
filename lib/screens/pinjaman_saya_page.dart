import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/api_service.dart';
import '../utils/format.dart';
import '../widgets/ui_helpers.dart';

class PinjamanSayaPage extends StatefulWidget {
  final User user;
  const PinjamanSayaPage({super.key, required this.user});
  @override
  State<PinjamanSayaPage> createState() => _PinjamanSayaPageState();
}

class _PinjamanSayaPageState extends State<PinjamanSayaPage> {
  String _filter = 'semua';
  late Future<List<Pinjaman>> _f = _fetch();

  Future<List<Pinjaman>> _fetch() async {
    final id = widget.user.memberId;
    if (id == null) throw Exception('Akun ini belum terhubung ke data anggota.');
    final status = _filter == 'semua' ? null : (_filter == 'dikembalikan' ? 'dikembalikan' : 'dipinjam');
    final list = await ApiService.getPinjaman(status: status, memberId: id);
    if (_filter == 'terlambat') return list.where((p) => p.terlambat).toList();
    return list;
  }

  void _reload() => setState(() => _f = _fetch());

  String _label(Pinjaman p) =>
      p.status == 'dikembalikan' ? 'Dikembalikan' : (p.terlambat ? 'Terlambat' : 'Dipinjam');

  Color _color(Pinjaman p) =>
      p.status == 'dikembalikan' ? Colors.green : (p.terlambat ? Colors.red : Colors.orange);

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(width: 110, child: Text(label, style: const TextStyle(color: Colors.grey))),
          Expanded(child: Text(value)),
        ]),
      );

  void _detail(Pinjaman p) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (c) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(p.judul, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          _row('Tgl pinjam', tgl(p.tglPinjam)),
          _row('Jatuh tempo', tgl(p.tglJatuhTempo)),
          if (p.tglKembali != null) _row('Tgl kembali', tgl(p.tglKembali)),
          _row('Status', _label(p)),
          _row('Denda', rupiah(p.denda)),
          if (p.status == 'dipinjam')
            const Padding(
              padding: EdgeInsets.only(top: 10),
              child: Text('Pengembalian dilakukan di petugas perpustakaan.',
                  style: TextStyle(color: Colors.grey, fontSize: 12)),
            ),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: Row(children: [
          for (final s in const [
            ['semua', 'Semua'],
            ['dipinjam', 'Dipinjam'],
            ['terlambat', 'Terlambat'],
            ['dikembalikan', 'Dikembalikan'],
          ]) ...[
            ChoiceChip(
              label: Text(s[1]),
              selected: _filter == s[0],
              onSelected: (_) {
                _filter = s[0];
                _reload();
              },
            ),
            const SizedBox(width: 8),
          ],
        ]),
      ),
      Expanded(
        child: FutureBuilder<List<Pinjaman>>(
          future: _f,
          builder: (c, s) {
            if (s.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (s.hasError) {
              return Center(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Text(errText(s.error!), textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  FilledButton(onPressed: _reload, child: const Text('Coba lagi')),
                ]),
              );
            }
            final list = s.data!;
            if (list.isEmpty) return const Center(child: Text('Belum ada data peminjaman'));
            return RefreshIndicator(
              onRefresh: () async => _reload(),
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                itemCount: list.length,
                itemBuilder: (c, i) {
                  final p = list[i];
                  return Card(
                    child: ListTile(
                      onTap: () => _detail(p),
                      title: Text(p.judul, maxLines: 1, overflow: TextOverflow.ellipsis),
                      subtitle: Text('Jatuh tempo: ${tgl(p.tglJatuhTempo)}'),
                      trailing: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [
                        Text(_label(p), style: TextStyle(color: _color(p), fontWeight: FontWeight.bold)),
                        if (p.denda > 0) Text(rupiah(p.denda), style: const TextStyle(fontSize: 12)),
                      ]),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    ]);
  }
}
