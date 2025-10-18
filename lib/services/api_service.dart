import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/employee.dart';

class ApiService {
  // ⚙️ Ganti sesuai IP lokal Docker / Emulator
  // Gunakan 10.0.2.2 kalau kamu jalankan dari emulator Android
  static const String API_BASE_URL = 'http://10.126.17.172:8085/';

  // ✅ Helper untuk parsing respons JSON
  static dynamic _handleResponse(http.Response res) {
    try {
      final data = jsonDecode(res.body);
      return data;
    } catch (_) {
      return {'isSuccess': false, 'message': 'Gagal memproses respons dari server'};
    }
  }

  // 🟩 LOGIN
  static Future<Map<String, dynamic>> login(String username, String password) async {
    final uri = Uri.parse('${API_BASE_URL}login.php');
    try {
      final res = await http.post(
        uri,
        headers: {'Accept': 'application/json'},
        body: {
          'username': username,
          'password': password,
        },
      );
      return _handleResponse(res);
    } catch (e) {
      return {'isSuccess': false, 'message': 'Koneksi gagal: $e'};
    }
  }

  // 🟦 REGISTER
  static Future<Map<String, dynamic>> register({
    required String fullname,
    required String username,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    final uri = Uri.parse('${API_BASE_URL}register.php');
    try {
      final res = await http.post(
        uri,
        headers: {'Accept': 'application/json'},
        body: {
          'fullname': fullname,
          'username': username,
          'email': email,
          'password': password,
          'confirm_password': confirmPassword,
        },
      );
      return _handleResponse(res);
    } catch (e) {
      return {'isSuccess': false, 'message': 'Koneksi gagal: $e'};
    }
  }

  // 🟨 LIST PEGAWAI
  static Future<List<Employee>> fetchEmployees() async {
    final uri = Uri.parse('${API_BASE_URL}pegawai-list.php');
    try {
      final res = await http.get(uri);
      final data = jsonDecode(res.body);
      if (data['isSuccess'] == true && data['data'] is List) {
        return (data['data'] as List).map((e) => Employee.fromJson(e)).toList();
      }
    } catch (e) {
      print('❌ Error fetchEmployees: $e');
    }
    return [];
  }

  // 🟩 TAMBAH PEGAWAI
  static Future<Map<String, dynamic>> addEmployee(Employee e) async {
    final uri = Uri.parse('${API_BASE_URL}pegawai-add.php');
    try {
      final res = await http.post(uri, body: e.toJson());
      return _handleResponse(res);
    } catch (e) {
      return {'isSuccess': false, 'message': 'Gagal menambah pegawai: $e'};
    }
  }

  // 🟦 EDIT PEGAWAI
  static Future<Map<String, dynamic>> editEmployee(Employee e) async {
    final uri = Uri.parse('${API_BASE_URL}pegawai-edit.php');
    final body = e.toJson();
    if (e.id != null) body['id'] = e.id.toString();

    try {
      final res = await http.post(uri, body: body);
      return _handleResponse(res);
    } catch (e) {
      return {'isSuccess': false, 'message': 'Gagal edit pegawai: $e'};
    }
  }

  // 🟥 HAPUS PEGAWAI
  static Future<Map<String, dynamic>> deleteEmployee(int id) async {
    final uri = Uri.parse('${API_BASE_URL}pegawai-delete.php');
    try {
      final res = await http.post(uri, body: {'id': id.toString()});
      return _handleResponse(res);
    } catch (e) {
      return {'isSuccess': false, 'message': 'Gagal menghapus pegawai: $e'};
    }
  }

  // (Opsional) 🧾 LIST USERS
  static Future<List<Map<String, dynamic>>> fetchUsers() async {
    final uri = Uri.parse('${API_BASE_URL}user-list.php');
    try {
      final res = await http.get(uri);
      final data = jsonDecode(res.body);
      if (data['isSuccess'] == true && data['data'] is List) {
        return List<Map<String, dynamic>>.from(data['data']);
      }
    } catch (e) {
      print('❌ Error fetchUsers: $e');
    }
    return [];
  }
}
