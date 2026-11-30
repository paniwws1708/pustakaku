import 'dart:async';
import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/api_service.dart';
import '../widgets/ui_helpers.dart';
import 'anggota_form_page.dart';

class AnggotaPage extends StatefulWidget {
  const AnggotaPage({super.key});
  @override
  State<AnggotaPage> createState() => _AnggotaPageState();
}

class _AnggotaPageState extends State<AnggotaPage> {
  final _search = TextEditingController();
  Timer? _debounce;
  late Future<List<Anggota>> _f = ApiService.getAnggota();

  void _reload() => setState(() => _f = ApiService.getAnggota(q: _search.text.trim()));

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _onSearch(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), _reload);
  }

  Future<void> _openForm([Anggota? a]) async {
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => AnggotaFormPage(anggota: a)),
    );
    if (ok == true) _reload();
  }

  Future<void> _hapus(Anggota a) async {
    if (!await konfirmasi(context, 'Hapus anggota', 'Hapus "${a.nama}"?')) return;
    try {
      await ApiService.hapusAnggota(a.id!);
      if (mounted) showMsg(context, 'Anggota dihapus');
      _reload();
    } catch (e) {
      if (mounted) showMsg(context, errText(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton(onPressed: () => _openForm(), child: const Icon(Icons.person_add)),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            controller: _search,
            onChanged: _onSearch,
            decoration: const InputDecoration(
              hintText: 'Cari nama atau NIM',
              prefixIcon: Icon(Icons.search),
              isDense: true,
            ),
          ),
        ),
        Expanded(
          child: FutureBuilder<List<Anggota>>(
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
              if (list.isEmpty) return const Center(child: Text('Belum ada anggota'));
              return RefreshIndicator(
                onRefresh: () async => _reload(),
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 88),
                  itemCount: list.length,
                  itemBuilder: (c, i) {
                    final a = list[i];
                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(child: Text(a.nama.isEmpty ? '?' : a.nama[0].toUpperCase())),
                        title: Text(a.nama),
                        subtitle: Text([a.nim, if (a.prodi.isNotEmpty) a.prodi].join(' • ')),
                        onTap: () => _openForm(a),
                        trailing: IconButton(icon: const Icon(Icons.delete), onPressed: () => _hapus(a)),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ]),
    );
  }
}
