import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/api_service.dart';
import '../utils/app_theme.dart';
import '../utils/constants.dart';
import '../utils/format.dart';
import '../widgets/error_view.dart';
import '../widgets/loading_skeleton.dart';
import '../widgets/section_title.dart';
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
          ? const SkeletonList(count: 4)
          : _error != null
              ? ErrorView(message: _error!, onRetry: _load)
              : SafeArea(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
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
                                title: 'Buku & Peminjam',
                                icon: Icons.swap_horiz_rounded,
                              ),
                              const SizedBox(height: 16),
                              DropdownButtonFormField<int?>(
                                initialValue: _bukuId,
                                isExpanded: true,
                                decoration: const InputDecoration(
                                  labelText: 'Buku (hanya yang tersedia)',
                                  prefixIcon: Icon(Icons.menu_book_outlined),
                                ),
                                items: _buku
                                    .map((b) => DropdownMenuItem<int?>(
                                          value: b.id,
                                          child: Text('${b.judul} (stok ${b.stok})', overflow: TextOverflow.ellipsis),
                                        ))
                                    .toList(),
                                onChanged: (v) => setState(() => _bukuId = v),
                              ),
                              const SizedBox(height: 14),
                              DropdownButtonFormField<int?>(
                                initialValue: _anggotaId,
                                isExpanded: true,
                                decoration: const InputDecoration(
                                  labelText: 'Anggota',
                                  prefixIcon: Icon(Icons.person_outline),
                                ),
                                items: _anggota
                                    .map((a) => DropdownMenuItem<int?>(
                                          value: a.id,
                                          child: Text('${a.nama} (${a.nim})', overflow: TextOverflow.ellipsis),
                                        ))
                                    .toList(),
                                onChanged: (v) => setState(() => _anggotaId = v),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: AppTheme.softCardDecoration(
                            color: AppTheme.pinkMuda.withValues(alpha: 0.6),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SectionTitle(
                                title: 'Ketentuan Peminjaman',
                                icon: Icons.rule_outlined,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                '• Lama pinjam standar: ${Const.lamaPinjamHari} hari\n'
                                '• Denda keterlambatan: ${rupiah(Const.dendaPerHari)} per hari',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                        if (_buku.isEmpty || _anggota.isEmpty) ...[
                          const SizedBox(height: 12),
                          Text(
                            _buku.isEmpty ? 'Tidak ada buku yang tersedia.' : 'Belum ada anggota terdaftar.',
                            style: const TextStyle(color: AppTheme.merah, fontWeight: FontWeight.w600),
                          ),
                        ],
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            onPressed: _saving ? null : _pinjam,
                            child: _saving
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
    );
  }
}
