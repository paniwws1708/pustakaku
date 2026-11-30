import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/api_service.dart';
import '../widgets/ui_helpers.dart';

class AnggotaFormPage extends StatefulWidget {
  final Anggota? anggota;
  const AnggotaFormPage({super.key, this.anggota});
  @override
  State<AnggotaFormPage> createState() => _AnggotaFormPageState();
}

class _AnggotaFormPageState extends State<AnggotaFormPage> {
  final _form = GlobalKey<FormState>();
  late final _nim = TextEditingController(text: widget.anggota?.nim ?? '');
  late final _nama = TextEditingController(text: widget.anggota?.nama ?? '');
  late final _prodi = TextEditingController(text: widget.anggota?.prodi ?? '');
  late final _hp = TextEditingController(text: widget.anggota?.noHp ?? '');
  bool _loading = false;

  bool get _edit => widget.anggota != null;

  @override
  void dispose() {
    for (final c in [_nim, _nama, _prodi, _hp]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _simpan() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await ApiService.simpanAnggota(Anggota(
        id: widget.anggota?.id,
        nim: _nim.text.trim(),
        nama: _nama.text.trim(),
        prodi: _prodi.text.trim(),
        noHp: _hp.text.trim(),
      ));
      if (!mounted) return;
      showMsg(context, _edit ? 'Anggota diperbarui' : 'Anggota ditambahkan');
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
      appBar: AppBar(title: Text(_edit ? 'Edit Anggota' : 'Tambah Anggota')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _form,
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              TextFormField(
                controller: _nim,
                decoration: const InputDecoration(labelText: 'NIM'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'NIM wajib diisi' : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _nama,
                decoration: const InputDecoration(labelText: 'Nama'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Nama wajib diisi' : null,
              ),
              const SizedBox(height: 14),
              TextFormField(controller: _prodi, decoration: const InputDecoration(labelText: 'Program studi')),
              const SizedBox(height: 14),
              TextFormField(
                controller: _hp,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'No. HP'),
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
