import 'package:flutter/material.dart';
import '../utils/app_theme.dart';

/// Lencana status berwarna pastel untuk stok buku dan status peminjaman.
class StatusBadge extends StatelessWidget {
  final String label;
  final Color color;
  final Color backgroundColor;
  final IconData? icon;

  const StatusBadge({
    super.key,
    required this.label,
    required this.color,
    required this.backgroundColor,
    this.icon,
  });

  factory StatusBadge.pinjaman({
    required String status,
    required bool terlambat,
  }) {
    if (status == 'dikembalikan') {
      return const StatusBadge(
        label: 'Dikembalikan',
        color: AppTheme.hijau,
        backgroundColor: AppTheme.hijauMuda,
        icon: Icons.check_circle_outline,
      );
    }
    if (terlambat) {
      return const StatusBadge(
        label: 'Terlambat',
        color: AppTheme.merah,
        backgroundColor: AppTheme.merahMuda,
        icon: Icons.warning_amber_rounded,
      );
    }
    return const StatusBadge(
      label: 'Dipinjam',
      color: AppTheme.oranye,
      backgroundColor: AppTheme.oranyeMuda,
      icon: Icons.schedule,
    );
  }

  factory StatusBadge.stok(int stok, {bool showCount = true}) {
    if (stok > 0) {
      return StatusBadge(
        label: showCount ? 'Stok $stok' : 'Tersedia',
        color: AppTheme.hijau,
        backgroundColor: AppTheme.hijauMuda,
        icon: Icons.check_circle_outline,
      );
    }
    return const StatusBadge(
      label: 'Habis',
      color: AppTheme.merah,
      backgroundColor: AppTheme.merahMuda,
      icon: Icons.cancel_outlined,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            maxLines: 1,
            softWrap: false,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
