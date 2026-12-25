import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

class ApiService {
  // Gunakan localhost untuk Chrome / Windows, atau 10.0.2.2 untuk Emulator Android
  static const String baseUrl = 'http://localhost/toko-firnama/api.php';

  static String formatRupiah(dynamic angka) {
    final num val = (angka is num) ? angka : (double.tryParse('$angka') ?? 0);
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(val);
  }

  static Future<Map<String, dynamic>> getRequest(String action) async {
    try {
      final uri = Uri.parse('$baseUrl?action=$action');
      final res = await http.get(uri).timeout(const Duration(seconds: 5));
      if (res.statusCode == 200) {
        return jsonDecode(res.body);
      }
    } catch (_) {}
    return {'status': false, 'offline': true};
  }

  static Future<Map<String, dynamic>> postRequest(
    String action,
    Map<String, dynamic> body,
  ) async {
    try {
      final uri = Uri.parse('$baseUrl?action=$action');
      final res = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 5));
      if (res.statusCode == 200) {
        return jsonDecode(res.body);
      }
    } catch (_) {}
    return {'status': false, 'message': 'Server lokal tidak terhubung (Mode Offline)'};
  }
}
