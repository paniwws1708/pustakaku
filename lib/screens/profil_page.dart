import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/session_service.dart';
import '../utils/app_theme.dart';
import '../widgets/ui_helpers.dart';
import 'login_page.dart';

class ProfilPage extends StatelessWidget {
  final User user;
  const ProfilPage({super.key, required this.user});

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(children: [
          SizedBox(width: 100, child: Text(label, style: const TextStyle(color: Colors.grey))),
          Expanded(child: Text(value.isEmpty ? '-' : value, style: const TextStyle(fontWeight: FontWeight.w600))),
        ]),
      );

  Future<void> _logout(BuildContext context) async {
    if (!await konfirmasi(context, 'Keluar', 'Yakin ingin keluar dari akun ini?')) return;
    await SessionService.clear();
    if (!context.mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (r) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(padding: const EdgeInsets.all(20), children: [
      Center(
        child: CircleAvatar(
          radius: 44,
          backgroundColor: AppTheme.pinkMuda,
          child: Text(user.nama.isEmpty ? '?' : user.nama[0].toUpperCase(),
              style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: AppTheme.pink)),
        ),
      ),
      const SizedBox(height: 12),
      Center(child: Text(user.nama, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold))),
      const SizedBox(height: 4),
      Center(child: Chip(label: Text(user.isAdmin ? 'Admin / Petugas' : 'Anggota'))),
      const SizedBox(height: 12),
      Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Column(children: [
            _row('Username', user.username),
            const Divider(height: 1),
            _row('NIM', user.nim),
          ]),
        ),
      ),
      const SizedBox(height: 16),
      OutlinedButton.icon(
        icon: const Icon(Icons.logout),
        label: const Text('Keluar'),
        onPressed: () => _logout(context),
      ),
    ]);
  }
}
