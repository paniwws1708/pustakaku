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

/// Parse 'YYYY-MM-DD' menjadi tanggal lokal tanpa komponen jam.
DateTime? parseTanggal(String? s) {
  if (s == null || s.length < 10) return null;
  final d = DateTime.tryParse(s.substring(0, 10));
  if (d == null) return null;
  return DateTime(d.year, d.month, d.day);
}

/// Selisih hari dari hari ini ke [tglJatuhTempo] (>0: sisa hari, 0: hari ini, <0: terlambat).
int? selisihHariJatuhTempo(String? tglJatuhTempo) {
  final tempo = parseTanggal(tglJatuhTempo);
  if (tempo == null) return null;
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  return tempo.difference(today).inDays;
}

/// Label keterlambatan atau sisa hari peminjaman aktif.
String labelSisaHari(String? tglJatuhTempo) {
  final diff = selisihHariJatuhTempo(tglJatuhTempo);
  if (diff == null) return '-';
  if (diff < 0) return 'Terlambat ${-diff} hari';
  if (diff == 0) return 'Jatuh tempo hari ini';
  return 'Sisa $diff hari';
}

/// Progres waktu pinjam (0.0 .. 1.0) berdasarkan tanggal pinjam dan jatuh tempo.
double progresPinjam(String? tglPinjam, String? tglJatuhTempo, {int defaultHari = 7}) {
  final mulai = parseTanggal(tglPinjam);
  final tempo = parseTanggal(tglJatuhTempo);
  if (mulai == null || tempo == null) return 0;
  final total = tempo.difference(mulai).inDays;
  final durasi = total > 0 ? total : defaultHari;
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final berjalan = today.difference(mulai).inDays;
  return (berjalan / durasi).clamp(0.0, 1.0);
}
