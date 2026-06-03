import 'dart:convert';
import 'package:http/http.dart' as http;

class MidtransService {
  static const String _baseUrl =
      'https://racik-backend-production.up.railway.app';

  static Future<Map<String, dynamic>> buatTransaksi({
    required String orderId,
    required int amount,
    required String name,
    required String email,
    List<String>? enabledPayments,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/create-transaction'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'orderId': orderId,
          'amount': amount,
          'name': name,
          'email': email,
          if (enabledPayments != null) 'enabledPayments': enabledPayments,
        }),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {'sukses': true, 'token': data['token']};
      }
      return {'sukses': false, 'error': 'Status: ${response.statusCode}'};
    } catch (e) {
      return {'sukses': false, 'error': e.toString()};
    }
  }

  static Future<Map<String, dynamic>> buatVA({
    required String orderId,
    required int amount,
    required String bank,
    required String name,
    required String email,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/create-va'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'orderId': orderId,
          'amount': amount,
          'bank': bank,
          'name': name,
          'email': email,
        }),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'sukses': true,
          'vaNumber': data['vaNumber'],
          'bank': data['bank'],
          'orderId': data['orderId'],
          'grossAmount': data['grossAmount'],
        };
      }
      return {
        'sukses': false,
        'error': 'Status: ${response.statusCode}, Body: ${response.body}'
      };
    } catch (e) {
      return {'sukses': false, 'error': e.toString()};
    }
  }

  static Future<Map<String, dynamic>> buatGoPay({
    required String orderId,
    required int amount,
    required String name,
    required String email,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/create-gopay'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'orderId': orderId,
          'amount': amount,
          'name': name,
          'email': email,
        }),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'sukses': true,
          'qrUrl': data['qrUrl'],
          'deeplink': data['deeplink'],
          'orderId': data['orderId'],
          'grossAmount': data['grossAmount'],
        };
      }
      return {
        'sukses': false,
        'error': 'Status: ${response.statusCode}, Body: ${response.body}'
      };
    } catch (e) {
      return {'sukses': false, 'error': e.toString()};
    }
  }

  static Future<Map<String, dynamic>> buatShopeePay({
    required String orderId,
    required int amount,
    required String name,
    required String email,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/create-shopeepay'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'orderId': orderId,
          'amount': amount,
          'name': name,
          'email': email,
        }),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'sukses': true,
          'deeplink': data['deeplink'],
          'orderId': data['orderId'],
          'grossAmount': data['grossAmount'],
        };
      }
      return {
        'sukses': false,
        'error': 'Status: ${response.statusCode}, Body: ${response.body}'
      };
    } catch (e) {
      return {'sukses': false, 'error': e.toString()};
    }
  }
}
