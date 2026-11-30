import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/api_service.dart';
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
      text: (widget.buku?.tahun ?? 0) == 0 ? '' : '${widget.buku!.tahun}');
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

  Widget _gap() => const SizedBox(height: 14);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_edit ? 'Edit Buku' : 'Tambah Buku')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _form,
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              TextFormField(
                controller: _kode,
                decoration: const InputDecoration(labelText: 'Kode buku'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Kode wajib diisi' : null,
              ),
              _gap(),
              TextFormField(
                controller: _judul,
                decoration: const InputDecoration(labelText: 'Judul'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Judul wajib diisi' : null,
              ),
              _gap(),
              TextFormField(controller: _penulis, decoration: const InputDecoration(labelText: 'Penulis')),
              _gap(),
              TextFormField(controller: _penerbit, decoration: const InputDecoration(labelText: 'Penerbit')),
              _gap(),
              Row(children: [
                Expanded(
                  child: TextFormField(
                    controller: _tahun,
                    keyboardType: TextInputType.number,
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
              ]),
              _gap(),
              DropdownButtonFormField<int?>(
                value: _catId,
                decoration: const InputDecoration(labelText: 'Kategori'),
                items: [
                  const DropdownMenuItem<int?>(value: null, child: Text('Tanpa kategori')),
                  ...widget.kategori.map((k) => DropdownMenuItem<int?>(value: k.id, child: Text(k.nama))),
                ],
                onChanged: (v) => setState(() => _catId = v),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _loading ? null : _simpan,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: _loading
                      ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text('Simpan'),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
