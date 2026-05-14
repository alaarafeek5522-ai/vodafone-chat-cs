import 'dart:convert';
import 'package:http/http.dart' as http;

class VodafoneApi {
  static Future<String> login(String phone, String password) async {
    final url = Uri.parse('https://mobile.vodafone.com.eg/auth/realms/vf-realm/protocol/openid-connect/token');
    
    final response = await http.post(
      url,
      body: {
        'username': phone,
        'password': password,
        'grant_type': 'password',
        'client_secret': 'dca0pbLUWXVhXR266Gw1iT5rqwvvJQoN',
        'client_id': 'AnaVF',
      },
    );
    
    if (response.statusCode != 200) {
      throw Exception('فشل تسجيل الدخول');
    }
    
    final data = json.decode(response.body);
    return data['access_token'];
  }

  static Future<Map<String, String>> getUserProfile(String token, String phone) async {
    final url = Uri.parse('https://web.vodafone.com.eg/services/dxl/sam/serviceAccountManagement/v1/serviceAccount');
    
    final response = await http.get(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'msisdn': phone,
        'clientId': 'WebsiteConsumer',
      },
    );
    
    if (response.statusCode == 200) {
      // محاكاة البيانات
      return {
        'firstName': 'عميل',
        'lastName': 'فودافون',
      };
    }
    
    return {
      'firstName': 'عميل',
      'lastName': 'فودافون',
    };
  }

  static Future<String> getTariff(String token) async {
    // محاكاة نظام الشحن
    return 'فودافون ريد';
  }

  static Future<void> sendMessage(String chatId, String message) async {
    final url = Uri.parse('https://chat.vodafone.com.eg/genesys/1/service/$chatId/ixn/chat/send');
    
    await http.post(
      url,
      body: json.encode({'message': message}),
      headers: {'Content-Type': 'application/json'},
    );
  }
}
