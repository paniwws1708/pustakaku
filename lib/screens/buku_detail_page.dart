import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/api_service.dart';
import '../widgets/ui_helpers.dart';
import 'buku_form_page.dart';

class BukuDetailPage extends StatelessWidget {
  final Buku buku;
  final List<Kategori> kategori;
  const BukuDetailPage({super.key, required this.buku, required this.kategori});

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(width: 110, child: Text(label, style: const TextStyle(color: Colors.grey))),
          Expanded(child: Text(value.isEmpty ? '-' : value)),
        ]),
      );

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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Buku'),
        actions: [
          IconButton(icon: const Icon(Icons.edit), onPressed: () => _edit(context)),
          IconButton(icon: const Icon(Icons.delete), onPressed: () => _hapus(context)),
        ],
      ),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Text(buku.judul, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        _row('Kode', buku.kode),
        _row('Penulis', buku.penulis),
        _row('Penerbit', buku.penerbit),
        _row('Tahun', buku.tahun == 0 ? '' : '${buku.tahun}'),
        _row('Kategori', buku.kategori),
        _row('Stok', '${buku.stok}'),
      ]),
    );
  }
}
