import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/api_service.dart';
import '../utils/app_theme.dart';
import '../utils/constants.dart';
import '../utils/format.dart';
import '../widgets/empty_state.dart';
import '../widgets/error_view.dart';
import '../widgets/loading_skeleton.dart';
import '../widgets/status_badge.dart';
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

  Future<void> _reload() async {
    final future = _fetch();
    setState(() {
      _f = future;
    });
    try {
      await future;
    } catch (_) {}
  }

  String _label(Pinjaman p) =>
      p.status == 'dikembalikan' ? 'Dikembalikan' : (p.terlambat ? 'Terlambat' : 'Dipinjam');

  Color _accent(Pinjaman p) {
    if (p.status == 'dikembalikan') return AppTheme.hijau;
    if (p.terlambat) return AppTheme.merah;
    final diff = selisihHariJatuhTempo(p.tglJatuhTempo);
    if (diff != null && diff <= 2) return AppTheme.oranye;
    return AppTheme.hijau;
  }

  void _detail(Pinjaman p) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (c) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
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
              detailRow(context, 'Tgl pinjam', tgl(p.tglPinjam)),
              detailRow(context, 'Jatuh tempo', tgl(p.tglJatuhTempo)),
              if (p.tglKembali != null) detailRow(context, 'Tgl kembali', tgl(p.tglKembali)),
              detailRow(context, 'Status', _label(p)),
              detailRow(context, 'Denda', rupiah(p.denda)),
              if (p.status == 'dipinjam') ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.pinkMuda.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.info_outline, size: 18, color: AppTheme.pink),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Pengembalian dilakukan melalui petugas perpustakaan.',
                          style: TextStyle(fontSize: 12.5, color: AppTheme.teksGelap),
                        ),
                      ),
                    ],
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
    return Column(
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
                return const SkeletonList(count: 5);
              }
              if (s.hasError) {
                return ErrorView(message: errText(s.error!), onRetry: _reload);
              }
              final list = s.data!;
              if (list.isEmpty) {
                return const EmptyState(
                  icon: Icons.bookmark_border_rounded,
                  title: 'Belum ada data peminjaman',
                  subtitle: 'Buku yang kamu pinjam akan tampil beserta sisa waktunya di sini.',
                );
              }
              return AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: RefreshIndicator(
                  key: ValueKey('pinjaman-saya-$_filter-${list.length}'),
                  onRefresh: () async => _reload(),
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    itemCount: list.length,
                    itemBuilder: (c, i) {
                      final p = list[i];
                      final accent = _accent(p);
                      final aktif = p.status == 'dipinjam';
                      final progress = aktif
                          ? progresPinjam(p.tglPinjam, p.tglJatuhTempo, defaultHari: Const.lamaPinjamHari)
                          : 1.0;

                      return FadeInCard(
                        index: i,
                        child: IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              SizedBox(
                                width: 22,
                                child: Column(
                                  children: [
                                    Container(
                                      margin: const EdgeInsets.only(top: 16),
                                      width: 12,
                                      height: 12,
                                      decoration: BoxDecoration(
                                        color: accent,
                                        shape: BoxShape.circle,
                                        border: Border.all(color: Colors.white, width: 2),
                                      ),
                                    ),
                                    if (i < list.length - 1)
                                      Expanded(
                                        child: Container(
                                          width: 2,
                                          margin: const EdgeInsets.only(top: 4),
                                          color: AppTheme.borderHalus,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Card(
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                                    onTap: () => _detail(p),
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
                                                  maxLines: 2,
                                                  overflow: TextOverflow.ellipsis,
                                                  style: Theme.of(context).textTheme.titleSmall,
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              StatusBadge.pinjaman(status: p.status, terlambat: p.terlambat),
                                            ],
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            'Pinjam ${tgl(p.tglPinjam)} • Tempo ${tgl(p.tglJatuhTempo)}',
                                            style: Theme.of(context).textTheme.bodySmall,
                                          ),
                                          if (aktif) ...[
                                            const SizedBox(height: 10),
                                            ClipRRect(
                                              borderRadius: BorderRadius.circular(8),
                                              child: LinearProgressIndicator(
                                                value: progress,
                                                minHeight: 7,
                                                backgroundColor: const Color(0xFFF1E7EB),
                                                color: accent,
                                              ),
                                            ),
                                            const SizedBox(height: 6),
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    labelSisaHari(p.tglJatuhTempo),
                                                    style: TextStyle(
                                                      fontSize: 12.5,
                                                      fontWeight: FontWeight.w700,
                                                      color: accent,
                                                    ),
                                                  ),
                                                ),
                                                if (p.denda > 0)
                                                  Text(
                                                    'Denda ${rupiah(p.denda)}',
                                                    style: const TextStyle(
                                                      fontSize: 12.5,
                                                      fontWeight: FontWeight.w800,
                                                      color: AppTheme.merah,
                                                    ),
                                                  ),
                                              ],
                                            ),
                                          ] else ...[
                                            const SizedBox(height: 8),
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    'Dikembalikan: ${tgl(p.tglKembali)}',
                                                    style: const TextStyle(
                                                      fontSize: 12.5,
                                                      fontWeight: FontWeight.w600,
                                                      color: AppTheme.hijau,
                                                    ),
                                                  ),
                                                ),
                                                if (p.denda > 0)
                                                  Text(
                                                    'Denda ${rupiah(p.denda)}',
                                                    style: const TextStyle(
                                                      fontSize: 12.5,
                                                      fontWeight: FontWeight.w800,
                                                      color: AppTheme.merah,
                                                    ),
                                                  ),
                                              ],
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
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
    );
  }
}
