import 'dart:async';
import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/api_service.dart';
import '../utils/app_theme.dart';
import '../utils/constants.dart';
import '../widgets/empty_state.dart';
import '../widgets/error_view.dart';
import '../widgets/loading_skeleton.dart';
import '../widgets/status_badge.dart';
import '../widgets/ui_helpers.dart';

/// Katalog buku untuk anggota: hanya melihat, mencari, dan memfilter.
class KatalogPage extends StatefulWidget {
  const KatalogPage({super.key});
  @override
  State<KatalogPage> createState() => _KatalogPageState();
}

class _KatalogPageState extends State<KatalogPage> {
  final _search = TextEditingController();
  Timer? _debounce;
  List<Kategori> _kategori = [];
  int? _catId;
  String _status = '';
  late Future<List<Buku>> _f;

  @override
  void initState() {
    super.initState();
    _f = _fetch();
    _loadKategori();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  Future<List<Buku>> _fetch() =>
      ApiService.getBuku(q: _search.text.trim(), categoryId: _catId, status: _status);

  Future<void> _reload() async {
    final future = _fetch();
    setState(() {
      _f = future;
    });
    try {
      await future;
    } catch (_) {}
  }

  Future<void> _loadKategori() async {
    try {
      final k = await ApiService.getKategori();
      if (mounted) setState(() => _kategori = k);
    } catch (_) {}
  }

  void _onSearch(String _) {
    setState(() {});
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), _reload);
  }

  void _detail(Buku b) {
    final palette = pastelFor(b.kategori.isEmpty ? b.judul : b.kategori);
    final inisial = (b.judul.isNotEmpty ? b.judul[0] : 'B').toUpperCase();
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 64,
                    height: 82,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [palette.bg, palette.gradientEnd],
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.menu_book_rounded, color: palette.fg, size: 26),
                        const SizedBox(height: 2),
                        Text(
                          inisial,
                          style: TextStyle(fontWeight: FontWeight.w800, color: palette.fg),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        StatusBadge.stok(b.stok, showCount: false),
                        const SizedBox(height: 6),
                        Text(b.judul, style: Theme.of(context).textTheme.titleLarge),
                        if (b.penulis.isNotEmpty) ...[
                          const SizedBox(height: 3),
                          Text(b.penulis, style: Theme.of(context).textTheme.bodySmall),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Divider(),
              detailRow(context, 'Kode', b.kode),
              detailRow(context, 'Penulis', b.penulis),
              detailRow(context, 'Penerbit', b.penerbit),
              detailRow(context, 'Tahun', b.tahun == 0 ? '' : '${b.tahun}'),
              detailRow(context, 'Kategori', b.kategori),
              detailRow(context, 'Ketersediaan', b.stok > 0 ? 'Tersedia (${b.stok} eksemplar)' : 'Sedang habis'),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.hijauMuda.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline, size: 18, color: AppTheme.hijau),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Peminjaman dilakukan di petugas perpustakaan. Lama pinjam ${Const.lamaPinjamHari} hari.',
                        style: TextStyle(fontSize: 12.5, color: AppTheme.teksGelap),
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
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            controller: _search,
            onChanged: _onSearch,
            decoration: InputDecoration(
              hintText: 'Cari judul, penulis, atau kode buku',
              prefixIcon: const Icon(Icons.search),
              isDense: true,
              suffixIcon: _search.text.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _search.clear();
                        _reload();
                      },
                    ),
            ),
          ),
        ),
        if (_kategori.isNotEmpty)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
            child: Row(
              children: [
                ChoiceChip(
                  label: const Text('Semua Kategori'),
                  selected: _catId == null,
                  onSelected: (_) {
                    _catId = null;
                    _reload();
                  },
                ),
                const SizedBox(width: 8),
                for (final k in _kategori) ...[
                  ChoiceChip(
                    label: Text(k.nama),
                    selected: _catId == k.id,
                    onSelected: (_) {
                      _catId = _catId == k.id ? null : k.id;
                      _reload();
                    },
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
          child: Row(
            children: [
              for (final s in const [['', 'Semua'], ['tersedia', 'Tersedia'], ['habis', 'Habis']]) ...[
                FilterChip(
                  label: Text(s[1]),
                  selected: _status == s[0],
                  selectedColor: AppTheme.pinkMuda,
                  onSelected: (_) {
                    _status = s[0];
                    _reload();
                  },
                ),
                const SizedBox(width: 8),
              ],
            ],
          ),
        ),
        Expanded(
          child: FutureBuilder<List<Buku>>(
            future: _f,
            builder: (c, s) {
              if (s.connectionState != ConnectionState.done) {
                return const SkeletonGrid(count: 6, childAspectRatio: 0.75);
              }
              if (s.hasError) {
                return ErrorView(message: errText(s.error!), onRetry: _reload);
              }
              final list = s.data!;
              if (list.isEmpty) {
                return const EmptyState(
                  icon: Icons.search_off_rounded,
                  title: 'Buku tidak ditemukan',
                  subtitle: 'Coba ubah kata kunci pencarian atau pilih kategori lain.',
                );
              }
              return AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: RefreshIndicator(
                  key: ValueKey('katalog-${list.length}-$_catId-$_status'),
                  onRefresh: () async => _reload(),
                  child: GridView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      mainAxisExtent: 244,
                    ),
                    itemCount: list.length,
                    itemBuilder: (c, i) {
                      final b = list[i];
                      final palette = pastelFor(b.kategori.isEmpty ? b.judul : b.kategori);
                      final inisial = (b.judul.isNotEmpty ? b.judul[0] : 'B').toUpperCase();
                      return FadeInCard(
                        index: i,
                        child: Container(
                          decoration: AppTheme.softCardDecoration(),
                          child: Material(
                            color: Colors.transparent,
                            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                              onTap: () => _detail(b),
                              child: Padding(
                                padding: const EdgeInsets.all(10),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Container(
                                        width: double.infinity,
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                            colors: [palette.bg, palette.gradientEnd],
                                          ),
                                          borderRadius: BorderRadius.circular(14),
                                        ),
                                        child: Stack(
                                          children: [
                                            Center(
                                              child: Column(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Icon(Icons.menu_book_rounded, size: 30, color: palette.fg),
                                                  const SizedBox(height: 4),
                                                  Text(
                                                    inisial,
                                                    style: TextStyle(
                                                      fontSize: 22,
                                                      fontWeight: FontWeight.w800,
                                                      color: palette.fg,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            if (b.kategori.isNotEmpty)
                                              Positioned(
                                                top: 8,
                                                left: 8,
                                                right: 8,
                                                child: Align(
                                                  alignment: Alignment.topLeft,
                                                  child: Container(
                                                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                                                    decoration: BoxDecoration(
                                                      color: Colors.white.withValues(alpha: 0.85),
                                                      borderRadius: BorderRadius.circular(10),
                                                    ),
                                                    child: Text(
                                                      b.kategori,
                                                      maxLines: 1,
                                                      overflow: TextOverflow.ellipsis,
                                                      style: TextStyle(
                                                        fontSize: 10.5,
                                                        fontWeight: FontWeight.w700,
                                                        color: palette.fg,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      b.judul,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context).textTheme.titleSmall?.copyWith(height: 1.25),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      b.penulis.isEmpty ? b.kode : b.penulis,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context).textTheme.bodySmall,
                                    ),
                                    const SizedBox(height: 8),
                                    StatusBadge.stok(b.stok, showCount: false),
                                  ],
                                ),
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
    );
  }
}
