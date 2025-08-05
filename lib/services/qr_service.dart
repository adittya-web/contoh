import 'dart:convert';
import 'package:http/http.dart' as http;

class QrService {
  static Future<String> sendQrData(String qrData) async {
    final response = await http.post(
      Uri.parse('http://192.168.1.36:8000/api/scan'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'qr_data': qrData}),
    );

    if (response.statusCode == 200) {
      return 'success';
    } else if (response.statusCode == 409) {
      return 'duplicate';
    } else {
      return 'error';
    }
  }
}
