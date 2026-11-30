int _i(dynamic v) => int.tryParse('${v ?? ''}') ?? 0;
String _s(dynamic v) => (v ?? '').toString();

class User {
  final int id;
  final String nama, username, role, nim;
  final int? memberId;
  User({
    required this.id, required this.nama, required this.username,
    this.role = 'admin', this.memberId, this.nim = '',
  });
  bool get isAdmin => role == 'admin';
  factory User.fromJson(Map<String, dynamic> j) => User(
        id: _i(j['id']), nama: _s(j['nama']), username: _s(j['username']),
        role: _s(j['role']).isEmpty ? 'admin' : _s(j['role']),
        memberId: j['member_id'] == null ? null : _i(j['member_id']),
        nim: _s(j['nim']),
      );
  Map<String, dynamic> toJson() => {
        'id': id, 'nama': nama, 'username': username,
        'role': role, 'member_id': memberId, 'nim': nim,
      };
}

class Kategori {
  final int? id;
  final String nama;
  Kategori({this.id, required this.nama});
  factory Kategori.fromJson(Map<String, dynamic> j) =>
      Kategori(id: _i(j['id']), nama: _s(j['nama']));
  Map<String, dynamic> toJson() => {'id': id, 'nama': nama};
}

class Buku {
  final int? id;
  final String kode, judul, penulis, penerbit;
  final int tahun, stok;
  final int? categoryId;
  final String kategori;
  Buku({
    this.id, required this.kode, required this.judul, this.penulis = '',
    this.penerbit = '', this.tahun = 0, this.stok = 1, this.categoryId, this.kategori = '',
  });
  factory Buku.fromJson(Map<String, dynamic> j) => Buku(
        id: _i(j['id']), kode: _s(j['kode']), judul: _s(j['judul']),
        penulis: _s(j['penulis']), penerbit: _s(j['penerbit']),
        tahun: _i(j['tahun']), stok: _i(j['stok']),
        categoryId: j['category_id'] == null ? null : _i(j['category_id']),
        kategori: _s(j['kategori']),
      );
  Map<String, dynamic> toJson() => {
        'id': id, 'kode': kode, 'judul': judul, 'penulis': penulis,
        'penerbit': penerbit, 'tahun': tahun, 'stok': stok, 'category_id': categoryId,
      };
}

class Anggota {
  final int? id;
  final String nim, nama, prodi, noHp;
  Anggota({this.id, required this.nim, required this.nama, this.prodi = '', this.noHp = ''});
  factory Anggota.fromJson(Map<String, dynamic> j) => Anggota(
        id: _i(j['id']), nim: _s(j['nim']), nama: _s(j['nama']),
        prodi: _s(j['prodi']), noHp: _s(j['no_hp']),
      );
  Map<String, dynamic> toJson() =>
      {'id': id, 'nim': nim, 'nama': nama, 'prodi': prodi, 'no_hp': noHp};
}

class Pinjaman {
  final int id, bookId, memberId, denda;
  final String judul, namaAnggota, tglPinjam, tglJatuhTempo, status;
  final String? tglKembali;
  final bool terlambat;
  Pinjaman({
    required this.id, required this.bookId, required this.memberId, required this.denda,
    required this.judul, required this.namaAnggota, required this.tglPinjam,
    required this.tglJatuhTempo, required this.status, this.tglKembali, this.terlambat = false,
  });
  factory Pinjaman.fromJson(Map<String, dynamic> j) => Pinjaman(
        id: _i(j['id']), bookId: _i(j['book_id']), memberId: _i(j['member_id']),
        denda: _i(j['denda_hitung'] ?? j['denda']),
        judul: _s(j['judul']), namaAnggota: _s(j['nama_anggota']),
        tglPinjam: _s(j['tgl_pinjam']), tglJatuhTempo: _s(j['tgl_jatuh_tempo']),
        status: _s(j['status']),
        tglKembali: j['tgl_kembali'] == null ? null : _s(j['tgl_kembali']),
        terlambat: _i(j['terlambat']) == 1,
      );
}

class Stats {
  final int totalBuku, totalAnggota, dipinjam, terlambat;
  Stats({required this.totalBuku, required this.totalAnggota, required this.dipinjam, required this.terlambat});
  factory Stats.fromJson(Map<String, dynamic> j) => Stats(
        totalBuku: _i(j['total_buku']), totalAnggota: _i(j['total_anggota']),
        dipinjam: _i(j['dipinjam']), terlambat: _i(j['terlambat']),
      );
}
