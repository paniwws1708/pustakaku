import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/api_service.dart';
import '../utils/app_theme.dart';
import '../utils/format.dart';
import '../widgets/empty_state.dart';
import '../widgets/error_view.dart';
import '../widgets/loading_skeleton.dart';
import '../widgets/status_badge.dart';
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

  Future<void> _reload() async {
    final future = _fetch();
    setState(() {
      _f = future;
    });
    try {
      await future;
    } catch (_) {}
  }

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
          content: Text(
            hari > 0 ? 'Terlambat $hari hari.\nDenda: ${rupiah(denda)}' : 'Tepat waktu.\nDenda: ${rupiah(0)}',
          ),
          actions: [FilledButton(onPressed: () => Navigator.pop(c), child: const Text('OK'))],
        ),
      );
      _reload();
    } catch (e) {
      if (mounted) showMsg(context, errText(e));
    }
  }

  Color _stripColor(Pinjaman p) =>
      p.status == 'dikembalikan' ? AppTheme.hijau : (p.terlambat ? AppTheme.merah : AppTheme.oranye);

  String _statusLabel(Pinjaman p) =>
      p.status == 'dikembalikan' ? 'Dikembalikan' : (p.terlambat ? 'Terlambat' : 'Dipinjam');

  void _detail(Pinjaman p) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (c) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: Text(p.judul, style: Theme.of(context).textTheme.titleLarge)),
                  const SizedBox(width: 8),
                  StatusBadge.pinjaman(status: p.status, terlambat: p.terlambat),
                ],
              ),
              const SizedBox(height: 12),
              detailRow(context, 'Peminjam', p.namaAnggota),
              detailRow(context, 'Tgl pinjam', tgl(p.tglPinjam)),
              detailRow(context, 'Jatuh tempo', tgl(p.tglJatuhTempo)),
              if (p.tglKembali != null) detailRow(context, 'Tgl kembali', tgl(p.tglKembali)),
              detailRow(context, 'Status', _statusLabel(p)),
              detailRow(context, 'Denda', rupiah(p.denda)),
              if (p.status == 'dipinjam') ...[
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    icon: const Icon(Icons.assignment_return_outlined),
                    label: const Text('Kembalikan Buku'),
                    onPressed: () {
                      Navigator.pop(c);
                      _kembalikan(p);
                    },
                  ),
                ),
              ],
            ],
          ),
        ),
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
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
            child: Row(
              children: [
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
              ],
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Pinjaman>>(
              future: _f,
              builder: (c, s) {
                if (s.connectionState != ConnectionState.done) {
                  return const SkeletonList(count: 6);
                }
                if (s.hasError) {
                  return ErrorView(message: errText(s.error!), onRetry: _reload);
                }
                final list = s.data!;
                if (list.isEmpty) {
                  return EmptyState(
                    icon: Icons.swap_horiz,
                    title: 'Belum ada data peminjaman',
                    subtitle: 'Catat transaksi peminjaman buku di sini.',
                    actionLabel: 'Buat Peminjaman',
                    onAction: _tambah,
                  );
                }
                return AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: RefreshIndicator(
                    key: ValueKey('pinjam-$_filter-${list.length}'),
                    onRefresh: () async => _reload(),
                    child: ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 92),
                      itemCount: list.length,
                      itemBuilder: (c, i) {
                        final p = list[i];
                        final strip = _stripColor(p);
                        final aktif = p.status == 'dipinjam';
                        final ketWaktu = aktif
                            ? labelSisaHari(p.tglJatuhTempo)
                            : 'Dikembalikan ${tgl(p.tglKembali)}';
                        return FadeInCard(
                          index: i,
                          child: Card(
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              onTap: () => _detail(p),
                              child: IntrinsicHeight(
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    Container(width: 5, color: strip),
                                    Expanded(
                                      child: Padding(
                                        padding: const EdgeInsets.all(14),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    p.judul,
                                                    maxLines: 1,
                                                    overflow: TextOverflow.ellipsis,
                                                    style: Theme.of(context).textTheme.titleSmall,
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                StatusBadge.pinjaman(status: p.status, terlambat: p.terlambat),
                                              ],
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              '${p.namaAnggota} • Jatuh tempo ${tgl(p.tglJatuhTempo)}',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: Theme.of(context).textTheme.bodySmall,
                                            ),
                                            const SizedBox(height: 8),
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                    children: [
                                                      Text(
                                                        ketWaktu,
                                                        style: TextStyle(
                                                          fontSize: 12.5,
                                                          fontWeight: FontWeight.w600,
                                                          color: strip,
                                                        ),
                                                      ),
                                                      if (p.denda > 0) ...[
                                                        const SizedBox(height: 2),
                                                        Text(
                                                          'Denda ${rupiah(p.denda)}',
                                                          style: const TextStyle(
                                                            fontSize: 13.5,
                                                            fontWeight: FontWeight.w800,
                                                            color: AppTheme.merah,
                                                          ),
                                                        ),
                                                      ],
                                                    ],
                                                  ),
                                                ),
                                                if (aktif)
                                                  FilledButton.tonalIcon(
                                                    onPressed: () => _kembalikan(p),
                                                    style: FilledButton.styleFrom(
                                                      backgroundColor: AppTheme.hijauMuda,
                                                      foregroundColor: AppTheme.hijau,
                                                      minimumSize: const Size(0, 36),
                                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                                      textStyle: const TextStyle(
                                                        fontSize: 12.5,
                                                        fontWeight: FontWeight.w700,
                                                      ),
                                                    ),
                                                    icon: const Icon(Icons.assignment_return_outlined, size: 16),
                                                    label: const Text('Kembalikan'),
                                                  ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
