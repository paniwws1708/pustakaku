import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/api_service.dart';
import '../utils/app_theme.dart';
import 'empty_state.dart';
import 'loading_skeleton.dart';
import 'ui_helpers.dart';

/// Dialog CRUD kategori: lihat, tambah, ubah, hapus.
class KategoriDialog extends StatefulWidget {
  const KategoriDialog({super.key});
  @override
  State<KategoriDialog> createState() => _KategoriDialogState();
}

class _KategoriDialogState extends State<KategoriDialog> {
  final _nama = TextEditingController();
  List<Kategori> _list = [];
  Kategori? _edit;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _nama.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final k = await ApiService.getKategori();
      if (mounted) setState(() => _list = k);
    } catch (e) {
      if (mounted) showMsg(context, errText(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _simpan() async {
    final n = _nama.text.trim();
    if (n.isEmpty) return;
    try {
      await ApiService.simpanKategori(Kategori(id: _edit?.id, nama: n));
      _nama.clear();
      setState(() => _edit = null);
      await _load();
    } catch (e) {
      if (mounted) showMsg(context, errText(e));
    }
  }

  Future<void> _hapus(Kategori k) async {
    if (!await konfirmasi(context, 'Hapus kategori', 'Hapus kategori "${k.nama}"?')) return;
    try {
      await ApiService.hapusKategori(k.id!);
      await _load();
    } catch (e) {
      if (mounted) showMsg(context, errText(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.category_outlined, color: AppTheme.hijau),
          SizedBox(width: 8),
          Text('Kategori Buku'),
        ],
      ),
      content: SizedBox(
        width: double.maxFinite,
        height: 360,
        child: Column(
          children: [
            Expanded(
              child: _loading
                  ? const SkeletonList(count: 4, padding: EdgeInsets.zero)
                  : _list.isEmpty
                      ? const EmptyState(
                          icon: Icons.category_outlined,
                          title: 'Belum ada kategori',
                          subtitle: 'Tambahkan kategori di bawah untuk mengelompokkan buku.',
                        )
                      : ListView.separated(
                          itemCount: _list.length,
                          separatorBuilder: (_, __) => const Divider(height: 1),
                          itemBuilder: (c, i) {
                            final k = _list[i];
                            return ListTile(
                              dense: true,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                              leading: CircleAvatar(
                                radius: 16,
                                backgroundColor: AppTheme.hijauMuda,
                                child: Text(
                                  k.nama.isEmpty ? '?' : k.nama[0].toUpperCase(),
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.hijau,
                                  ),
                                ),
                              ),
                              title: Text(k.nama),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    tooltip: 'Ubah',
                                    icon: const Icon(Icons.edit_outlined, size: 20, color: AppTheme.hijau),
                                    onPressed: () => setState(() {
                                      _edit = k;
                                      _nama.text = k.nama;
                                    }),
                                  ),
                                  IconButton(
                                    tooltip: 'Hapus',
                                    icon: const Icon(Icons.delete_outline, size: 20, color: AppTheme.merah),
                                    onPressed: () => _hapus(k),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
            ),
            const Divider(),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _nama,
                    decoration: InputDecoration(
                      labelText: _edit == null ? 'Kategori baru' : 'Ubah kategori',
                      isDense: true,
                    ),
                    onSubmitted: (_) => _simpan(),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: _simpan,
                  child: Text(_edit == null ? 'Tambah' : 'Simpan'),
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        if (_edit != null)
          TextButton(
            onPressed: () {
              _nama.clear();
              setState(() => _edit = null);
            },
            child: const Text('Batal Edit'),
          ),
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Tutup')),
      ],
    );
  }
}
