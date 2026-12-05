import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/api_service.dart';
import '../utils/app_theme.dart';
import '../utils/format.dart';
import '../widgets/empty_state.dart';
import '../widgets/error_view.dart';
import '../widgets/loading_skeleton.dart';
import '../widgets/section_title.dart';
import '../widgets/status_badge.dart';
import '../widgets/ui_helpers.dart';
import 'anggota_form_page.dart';
import 'buku_form_page.dart';
import 'pinjam_form_page.dart';

class _DashboardData {
  final Stats stats;
  final List<Pinjaman> terbaru;
  const _DashboardData(this.stats, this.terbaru);
}

class DashboardPage extends StatefulWidget {
  final User user;
  final ValueChanged<int>? onSelectTab;
  final VoidCallback? onDataChanged;

  const DashboardPage({
    super.key,
    required this.user,
    this.onSelectTab,
    this.onDataChanged,
  });

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  late Future<_DashboardData> _f = _fetch();

  Future<_DashboardData> _fetch() async {
    final results = await Future.wait([
      ApiService.getStats(),
      ApiService.getPinjaman(),
    ]);
    final stats = results[0] as Stats;
    final loans = (results[1] as List<Pinjaman>).take(5).toList();
    return _DashboardData(stats, loans);
  }

  Future<void> _refresh() async {
    final future = _fetch();
    setState(() {
      _f = future;
    });
    try {
      await future;
    } catch (_) {}
  }

  Future<void> _openPinjamForm() async {
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const PinjamFormPage()),
    );
    if (ok == true) {
      if (widget.onDataChanged != null) {
        widget.onDataChanged!();
      } else {
        await _refresh();
      }
    }
  }

  Future<void> _openBukuForm() async {
    List<Kategori> kategori = [];
    try {
      kategori = await ApiService.getKategori();
    } catch (_) {}
    if (!mounted) return;
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => BukuFormPage(kategori: kategori)),
    );
    if (ok == true) {
      if (widget.onDataChanged != null) {
        widget.onDataChanged!();
      } else {
        await _refresh();
      }
    }
  }

  Future<void> _openAnggotaForm() async {
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const AnggotaFormPage()),
    );
    if (ok == true) {
      if (widget.onDataChanged != null) {
        widget.onDataChanged!();
      } else {
        await _refresh();
      }
    }
  }

  Widget _statCard(String label, int value, IconData icon, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
            child: Icon(icon, color: fg, size: 20),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '$value',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: fg, height: 1.1),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.teksGelap,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _quickAction({
    required String label,
    required IconData icon,
    required Color bg,
    required Color fg,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            border: Border.all(color: AppTheme.borderHalus),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
                child: Icon(icon, color: fg, size: 22),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.teksGelap,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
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
              boxShadow: const [
                BoxShadow(
                  color: Color(0x1C4E9F7D),
                  blurRadius: 16,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.24),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'Admin',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Halo, ${widget.user.nama}!',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Ringkasan perpustakaan hari ini',
                        style: TextStyle(color: Colors.white, fontSize: 13.5),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.22),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.local_library, size: 38, color: Colors.white),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          FutureBuilder<_DashboardData>(
            future: _f,
            builder: (c, s) {
              if (s.connectionState != ConnectionState.done) {
                return const Column(
                  children: [
                    SkeletonGrid(count: 4, shrinkWrap: true, padding: EdgeInsets.zero),
                    SizedBox(height: 20),
                    SkeletonList(count: 3, padding: EdgeInsets.zero, shrinkWrap: true),
                  ],
                );
              }
              if (s.hasError) {
                return ErrorView(
                  message: errText(s.error!),
                  onRetry: _refresh,
                );
              }
              final data = s.data!;
              final d = data.stats;
              return AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: Column(
                  key: ValueKey('${d.totalBuku}-${d.dipinjam}-${data.terbaru.length}'),
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        mainAxisExtent: 128,
                      ),
                      itemCount: 4,
                      itemBuilder: (_, i) {
                        final cards = [
                          _statCard('Total Buku', d.totalBuku, Icons.menu_book, AppTheme.hijauMuda, AppTheme.hijau),
                          _statCard('Anggota', d.totalAnggota, Icons.people, AppTheme.pinkMuda, AppTheme.pink),
                          _statCard('Sedang Dipinjam', d.dipinjam, Icons.swap_horiz, AppTheme.oranyeMuda, AppTheme.oranye),
                          _statCard('Terlambat', d.terlambat, Icons.warning_amber_rounded, AppTheme.merahMuda, AppTheme.merah),
                        ];
                        return FadeInCard(index: i, child: cards[i]);
                      },
                    ),
                    const SizedBox(height: 22),
                    const SectionTitle(
                      title: 'Aksi Cepat',
                      icon: Icons.bolt_rounded,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _quickAction(
                            label: 'Pinjam Buku',
                            icon: Icons.add_task_rounded,
                            bg: AppTheme.hijauMuda,
                            fg: AppTheme.hijau,
                            onTap: _openPinjamForm,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _quickAction(
                            label: 'Tambah Buku',
                            icon: Icons.library_add_outlined,
                            bg: AppTheme.pinkMuda,
                            fg: AppTheme.pink,
                            onTap: _openBukuForm,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _quickAction(
                            label: 'Tambah Anggota',
                            icon: Icons.person_add_alt_1_outlined,
                            bg: AppTheme.oranyeMuda,
                            fg: AppTheme.oranye,
                            onTap: _openAnggotaForm,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    SectionTitle(
                      title: 'Peminjaman Terbaru',
                      icon: Icons.history_rounded,
                      actionLabel: 'Lihat semua',
                      onAction: () => widget.onSelectTab?.call(3),
                    ),
                    const SizedBox(height: 10),
                    if (data.terbaru.isEmpty)
                      Container(
                        decoration: AppTheme.softCardDecoration(),
                        child: const EmptyState(
                          icon: Icons.swap_horiz,
                          title: 'Belum ada peminjaman',
                          subtitle: 'Catat peminjaman baru melalui tombol Aksi Cepat.',
                        ),
                      )
                    else
                      for (var i = 0; i < data.terbaru.length; i++)
                        FadeInCard(
                          index: i,
                          child: _buildRecentLoanCard(data.terbaru[i]),
                        ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildRecentLoanCard(Pinjaman p) {
    final palette = pastelFor(p.judul);
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        onTap: () => widget.onSelectTab?.call(3),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: palette.bg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.menu_book_rounded, color: palette.fg, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.judul,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${p.namaAnggota} • Tempo ${tgl(p.tglJatuhTempo)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              StatusBadge.pinjaman(status: p.status, terlambat: p.terlambat),
            ],
          ),
        ),
      ),
    );
  }
}
