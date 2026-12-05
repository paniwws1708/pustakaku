import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/models.dart';
import '../services/api_service.dart';
import '../utils/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/error_view.dart';
import '../widgets/loading_skeleton.dart';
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

  Future<void> _reload() async {
    final future = ApiService.getAnggota(q: _search.text.trim());
    setState(() {
      _f = future;
    });
    try {
      await future;
    } catch (_) {}
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _onSearch(String _) {
    setState(() {});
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

  Future<void> _telepon(Anggota a) async {
    final hp = a.noHp.trim();
    if (hp.isEmpty) {
      showMsg(context, 'Nomor HP ${a.nama} belum diisi');
      return;
    }
    await Clipboard.setData(ClipboardData(text: hp));
    if (!mounted) return;
    showMsg(context, 'No. HP ${a.nama}: $hp (disalin)');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.person_add_outlined),
        label: const Text('Anggota'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _search,
              onChanged: _onSearch,
              decoration: InputDecoration(
                hintText: 'Cari nama atau NIM',
                prefixIcon: const Icon(Icons.search),
                isDense: true,
                suffixIcon: _search.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _search.clear();
                          _reload();
                        },
                      ),
              ),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Anggota>>(
              future: _f,
              builder: (c, s) {
                if (s.connectionState != ConnectionState.done) {
                  return const SkeletonList(count: 6);
                }
                if (s.hasError) {
                  return ErrorView(message: errText(s.error!), onRetry: _reload);
                }
                final list = s.data!;
                if (list.isEmpty) {
                  return EmptyState(
                    icon: Icons.people_outline,
                    title: 'Belum ada anggota',
                    subtitle: 'Tambahkan data anggota perpustakaan.',
                    actionLabel: 'Tambah Anggota',
                    onAction: () => _openForm(),
                  );
                }
                return AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: RefreshIndicator(
                    key: ValueKey('anggota-${list.length}'),
                    onRefresh: () async => _reload(),
                    child: ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 92),
                      itemCount: list.length,
                      itemBuilder: (c, i) {
                        final a = list[i];
                        final palette = pastelFor(a.nama);
                        final inisial = a.nama.isEmpty ? '?' : a.nama[0].toUpperCase();
                        return FadeInCard(
                          index: i,
                          child: Card(
                            child: InkWell(
                              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                              onTap: () => _openForm(a),
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 46,
                                      height: 46,
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: [palette.bg, palette.gradientEnd],
                                        ),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Center(
                                        child: Text(
                                          inisial,
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.w800,
                                            color: palette.fg,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            a.nama,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: Theme.of(context).textTheme.titleSmall,
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            [a.nim, if (a.prodi.isNotEmpty) a.prodi].join(' • '),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: Theme.of(context).textTheme.bodySmall,
                                          ),
                                          if (a.noHp.isNotEmpty) ...[
                                            const SizedBox(height: 2),
                                            Text(
                                              a.noHp,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodySmall
                                                  ?.copyWith(color: AppTheme.hijau, fontWeight: FontWeight.w500),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: 'Hubungi / Salin No. HP',
                                      icon: Icon(
                                        Icons.phone_outlined,
                                        color: a.noHp.trim().isEmpty ? Colors.grey.shade400 : AppTheme.hijau,
                                      ),
                                      onPressed: () => _telepon(a),
                                    ),
                                    IconButton(
                                      tooltip: 'Hapus',
                                      icon: const Icon(Icons.delete_outline, color: AppTheme.merah),
                                      onPressed: () => _hapus(a),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
