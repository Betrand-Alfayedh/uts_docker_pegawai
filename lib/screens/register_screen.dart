import 'package:flutter/material.dart';
import '../services/api_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _fullname = TextEditingController();
  final _username = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();

  bool _loading = false;
  String? _message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Register Akun Staf')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: _fullname,
              decoration: const InputDecoration(labelText: 'Nama Lengkap'),
            ),
            TextField(
              controller: _username,
              decoration: const InputDecoration(labelText: 'Username'),
            ),
            TextField(
              controller: _email,
              decoration: const InputDecoration(labelText: 'Email'),
              keyboardType: TextInputType.emailAddress,
            ),
            TextField(
              controller: _password,
              decoration: const InputDecoration(labelText: 'Password'),
              obscureText: true,
            ),
            TextField(
              controller: _confirmPassword,
              decoration: const InputDecoration(labelText: 'Konfirmasi Password'),
              obscureText: true,
            ),
            const SizedBox(height: 20),
            if (_message != null)
              Text(
                _message!,
                style: TextStyle(
                  color: _message!.contains('berhasil') ? Colors.green : Colors.red,
                ),
              ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _loading ? null : _doRegister,
              child: _loading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('Daftarkan Akun'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _doRegister() async {
    // 🧩 Validasi basic
    if (_fullname.text.isEmpty ||
        _username.text.isEmpty ||
        _email.text.isEmpty ||
        _password.text.isEmpty ||
        _confirmPassword.text.isEmpty) {
      setState(() => _message = 'Semua field wajib diisi');
      return;
    }

    if (!_email.text.contains('@')) {
      setState(() => _message = 'Format email tidak valid');
      return;
    }

    if (_password.text != _confirmPassword.text) {
      setState(() => _message = 'Password dan konfirmasi tidak sama');
      return;
    }

    setState(() {
      _loading = true;
      _message = null;
    });

    try {
      final res = await ApiService.register(
        fullname: _fullname.text.trim(),
        username: _username.text.trim(),
        email: _email.text.trim(),
        password: _password.text.trim(),
        confirmPassword: _confirmPassword.text.trim(),
      );

      if (res['isSuccess'] == true) {
        setState(() => _message = 'Registrasi berhasil!');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Registrasi berhasil! Silakan login.')),
        );
        await Future.delayed(const Duration(seconds: 1));
        if (mounted) Navigator.pushReplacementNamed(context, '/login');
      } else {
        setState(() => _message = res['message'] ?? 'Gagal register');
      }
    } catch (e) {
      setState(() => _message = 'Error: $e');
    } finally {
      setState(() => _loading = false);
    }
  }
}
