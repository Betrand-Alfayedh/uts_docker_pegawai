import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/employee.dart';
import 'employee_add_screen.dart';
import 'employee_edit_screen.dart';

class EmployeeListScreen extends StatefulWidget {
  const EmployeeListScreen({super.key});

  @override
  State<EmployeeListScreen> createState() => _EmployeeListScreenState();
}

class _EmployeeListScreenState extends State<EmployeeListScreen> {
  bool _loading = false;
  String? _message;
  List<Employee> employees = [];

  @override
  void initState() {
    super.initState();
    _fetchEmployees();
  }

  // 🔹 Ambil data pegawai dari API
  Future<void> _fetchEmployees() async {
    setState(() {
      _loading = true;
      _message = null;
    });

    try {
      final data = await ApiService.fetchEmployees();
      setState(() => employees = data);
    } catch (e) {
      setState(() => _message = 'Gagal memuat data: $e');
    } finally {
      setState(() => _loading = false);
    }
  }

  // 🔹 Hapus data pegawai
  Future<void> _deleteEmployee(Employee e) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus Pegawai'),
        content: Text('Yakin ingin menghapus ${e.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    final res = await ApiService.deleteEmployee(e.id!);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(res['message'] ?? 'Proses selesai')),
    );
    if (res['isSuccess'] == true) _fetchEmployees();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Pegawai')),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final added = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const EmployeeAddScreen()),
          );
          if (added == true) _fetchEmployees();
        },
        child: const Icon(Icons.add),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _message != null
          ? Center(child: Text(_message!))
          : employees.isEmpty
          ? const Center(child: Text('Belum ada data pegawai'))
          : RefreshIndicator(
        onRefresh: _fetchEmployees,
        child: ListView.builder(
          itemCount: employees.length,
          itemBuilder: (context, index) {
            final e = employees[index];
            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: ListTile(
                title: Text(e.name),
                subtitle: Text('${e.role} • ${e.department}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blue),
                      onPressed: () async {
                        final updated = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => EmployeeEditScreen(employee: e.toJson()),
                          ),
                        );
                        if (updated == true) _fetchEmployees();
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _deleteEmployee(e),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
