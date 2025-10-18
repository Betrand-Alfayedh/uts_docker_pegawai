import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/employee.dart';

class EmployeeEditScreen extends StatefulWidget {
  final Map<String, dynamic> employee;

  const EmployeeEditScreen({super.key, required this.employee});

  @override
  State<EmployeeEditScreen> createState() => _EmployeeEditScreenState();
}

class _EmployeeEditScreenState extends State<EmployeeEditScreen> {
  late TextEditingController _name;
  late TextEditingController _role;
  late TextEditingController _phone;
  late TextEditingController _email;
  late TextEditingController _department;

  bool _loading = false;
  String? _message;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.employee['name']);
    _role = TextEditingController(text: widget.employee['role']);
    _phone = TextEditingController(text: widget.employee['phone']);
    _email = TextEditingController(text: widget.employee['email']);
    _department = TextEditingController(text: widget.employee['department']);
  }

  @override
  void dispose() {
    _name.dispose();
    _role.dispose();
    _phone.dispose();
    _email.dispose();
    _department.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Data Pegawai')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(controller: _name, decoration: const InputDecoration(labelText: 'Nama Pegawai')),
            TextField(controller: _role, decoration: const InputDecoration(labelText: 'Jabatan / Role')),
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
            TextField(controller: _department, decoration: const InputDecoration(labelText: 'Departemen')),
            const SizedBox(height: 20),
            if (_message != null)
              Text(
                _message!,
                style: TextStyle(color: _message!.contains('berhasil') ? Colors.green : Colors.red),
              ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _loading ? null : _doUpdateEmployee,
              child: _loading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('Simpan Perubahan'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _doUpdateEmployee() async {
    final id = int.tryParse(widget.employee['id'].toString());
    final name = _name.text.trim();
    final role = _role.text.trim();
    final phone = _phone.text.trim();
    final email = _email.text.trim();
    final department = _department.text.trim();

    if (id == null ||
        name.isEmpty ||
        role.isEmpty ||
        phone.isEmpty ||
        email.isEmpty ||
        department.isEmpty) {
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
      final updatedEmployee = Employee(
        id: id,
        name: name,
        role: role,
        phone: phone,
        email: email,
        department: department,
      );

      final res = await ApiService.editEmployee(updatedEmployee);

      if (res['isSuccess'] == true) {
        setState(() => _message = res['message'] ?? 'Data pegawai berhasil diperbarui');

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_message!),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
          ),
        );

        Future.delayed(const Duration(seconds: 1), () {
          Navigator.pop(context, true);
        });
      } else {
        setState(() => _message = res['message'] ?? 'Gagal memperbarui data pegawai');
      }
    } catch (e) {
      setState(() => _message = 'Error: $e');
    } finally {
      setState(() => _loading = false);
    }
  }
}
