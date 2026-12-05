import 'package:flutter/material.dart';
import '../utils/app_theme.dart';

void showMsg(BuildContext context, String msg) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
}

String errText(Object e) => e.toString().replaceFirst('Exception: ', '');

Future<bool> konfirmasi(BuildContext context, String judul, String isi) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(judul),
      content: Text(isi),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Batal')),
        FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Ya')),
      ],
    ),
  );
  return r == true;
}

class PastelPair {
  final Color fg;
  final Color bg;
  final Color gradientEnd;
  const PastelPair(this.fg, this.bg, this.gradientEnd);
}

const _pastelPalettes = [
  PastelPair(AppTheme.hijau, AppTheme.hijauMuda, Color(0xFFBDE6D0)),
  PastelPair(AppTheme.pink, AppTheme.pinkMuda, Color(0xFFF6C4D5)),
  PastelPair(Color(0xFF4F86B8), Color(0xFFE0EFFB), Color(0xFFC3DDF5)),
  PastelPair(Color(0xFF8C67B5), Color(0xFFEEE5FA), Color(0xFFDAC7F4)),
  PastelPair(AppTheme.oranye, AppTheme.oranyeMuda, Color(0xFFFADAB8)),
];

/// Warna pastel konsisten berdasarkan kategori/judul buku atau inisial anggota.
PastelPair pastelFor(String key) {
  final k = key.trim().toLowerCase();
  if (k.isEmpty) return _pastelPalettes[0];
  var hash = 0;
  for (final code in k.codeUnits) {
    hash = (hash * 31 + code) & 0x7FFFFFFF;
  }
  return _pastelPalettes[hash % _pastelPalettes.length];
}

/// Baris label-nilai seragam untuk bottom sheet dan halaman detail.
Widget detailRow(BuildContext context, String label, String value, {double labelWidth = 108}) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: labelWidth,
          child: Text(label, style: Theme.of(context).textTheme.bodySmall),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value.isEmpty ? '-' : value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
          ),
        ),
      ],
    ),
  );
}
