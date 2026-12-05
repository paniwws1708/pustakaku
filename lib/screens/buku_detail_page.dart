import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/api_service.dart';
import '../utils/app_theme.dart';
import '../widgets/section_title.dart';
import '../widgets/status_badge.dart';
import '../widgets/ui_helpers.dart';
import 'buku_form_page.dart';

class BukuDetailPage extends StatelessWidget {
  final Buku buku;
  final List<Kategori> kategori;
  const BukuDetailPage({super.key, required this.buku, required this.kategori});

  Future<void> _edit(BuildContext context) async {
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => BukuFormPage(buku: buku, kategori: kategori)),
    );
    if (ok == true && context.mounted) Navigator.pop(context, true);
  }

  Future<void> _hapus(BuildContext context) async {
    if (!await konfirmasi(context, 'Hapus buku', 'Hapus "${buku.judul}"?')) return;
    try {
      await ApiService.hapusBuku(buku.id!);
      if (!context.mounted) return;
      showMsg(context, 'Buku dihapus');
      Navigator.pop(context, true);
    } catch (e) {
      if (context.mounted) showMsg(context, errText(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = pastelFor(buku.kategori.isEmpty ? buku.judul : buku.kategori);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Buku'),
        actions: [
          IconButton(tooltip: 'Edit', icon: const Icon(Icons.edit_outlined), onPressed: () => _edit(context)),
          IconButton(
            tooltip: 'Hapus',
            icon: const Icon(Icons.delete_outline, color: AppTheme.merah),
            onPressed: () => _hapus(context),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [palette.bg, palette.gradientEnd],
                ),
                borderRadius: BorderRadius.circular(AppTheme.radiusLg),
              ),
              child: Row(
                children: [
                  Container(
                    width: 60,
                    height: 76,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(Icons.menu_book_rounded, size: 32, color: palette.fg),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        StatusBadge.stok(buku.stok),
                        const SizedBox(height: 8),
                        Text(
                          buku.judul,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        if (buku.penulis.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            buku.penulis,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppTheme.teksGelap),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: AppTheme.softCardDecoration(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionTitle(title: 'Informasi Buku', icon: Icons.info_outline),
                  const SizedBox(height: 10),
                  detailRow(context, 'Kode', buku.kode),
                  const Divider(height: 1),
                  detailRow(context, 'Penulis', buku.penulis),
                  const Divider(height: 1),
                  detailRow(context, 'Penerbit', buku.penerbit),
                  const Divider(height: 1),
                  detailRow(context, 'Tahun', buku.tahun == 0 ? '' : '${buku.tahun}'),
                  const Divider(height: 1),
                  detailRow(context, 'Kategori', buku.kategori),
                  const Divider(height: 1),
                  detailRow(context, 'Stok', '${buku.stok} eksemplar'),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _hapus(context),
                    icon: const Icon(Icons.delete_outline, color: AppTheme.merah),
                    label: const Text('Hapus', style: TextStyle(color: AppTheme.merah)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => _edit(context),
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Edit Buku'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
