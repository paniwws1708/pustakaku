/// 15000 -> Rp15.000
String rupiah(int n) {
  final s = n.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => '.');
  return 'Rp$s';
}

/// 2026-12-07 -> 07/12/2026
String tgl(String? s) {
  if (s == null || s.length < 10) return s ?? '-';
  final p = s.substring(0, 10).split('-');
  if (p.length != 3) return s;
  return '${p[2]}/${p[1]}/${p[0]}';
}
