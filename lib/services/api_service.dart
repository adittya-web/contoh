import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/qrcode_model.dart';

class ApiService {
  static const String baseUrl = 'http://192.168.1.36:8000/api';

  static Future<List<QrCode>> fetchQrcodes() async {
    final response = await http.get(Uri.parse('$baseUrl/scan'));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body)['data'] as List;
      return data.map((json) => QrCode.fromJson(json)).toList();
    } else {
      throw Exception('Gagal memuat data');
    }
  }

  static Future<void> addQrcode(String nama, String nim) async {
    final response = await http.post(
      Uri.parse('$baseUrl/scan'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'nama': nama, 'nim': nim}),
    );

    if (response.statusCode != 200) {
      throw Exception('Gagal menambah data');
    }
  }

  static Future<void> deleteQrcode(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl/scan/$id'));
    if (response.statusCode != 200) {
      throw Exception('Gagal menghapus data');
    }
  }
}
