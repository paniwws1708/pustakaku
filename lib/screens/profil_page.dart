import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/session_service.dart';
import '../utils/app_theme.dart';
import '../widgets/section_title.dart';
import '../widgets/ui_helpers.dart';
import 'login_page.dart';

class ProfilPage extends StatelessWidget {
  final User user;
  const ProfilPage({super.key, required this.user});

  Widget _infoRow(BuildContext context, IconData icon, String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.hijauMuda,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 18, color: AppTheme.hijau),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 2),
                  Text(
                    value.isEmpty ? '-' : value,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
          ],
        ),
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
    final inisial = user.nama.isEmpty ? '?' : user.nama[0].toUpperCase();
    final roleLabel = user.isAdmin ? 'Admin / Petugas' : 'Anggota';

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          decoration: AppTheme.softCardDecoration(radius: AppTheme.radiusLg),
          child: Column(
            children: [
              Container(
                width: 92,
                height: 92,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppTheme.hijau, AppTheme.pinkGradien],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x1F4E9F7D),
                      blurRadius: 14,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    inisial,
                    style: const TextStyle(
                      fontSize: 38,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                user.nama,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: AppTheme.pinkMuda,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  roleLabel,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.pink,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: AppTheme.softCardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionTitle(title: 'Informasi Akun', icon: Icons.person_outline),
              const SizedBox(height: 6),
              _infoRow(context, Icons.badge_outlined, 'Nama Lengkap', user.nama),
              const Divider(height: 1),
              _infoRow(context, Icons.alternate_email, 'Username', user.username),
              const Divider(height: 1),
              _infoRow(context, Icons.numbers, 'NIM', user.nim),
              const Divider(height: 1),
              _infoRow(context, Icons.verified_user_outlined, 'Role', roleLabel),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: AppTheme.softCardDecoration(
            color: AppTheme.hijauMuda.withValues(alpha: 0.45),
          ),
          child: const Row(
            children: [
              Icon(Icons.info_outline, size: 18, color: AppTheme.hijau),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Tunjukkan NIM kamu kepada petugas perpustakaan saat meminjam atau mengembalikan buku.',
                  style: TextStyle(fontSize: 12.5, color: AppTheme.teksGelap),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.merah,
              side: BorderSide(color: AppTheme.merah.withValues(alpha: 0.4)),
            ),
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Keluar'),
            onPressed: () => _logout(context),
          ),
        ),
      ],
    );
  }
}
