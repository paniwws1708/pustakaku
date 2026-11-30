import 'dart:async';
import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/api_service.dart';
import '../widgets/kategori_dialog.dart';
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

  void _reload() => setState(() => _f = _fetch());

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

  Future<void> _kelolaKategori() async {
    await showDialog(context: context, builder: (_) => const KategoriDialog());
    await _loadKategori();
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(),
        child: const Icon(Icons.add),
      ),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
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
          child: Row(children: [
            DropdownButton<int?>(
              value: _catId,
              hint: const Text('Kategori'),
              items: [
                const DropdownMenuItem<int?>(value: null, child: Text('Semua kategori')),
                ..._kategori.map((k) => DropdownMenuItem<int?>(value: k.id, child: Text(k.nama))),
              ],
              onChanged: (v) {
                _catId = v;
                _reload();
              },
            ),
            const SizedBox(width: 12),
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
            IconButton(tooltip: 'Kelola kategori', icon: const Icon(Icons.category), onPressed: _kelolaKategori),
          ]),
        ),
        Expanded(
          child: FutureBuilder<List<Buku>>(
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
              if (list.isEmpty) return const Center(child: Text('Tidak ada buku'));
              return RefreshIndicator(
                onRefresh: () async => _reload(),
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                  itemCount: list.length,
                  itemBuilder: (c, i) {
                    final b = list[i];
                    final ada = b.stok > 0;
                    return Card(
                      child: ListTile(
                        onTap: () => _openDetail(b),
                        title: Text(b.judul, maxLines: 1, overflow: TextOverflow.ellipsis),
                        subtitle: Text(
                          [if (b.penulis.isNotEmpty) b.penulis, if (b.kategori.isNotEmpty) b.kategori].join(' • '),
                        ),
                        trailing: Chip(
                          label: Text(ada ? 'Stok ${b.stok}' : 'Habis'),
                          backgroundColor: ada ? Colors.green.shade50 : Colors.red.shade50,
                        ),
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
