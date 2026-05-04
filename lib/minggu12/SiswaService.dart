import 'dart:convert';
import 'package:http/http.dart' as http;
import 'SiswaModel.dart';

class SiswaService {
  // Ganti dengan IP WiFi kamu saat menjalankan: php artisan serve --host 192.168.x.x --port 8080
  static const String baseUrl = 'http://192.168.1.5:8080';
  static const String endpoint = '$baseUrl/api/api_pendidikan';

  static Future<List<Siswa>> getAll() async {
    final response = await http.get(Uri.parse(endpoint));
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((e) => Siswa.fromJson(e)).toList();
    }
    throw Exception('Gagal memuat data siswa');
  }

  static Future<void> create(Siswa siswa) async {
    final response = await http.post(
      Uri.parse(endpoint),
      headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
      body: json.encode(siswa.toJson()),
    );
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Gagal menambahkan data');
    }
  }

  static Future<void> update(int id, Siswa siswa) async {
    final response = await http.put(
      Uri.parse('$endpoint/$id'),
      headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
      body: json.encode(siswa.toJson()),
    );
    if (response.statusCode != 200) {
      throw Exception('Gagal mengupdate data');
    }
  }

  static Future<void> delete(int id) async {
    final response = await http.delete(
      Uri.parse('$endpoint/$id'),
      headers: {'Accept': 'application/json'},
    );
    if (response.statusCode != 200) {
      throw Exception('Gagal menghapus data');
    }
  }
}