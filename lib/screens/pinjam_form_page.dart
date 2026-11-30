import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/api_service.dart';
import '../utils/constants.dart';
import '../utils/format.dart';
import '../widgets/ui_helpers.dart';

class PinjamFormPage extends StatefulWidget {
  const PinjamFormPage({super.key});
  @override
  State<PinjamFormPage> createState() => _PinjamFormPageState();
}

class _PinjamFormPageState extends State<PinjamFormPage> {
  List<Buku> _buku = [];
  List<Anggota> _anggota = [];
  int? _bukuId;
  int? _anggotaId;
  bool _loading = true;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final b = await ApiService.getBuku(status: 'tersedia');
      final a = await ApiService.getAnggota();
      if (!mounted) return;
      setState(() {
        _buku = b;
        _anggota = a;
      });
    } catch (e) {
      if (mounted) setState(() => _error = errText(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _pinjam() async {
    if (_bukuId == null || _anggotaId == null) {
      showMsg(context, 'Pilih buku dan anggota terlebih dahulu');
      return;
    }
    setState(() => _saving = true);
    try {
      final msg = await ApiService.pinjam(_bukuId!, _anggotaId!);
      if (!mounted) return;
      showMsg(context, msg);
      Navigator.pop(context, true);
    } catch (e) {
      if (mounted) showMsg(context, errText(e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Peminjaman Baru')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Text(_error!, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    FilledButton(onPressed: _load, child: const Text('Coba lagi')),
                  ]),
                )
              : SafeArea(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      DropdownButtonFormField<int?>(
                        value: _bukuId,
                        isExpanded: true,
                        decoration: const InputDecoration(labelText: 'Buku (hanya yang tersedia)'),
                        items: _buku
                            .map((b) => DropdownMenuItem<int?>(
                                  value: b.id,
                                  child: Text('${b.judul} (stok ${b.stok})', overflow: TextOverflow.ellipsis),
                                ))
                            .toList(),
                        onChanged: (v) => setState(() => _bukuId = v),
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<int?>(
                        value: _anggotaId,
                        isExpanded: true,
                        decoration: const InputDecoration(labelText: 'Anggota'),
                        items: _anggota
                            .map((a) => DropdownMenuItem<int?>(
                                  value: a.id,
                                  child: Text('${a.nama} (${a.nim})', overflow: TextOverflow.ellipsis),
                                ))
                            .toList(),
                        onChanged: (v) => setState(() => _anggotaId = v),
                      ),
                      const SizedBox(height: 16),
                      Card(
                        elevation: 0,
                        color: Theme.of(context).colorScheme.secondaryContainer,
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Text(
                            'Lama pinjam ${Const.lamaPinjamHari} hari.\n'
                            'Denda keterlambatan ${rupiah(Const.dendaPerHari)} per hari.',
                          ),
                        ),
                      ),
                      if (_buku.isEmpty || _anggota.isEmpty) ...[
                        const SizedBox(height: 12),
                        Text(
                          _buku.isEmpty ? 'Tidak ada buku yang tersedia.' : 'Belum ada anggota terdaftar.',
                          style: const TextStyle(color: Colors.red),
                        ),
                      ],
                      const SizedBox(height: 24),
                      FilledButton(
                        onPressed: _saving ? null : _pinjam,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          child: _saving
                              ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                              : const Text('Pinjam'),
                        ),
                      ),
                    ]),
                  ),
                ),
    );
  }
}
