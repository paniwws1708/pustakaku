import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/api_service.dart';
import '../utils/format.dart';
import '../widgets/ui_helpers.dart';
import 'pinjam_form_page.dart';

class PinjamPage extends StatefulWidget {
  const PinjamPage({super.key});
  @override
  State<PinjamPage> createState() => _PinjamPageState();
}

class _PinjamPageState extends State<PinjamPage> {
  String _filter = 'semua'; // semua | dipinjam | terlambat | dikembalikan
  late Future<List<Pinjaman>> _f = _fetch();

  Future<List<Pinjaman>> _fetch() async {
    final status = _filter == 'semua' ? null : (_filter == 'dikembalikan' ? 'dikembalikan' : 'dipinjam');
    final list = await ApiService.getPinjaman(status: status);
    if (_filter == 'terlambat') return list.where((p) => p.terlambat).toList();
    return list;
  }

  void _reload() => setState(() => _f = _fetch());

  Future<void> _tambah() async {
    final ok = await Navigator.push<bool>(context, MaterialPageRoute(builder: (_) => const PinjamFormPage()));
    if (ok == true) _reload();
  }

  Future<void> _kembalikan(Pinjaman p) async {
    final info = p.terlambat
        ? 'Buku terlambat. Denda saat ini ${rupiah(p.denda)}.'
        : 'Buku dikembalikan tepat waktu, tanpa denda.';
    if (!await konfirmasi(context, 'Kembalikan buku', '"${p.judul}"\n$info')) return;
    try {
      final r = await ApiService.kembalikan(p.id);
      final denda = int.tryParse('${r['denda']}') ?? 0;
      final hari = int.tryParse('${r['hari_terlambat']}') ?? 0;
      if (!mounted) return;
      await showDialog(
        context: context,
        builder: (c) => AlertDialog(
          title: const Text('Pengembalian berhasil'),
          content: Text(hari > 0
              ? 'Terlambat $hari hari.\nDenda: ${rupiah(denda)}'
              : 'Tepat waktu.\nDenda: ${rupiah(0)}'),
          actions: [FilledButton(onPressed: () => Navigator.pop(c), child: const Text('OK'))],
        ),
      );
      _reload();
    } catch (e) {
      if (mounted) showMsg(context, errText(e));
    }
  }

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(width: 110, child: Text(label, style: const TextStyle(color: Colors.grey))),
          Expanded(child: Text(value)),
        ]),
      );

  String _label(Pinjaman p) =>
      p.status == 'dikembalikan' ? 'Dikembalikan' : (p.terlambat ? 'Terlambat' : 'Dipinjam');

  Color _color(Pinjaman p) =>
      p.status == 'dikembalikan' ? Colors.green : (p.terlambat ? Colors.red : Colors.orange);

  void _detail(Pinjaman p) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (c) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(p.judul, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          _row('Peminjam', p.namaAnggota),
          _row('Tgl pinjam', tgl(p.tglPinjam)),
          _row('Jatuh tempo', tgl(p.tglJatuhTempo)),
          if (p.tglKembali != null) _row('Tgl kembali', tgl(p.tglKembali)),
          _row('Status', _label(p)),
          _row('Denda', rupiah(p.denda)),
          if (p.status == 'dipinjam') ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                icon: const Icon(Icons.assignment_return),
                label: const Text('Kembalikan buku'),
                onPressed: () {
                  Navigator.pop(c);
                  _kembalikan(p);
                },
              ),
            ),
          ],
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _tambah,
        icon: const Icon(Icons.add),
        label: const Text('Pinjam'),
      ),
      body: Column(children: [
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
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                  itemCount: list.length,
                  itemBuilder: (c, i) {
                    final p = list[i];
                    final warna = _color(p);
                    return Card(
                      child: ListTile(
                        onTap: () => _detail(p),
                        title: Text(p.judul, maxLines: 1, overflow: TextOverflow.ellipsis),
                        subtitle: Text('${p.namaAnggota}\nJatuh tempo: ${tgl(p.tglJatuhTempo)}'),
                        isThreeLine: true,
                        trailing: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [
                          Text(_label(p), style: TextStyle(color: warna, fontWeight: FontWeight.bold)),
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
      ]),
    );
  }
}
