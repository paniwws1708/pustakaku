import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';

/// Menyimpan data user yang sedang login di perangkat (agar tidak login ulang).
class SessionService {
  static const _key = 'user';

  static Future<void> save(User u) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_key, jsonEncode(u.toJson()));
  }

  static Future<User?> get() async {
    final p = await SharedPreferences.getInstance();
    final s = p.getString(_key);
    if (s == null) return null;
    try {
      return User.fromJson(jsonDecode(s));
    } catch (_) {
      return null;
    }
  }

  static Future<void> clear() async {
    final p = await SharedPreferences.getInstance();
    await p.remove(_key);
  }
}
