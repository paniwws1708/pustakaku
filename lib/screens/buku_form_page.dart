import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/api_service.dart';
import '../utils/app_theme.dart';
import '../widgets/section_title.dart';
import '../widgets/ui_helpers.dart';

class BukuFormPage extends StatefulWidget {
  final Buku? buku;
  final List<Kategori> kategori;
  const BukuFormPage({super.key, this.buku, required this.kategori});
  @override
  State<BukuFormPage> createState() => _BukuFormPageState();
}

class _BukuFormPageState extends State<BukuFormPage> {
  final _form = GlobalKey<FormState>();
  late final _kode = TextEditingController(text: widget.buku?.kode ?? '');
  late final _judul = TextEditingController(text: widget.buku?.judul ?? '');
  late final _penulis = TextEditingController(text: widget.buku?.penulis ?? '');
  late final _penerbit = TextEditingController(text: widget.buku?.penerbit ?? '');
  late final _tahun = TextEditingController(
    text: (widget.buku?.tahun ?? 0) == 0 ? '' : '${widget.buku!.tahun}',
  );
  late final _stok = TextEditingController(text: '${widget.buku?.stok ?? 1}');
  int? _catId;
  bool _loading = false;

  bool get _edit => widget.buku != null;

  @override
  void initState() {
    super.initState();
    final c = widget.buku?.categoryId;
    _catId = widget.kategori.any((k) => k.id == c) ? c : null;
  }

  @override
  void dispose() {
    for (final c in [_kode, _judul, _penulis, _penerbit, _tahun, _stok]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _simpan() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await ApiService.simpanBuku(Buku(
        id: widget.buku?.id,
        kode: _kode.text.trim(),
        judul: _judul.text.trim(),
        penulis: _penulis.text.trim(),
        penerbit: _penerbit.text.trim(),
        tahun: int.tryParse(_tahun.text.trim()) ?? 0,
        stok: int.tryParse(_stok.text.trim()) ?? 0,
        categoryId: _catId,
      ));
      if (!mounted) return;
      showMsg(context, _edit ? 'Buku diperbarui' : 'Buku ditambahkan');
      Navigator.pop(context, true);
    } catch (e) {
      if (mounted) showMsg(context, errText(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_edit ? 'Edit Buku' : 'Tambah Buku')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: AppTheme.softCardDecoration(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SectionTitle(
                        title: 'Informasi Utama',
                        icon: Icons.menu_book_outlined,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _kode,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Kode buku',
                          prefixIcon: Icon(Icons.qr_code_2_outlined),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Kode wajib diisi' : null,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _judul,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Judul buku',
                          prefixIcon: Icon(Icons.title_outlined),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Judul wajib diisi' : null,
                      ),
                      const SizedBox(height: 14),
                      DropdownButtonFormField<int?>(
                        initialValue: _catId,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Kategori',
                          prefixIcon: Icon(Icons.category_outlined),
                        ),
                        items: [
                          const DropdownMenuItem<int?>(value: null, child: Text('Tanpa kategori')),
                          ...widget.kategori.map((k) => DropdownMenuItem<int?>(value: k.id, child: Text(k.nama))),
                        ],
                        onChanged: (v) => setState(() => _catId = v),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: AppTheme.softCardDecoration(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SectionTitle(
                        title: 'Detail Penerbitan & Stok',
                        icon: Icons.inventory_2_outlined,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _penulis,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Penulis',
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _penerbit,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Penerbit',
                          prefixIcon: Icon(Icons.business_outlined),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _tahun,
                              keyboardType: TextInputType.number,
                              textInputAction: TextInputAction.next,
                              decoration: const InputDecoration(labelText: 'Tahun'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _stok,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(labelText: 'Stok'),
                              validator: (v) {
                                final n = int.tryParse((v ?? '').trim());
                                return (n == null || n < 0) ? 'Stok tidak valid' : null;
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _loading ? null : _simpan,
                    child: _loading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : const Text('Simpan'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
