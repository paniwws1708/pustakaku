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

class MemberHomePage extends StatefulWidget {
  final User user;
  final ValueChanged<int>? onSelectTab;

  const MemberHomePage({
    super.key,
    required this.user,
    this.onSelectTab,
  });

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
    final future = _fetch();
    setState(() {
      _f = future;
    });
    try {
      await future;
    } catch (_) {}
  }

  List<Pinjaman> _urutkanJatuhTempo(List<Pinjaman> list) {
    final sorted = List<Pinjaman>.from(list);
    sorted.sort((a, b) {
      final da = parseTanggal(a.tglJatuhTempo);
      final db = parseTanggal(b.tglJatuhTempo);
      if (da != null && db != null) return da.compareTo(db);
      return a.tglJatuhTempo.compareTo(b.tglJatuhTempo);
    });
    return sorted;
  }

  Widget _summaryCard(String label, String value, IconData icon, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(color: AppTheme.borderHalus),
        boxShadow: const [
          BoxShadow(
            color: Color(0x082F4A3F),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
            child: Icon(icon, color: fg, size: 20),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  value,
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: fg, height: 1.15),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12.5,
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

  Widget _dueCard(Pinjaman p) {
    final diff = selisihHariJatuhTempo(p.tglJatuhTempo);
    final isLate = p.terlambat || (diff != null && diff < 0);
    final isSoon = !isLate && diff != null && diff <= 2;

    final Color accent;
    final Color softBg;
    final IconData warnIcon;
    final String statusNote;

    if (isLate) {
      accent = AppTheme.merah;
      softBg = AppTheme.merahMuda;
      warnIcon = Icons.warning_amber_rounded;
      statusNote = '${labelSisaHari(p.tglJatuhTempo)} • Denda ${rupiah(p.denda)}';
    } else if (isSoon) {
      accent = AppTheme.oranye;
      softBg = AppTheme.oranyeMuda;
      warnIcon = Icons.access_time_filled_rounded;
      statusNote = diff == 0 ? 'Jatuh tempo hari ini!' : 'Segera jatuh tempo • $diff hari lagi';
    } else {
      accent = AppTheme.hijau;
      softBg = AppTheme.hijauMuda;
      warnIcon = Icons.event_available_outlined;
      statusNote = labelSisaHari(p.tglJatuhTempo);
    }

    return Card(
      color: (isLate || isSoon) ? softBg.withValues(alpha: 0.45) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        side: BorderSide(
          color: (isLate || isSoon) ? accent.withValues(alpha: 0.35) : AppTheme.borderHalus,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        onTap: () => widget.onSelectTab?.call(2),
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
                'Jatuh tempo: ${tgl(p.tglJatuhTempo)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: softBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(warnIcon, size: 15, color: accent),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        statusNote,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: accent,
                        ),
                      ),
                    ),
                  ],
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
    final inisial = widget.user.nama.isEmpty ? '?' : widget.user.nama[0].toUpperCase();
    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppTheme.pinkMuda, AppTheme.hijauMuda],
              ),
              border: Border.all(color: AppTheme.borderHalus),
            ),
            child: Row(
              children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(colors: [AppTheme.hijau, AppTheme.pinkGradien]),
                  ),
                  child: Center(
                    child: Text(
                      inisial,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hai, ${widget.user.nama}!',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.teksGelap,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.user.nim.isEmpty ? 'Anggota PustakaKu' : 'NIM ${widget.user.nim}',
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.teksRedup,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          FutureBuilder<List<Pinjaman>>(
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
                return ErrorView(message: errText(s.error!), onRetry: _refresh);
              }
              final all = s.data!;
              final aktif = _urutkanJatuhTempo(all.where((p) => p.status == 'dipinjam').toList());
              final telat = aktif.where((p) => p.terlambat).toList();
              final denda = telat.fold<int>(0, (a, p) => a + p.denda);

              return AnimatedSwitcher(
                duration: const Duration(milliseconds: 240),
                child: Column(
                  key: ValueKey('member-home-${all.length}-${aktif.length}'),
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        mainAxisExtent: 124,
                      ),
                      itemCount: 4,
                      itemBuilder: (_, i) {
                        final cards = [
                          _summaryCard('Sedang Dipinjam', '${aktif.length}', Icons.menu_book, AppTheme.hijauMuda, AppTheme.hijau),
                          _summaryCard('Terlambat', '${telat.length}', Icons.warning_amber_rounded, AppTheme.merahMuda, AppTheme.merah),
                          _summaryCard('Denda Berjalan', rupiah(denda), Icons.payments_outlined, AppTheme.pinkMuda, AppTheme.pink),
                          _summaryCard('Total Riwayat', '${all.length}', Icons.history, AppTheme.oranyeMuda, AppTheme.oranye),
                        ];
                        return FadeInCard(index: i, child: cards[i]);
                      },
                    ),
                    const SizedBox(height: 22),
                    SectionTitle(
                      title: 'Segera Jatuh Tempo',
                      subtitle: aktif.isEmpty ? null : 'Diurutkan dari tenggat terdekat',
                      icon: Icons.notifications_active_outlined,
                      actionLabel: aktif.isEmpty ? null : 'Semua',
                      onAction: aktif.isEmpty ? null : () => widget.onSelectTab?.call(2),
                    ),
                    const SizedBox(height: 10),
                    if (aktif.isEmpty)
                      Container(
                        decoration: AppTheme.softCardDecoration(),
                        child: EmptyState(
                          icon: Icons.auto_stories_outlined,
                          title: 'Tidak ada pinjaman aktif',
                          subtitle: 'Jelajahi katalog untuk melihat koleksi buku yang tersedia.',
                          actionLabel: 'Buka Katalog',
                          onAction: () => widget.onSelectTab?.call(1),
                        ),
                      )
                    else
                      for (var i = 0; i < aktif.length; i++)
                        FadeInCard(
                          index: i,
                          child: _dueCard(aktif[i]),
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
}
