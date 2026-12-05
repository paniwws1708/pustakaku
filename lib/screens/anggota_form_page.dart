import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/api_service.dart';
import '../utils/app_theme.dart';
import '../widgets/section_title.dart';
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
                        title: 'Identitas Anggota',
                        icon: Icons.badge_outlined,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _nim,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'NIM',
                          prefixIcon: Icon(Icons.numbers),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'NIM wajib diisi' : null,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _nama,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Nama lengkap',
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Nama wajib diisi' : null,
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
                        title: 'Akademik & Kontak',
                        icon: Icons.contact_phone_outlined,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _prodi,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Program studi',
                          prefixIcon: Icon(Icons.school_outlined),
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _hp,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: 'No. HP',
                          prefixIcon: Icon(Icons.phone_outlined),
                        ),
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
