import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/employee.dart';

class EmployeeAddScreen extends StatefulWidget {
  const EmployeeAddScreen({super.key});

  @override
  State<EmployeeAddScreen> createState() => _EmployeeAddScreenState();
}

class _EmployeeAddScreenState extends State<EmployeeAddScreen> {
  final _name = TextEditingController();
  final _role = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _department = TextEditingController();

  bool _loading = false;
  String? _message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tambah Pegawai')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Nama Pegawai'),
            ),
            TextField(
              controller: _role,
              decoration: const InputDecoration(labelText: 'Jabatan / Role'),
            ),
            TextField(
              controller: _phone,
              decoration: const InputDecoration(labelText: 'Nomor HP'),
              keyboardType: TextInputType.phone,
            ),
            TextField(
              controller: _email,
              decoration: const InputDecoration(labelText: 'Email'),
              keyboardType: TextInputType.emailAddress,
            ),
            TextField(
              controller: _department,
              decoration: const InputDecoration(labelText: 'Bagian / Departemen'),
            ),
            const SizedBox(height: 24),
            if (_message != null)
              Text(
                _message!,
                style: TextStyle(
                  color: _message!.contains('berhasil') ? Colors.green : Colors.red,
                  fontWeight: FontWeight.w600,
                ),
              ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _loading ? null : _doAddEmployee,
              child: _loading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('Simpan Pegawai'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _doAddEmployee() async {
    final name = _name.text.trim();
    final role = _role.text.trim();
    final phone = _phone.text.trim();
    final email = _email.text.trim();
    final department = _department.text.trim();

    // 🔹 Validasi sederhana
    if ([name, role, phone, email, department].any((e) => e.isEmpty)) {
      setState(() => _message = 'Semua field wajib diisi');
      return;
    }

    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(email)) {
      setState(() => _message = 'Format email tidak valid');
      return;
    }

    if (!RegExp(r'^[0-9]+$').hasMatch(phone)) {
      setState(() => _message = 'Nomor HP hanya boleh angka');
      return;
    }

    setState(() {
      _loading = true;
      _message = null;
    });

    try {
      final newEmployee = Employee(
        name: name,
        role: role,
        phone: phone,
        email: email,
        department: department,
      );

      final res = await ApiService.addEmployee(newEmployee);

      if (res['isSuccess'] == true) {
        setState(() => _message = res['message'] ?? 'Pegawai berhasil ditambahkan');

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_message!),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
          ),
        );

        // Kembali ke list pegawai setelah sukses
        Future.delayed(const Duration(seconds: 1), () {
          Navigator.pop(context, true);
        });
      } else {
        setState(() => _message = res['message'] ?? 'Gagal menambah pegawai');
      }
    } catch (e) {
      setState(() => _message = 'Error: $e');
    } finally {
      setState(() => _loading = false);
    }
  }
}
