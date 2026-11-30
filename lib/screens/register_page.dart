import 'package:flutter/material.dart';
import '../services/api_service.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});
  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _form = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _nim = TextEditingController();
  final _prodi = TextEditingController();
  final _username = TextEditingController();
  final _password = TextEditingController();
  final _konfirmasi = TextEditingController();
  bool _hide = true;
  bool _loading = false;

  @override
  void dispose() {
    for (final c in [_nama, _nim, _prodi, _username, _password, _konfirmasi]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _register() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await ApiService.register(
        _nama.text.trim(), _username.text.trim(), _password.text, _nim.text.trim(), _prodi.text.trim(),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Registrasi berhasil. Silakan login.')),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _gap() => const SizedBox(height: 14);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Akun Anggota')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _form,
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              TextFormField(
                controller: _nama,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(labelText: 'Nama lengkap', prefixIcon: Icon(Icons.badge_outlined)),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Nama wajib diisi' : null,
              ),
              _gap(),
              TextFormField(
                controller: _nim,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(labelText: 'NIM', prefixIcon: Icon(Icons.numbers)),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'NIM wajib diisi' : null,
              ),
              _gap(),
              TextFormField(
                controller: _prodi,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(labelText: 'Program studi', prefixIcon: Icon(Icons.school_outlined)),
              ),
              _gap(),
              TextFormField(
                controller: _username,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(labelText: 'Username', prefixIcon: Icon(Icons.person_outline)),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Username wajib diisi';
                  if (v.contains(' ')) return 'Username tidak boleh mengandung spasi';
                  return null;
                },
              ),
              _gap(),
              TextFormField(
                controller: _password,
                obscureText: _hide,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: 'Password',
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    icon: Icon(_hide ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                    onPressed: () => setState(() => _hide = !_hide),
                  ),
                ),
                validator: (v) => (v == null || v.length < 6) ? 'Password minimal 6 karakter' : null,
              ),
              _gap(),
              TextFormField(
                controller: _konfirmasi,
                obscureText: _hide,
                onFieldSubmitted: (_) => _register(),
                decoration: const InputDecoration(labelText: 'Konfirmasi password', prefixIcon: Icon(Icons.lock_outline)),
                validator: (v) => v != _password.text ? 'Konfirmasi password tidak sama' : null,
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _loading ? null : _register,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: _loading
                      ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Text('Daftar'),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
