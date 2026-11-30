import 'dart:async';
import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/api_service.dart';
import '../utils/format.dart';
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

  void _reload() => setState(() => _f = _fetch());

  Future<void> _loadKategori() async {
    try {
      final k = await ApiService.getKategori();
      if (mounted) setState(() => _kategori = k);
    } catch (_) {}
  }

  void _onSearch(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), _reload);
  }

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(width: 90, child: Text(label, style: const TextStyle(color: Colors.grey))),
          Expanded(child: Text(value.isEmpty ? '-' : value)),
        ]),
      );

  void _detail(Buku b) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (c) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(b.judul, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          _row('Kode', b.kode),
          _row('Penulis', b.penulis),
          _row('Penerbit', b.penerbit),
          _row('Tahun', b.tahun == 0 ? '' : '${b.tahun}'),
          _row('Kategori', b.kategori),
          _row('Ketersediaan', b.stok > 0 ? 'Tersedia (${b.stok})' : 'Sedang habis'),
          const SizedBox(height: 8),
          Text('Peminjaman dilakukan di petugas perpustakaan. Lama pinjam ${7} hari.',
              style: const TextStyle(color: Colors.grey, fontSize: 12)),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: TextField(
          controller: _search,
          onChanged: _onSearch,
          decoration: const InputDecoration(
            hintText: 'Cari judul, penulis, atau kode',
            prefixIcon: Icon(Icons.search),
            isDense: true,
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
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                itemCount: list.length,
                itemBuilder: (c, i) {
                  final b = list[i];
                  final ada = b.stok > 0;
                  return Card(
                    child: ListTile(
                      onTap: () => _detail(b),
                      title: Text(b.judul, maxLines: 1, overflow: TextOverflow.ellipsis),
                      subtitle: Text([if (b.penulis.isNotEmpty) b.penulis, if (b.kategori.isNotEmpty) b.kategori].join(' • ')),
                      trailing: Chip(
                        label: Text(ada ? 'Tersedia' : 'Habis'),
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
    ]);
  }
}
