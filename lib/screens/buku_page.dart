import 'dart:async';
import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/api_service.dart';
import '../utils/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/error_view.dart';
import '../widgets/kategori_dialog.dart';
import '../widgets/loading_skeleton.dart';
import '../widgets/status_badge.dart';
import '../widgets/ui_helpers.dart';
import 'buku_detail_page.dart';
import 'buku_form_page.dart';

class BukuPage extends StatefulWidget {
  const BukuPage({super.key});
  @override
  State<BukuPage> createState() => _BukuPageState();
}

class _BukuPageState extends State<BukuPage> {
  final _search = TextEditingController();
  Timer? _debounce;
  List<Kategori> _kategori = [];
  int? _catId;
  String _status = ''; // '', 'tersedia', 'habis'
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
      if (!mounted) return;
      setState(() {
        _kategori = k;
        if (_catId != null && !k.any((e) => e.id == _catId)) _catId = null;
      });
    } catch (_) {}
  }

  void _onSearch(String _) {
    setState(() {});
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), _reload);
  }

  Future<void> _openForm([Buku? b]) async {
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => BukuFormPage(buku: b, kategori: _kategori)),
    );
    if (ok == true) _reload();
  }

  Future<void> _openDetail(Buku b) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => BukuDetailPage(buku: b, kategori: _kategori)),
    );
    if (changed == true) _reload();
  }

  Future<void> _hapus(Buku b) async {
    if (!await konfirmasi(context, 'Hapus buku', 'Hapus "${b.judul}"?')) return;
    try {
      await ApiService.hapusBuku(b.id!);
      if (mounted) showMsg(context, 'Buku dihapus');
      _reload();
    } catch (e) {
      if (mounted) showMsg(context, errText(e));
    }
  }

  Future<void> _kelolaKategori() async {
    await showDialog(context: context, builder: (_) => const KategoriDialog());
    await _loadKategori();
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('Buku'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _search,
              onChanged: _onSearch,
              decoration: InputDecoration(
                hintText: 'Cari judul, penulis, atau kode',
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
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                for (final s in const [['', 'Semua'], ['tersedia', 'Tersedia'], ['habis', 'Habis']]) ...[
                  ChoiceChip(
                    label: Text(s[1]),
                    selected: _status == s[0],
                    onSelected: (_) {
                      _status = s[0];
                      _reload();
                    },
                  ),
                  const SizedBox(width: 8),
                ],
                ActionChip(
                  avatar: const Icon(Icons.category_outlined, size: 16, color: AppTheme.pink),
                  label: const Text('Kelola Kategori'),
                  onPressed: _kelolaKategori,
                ),
              ],
            ),
          ),
          if (_kategori.isNotEmpty) ...[
            const SizedBox(height: 6),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  FilterChip(
                    label: const Text('Semua kategori'),
                    selected: _catId == null,
                    selectedColor: AppTheme.pinkMuda,
                    onSelected: (_) {
                      _catId = null;
                      _reload();
                    },
                  ),
                  const SizedBox(width: 8),
                  for (final k in _kategori) ...[
                    FilterChip(
                      label: Text(k.nama),
                      selected: _catId == k.id,
                      selectedColor: AppTheme.pinkMuda,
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
          ],
          const SizedBox(height: 4),
          Expanded(
            child: FutureBuilder<List<Buku>>(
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
                    icon: Icons.menu_book_outlined,
                    title: 'Tidak ada buku ditemukan',
                    subtitle: 'Tambahkan buku baru atau ubah kata kunci pencarian.',
                    actionLabel: 'Tambah Buku',
                    onAction: () => _openForm(),
                  );
                }
                return AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: RefreshIndicator(
                    key: ValueKey('buku-${list.length}-$_catId-$_status'),
                    onRefresh: () async => _reload(),
                    child: ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 92),
                      itemCount: list.length,
                      itemBuilder: (c, i) {
                        final b = list[i];
                        final palette = pastelFor(b.kategori.isEmpty ? b.judul : b.kategori);
                        final inisial = (b.kategori.isNotEmpty ? b.kategori[0] : (b.judul.isNotEmpty ? b.judul[0] : 'B'))
                            .toUpperCase();
                        return FadeInCard(
                          index: i,
                          child: Card(
                            child: InkWell(
                              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                              onTap: () => _openDetail(b),
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(12, 12, 6, 12),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 48,
                                      height: 54,
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: [palette.bg, palette.gradientEnd],
                                        ),
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      child: Center(
                                        child: Text(
                                          inisial,
                                          style: TextStyle(
                                            fontSize: 20,
                                            fontWeight: FontWeight.w800,
                                            color: palette.fg,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            b.judul,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: Theme.of(context).textTheme.titleSmall,
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            [
                                              b.kode,
                                              if (b.penulis.isNotEmpty) b.penulis,
                                              if (b.kategori.isNotEmpty) b.kategori,
                                            ].join(' • '),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: Theme.of(context).textTheme.bodySmall,
                                          ),
                                          const SizedBox(height: 6),
                                          StatusBadge.stok(b.stok),
                                        ],
                                      ),
                                    ),
                                    PopupMenuButton<String>(
                                      icon: const Icon(Icons.more_vert, color: AppTheme.teksRedup),
                                      onSelected: (v) {
                                        if (v == 'edit') _openForm(b);
                                        if (v == 'hapus') _hapus(b);
                                      },
                                      itemBuilder: (_) => const [
                                        PopupMenuItem(
                                          value: 'edit',
                                          child: Row(
                                            children: [
                                              Icon(Icons.edit_outlined, size: 18, color: AppTheme.hijau),
                                              SizedBox(width: 8),
                                              Text('Edit'),
                                            ],
                                          ),
                                        ),
                                        PopupMenuItem(
                                          value: 'hapus',
                                          child: Row(
                                            children: [
                                              Icon(Icons.delete_outline, size: 18, color: AppTheme.merah),
                                              SizedBox(width: 8),
                                              Text('Hapus'),
                                            ],
                                          ),
                                        ),
                                      ],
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
