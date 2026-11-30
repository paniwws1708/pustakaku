import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/models.dart';
import '../utils/constants.dart';

class ApiService {
  static Future<dynamic> _req(
    String file, {
    Map<String, String>? query,
    Map<String, dynamic>? body,
  }) async {
    final uri = Uri.parse('${Const.baseUrl}/$file').replace(queryParameters: query);
    final http.Response res;
    try {
      res = body == null
          ? await http.get(uri).timeout(const Duration(seconds: 10))
          : await http
              .post(uri, headers: {'Content-Type': 'application/json'}, body: jsonEncode(body))
              .timeout(const Duration(seconds: 10));
    } catch (_) {
      throw Exception('Tidak bisa terhubung ke server. Pastikan Laragon menyala.');
    }
    final json = jsonDecode(res.body);
    if (json['success'] != true) throw Exception(json['message'] ?? 'Terjadi kesalahan');
    return json;
  }

  // ---------- Auth ----------
  static Future<void> register(String nama, String username, String password, String nim, String prodi) =>
      _req('auth.php', body: {
        'action': 'register', 'nama': nama, 'username': username,
        'password': password, 'nim': nim, 'prodi': prodi,
      });

  static Future<User> login(String username, String password) async {
    final r = await _req('auth.php', body: {'action': 'login', 'username': username, 'password': password});
    return User.fromJson(r['data']);
  }

  // ---------- Kategori ----------
  static Future<List<Kategori>> getKategori() async {
    final r = await _req('kategori.php');
    return (r['data'] as List).map((e) => Kategori.fromJson(e)).toList();
  }

  static Future<void> simpanKategori(Kategori k) => _req('kategori.php',
      body: {'action': k.id == null ? 'create' : 'update', ...k.toJson()});

  static Future<void> hapusKategori(int id) =>
      _req('kategori.php', body: {'action': 'delete', 'id': id});

  // ---------- Buku ----------
  static Future<List<Buku>> getBuku({String? q, int? categoryId, String? status}) async {
    final query = <String, String>{
      if (q != null && q.isNotEmpty) 'q': q,
      if (categoryId != null) 'category_id': '$categoryId',
      if (status != null && status.isNotEmpty) 'status': status, // tersedia | habis
    };
    final r = await _req('buku.php', query: query.isEmpty ? null : query);
    return (r['data'] as List).map((e) => Buku.fromJson(e)).toList();
  }

  static Future<void> simpanBuku(Buku b) => _req('buku.php',
      body: {'action': b.id == null ? 'create' : 'update', ...b.toJson()});

  static Future<void> hapusBuku(int id) => _req('buku.php', body: {'action': 'delete', 'id': id});

  // ---------- Anggota ----------
  static Future<List<Anggota>> getAnggota({String? q}) async {
    final r = await _req('anggota.php', query: (q != null && q.isNotEmpty) ? {'q': q} : null);
    return (r['data'] as List).map((e) => Anggota.fromJson(e)).toList();
  }

  static Future<void> simpanAnggota(Anggota a) => _req('anggota.php',
      body: {'action': a.id == null ? 'create' : 'update', ...a.toJson()});

  static Future<void> hapusAnggota(int id) =>
      _req('anggota.php', body: {'action': 'delete', 'id': id});

  // ---------- Peminjaman ----------
  static Future<List<Pinjaman>> getPinjaman({String? status, int? memberId}) async {
    final query = <String, String>{
      if (status != null) 'status': status,
      if (memberId != null) 'member_id': '$memberId',
    };
    final r = await _req('pinjam.php', query: query.isEmpty ? null : query);
    return (r['data'] as List).map((e) => Pinjaman.fromJson(e)).toList();
  }

  static Future<String> pinjam(int bookId, int memberId) async {
    final r = await _req('pinjam.php', body: {'action': 'pinjam', 'book_id': bookId, 'member_id': memberId});
    return r['message'];
  }

  /// Mengembalikan map: {hari_terlambat, denda}
  static Future<Map<String, dynamic>> kembalikan(int loanId) async {
    final r = await _req('pinjam.php', body: {'action': 'kembali', 'id': loanId});
    return Map<String, dynamic>.from(r['data']);
  }

  // ---------- Statistik ----------
  static Future<Stats> getStats() async {
    final r = await _req('stats.php');
    return Stats.fromJson(r['data']);
  }
}
