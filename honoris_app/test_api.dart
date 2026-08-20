import 'dart:convert';
import 'package:http/http.dart' as http;

void main() async {
  const baseUrl = "http://10.1.55.175:8000/api";
  
  try {
    print('🌐 Testing endpoint: $baseUrl/dashboard/home');
    
    final response = await http.get(
      Uri.parse("$baseUrl/dashboard/home"),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    );
    
    print('📊 Status Code: ${response.statusCode}');
    print('📋 Headers: ${response.headers}');
    print('📄 Body: ${response.body}');
    
    if (response.statusCode == 200) {
      final jsonData = json.decode(response.body);
      print('✅ JSON Decoded: $jsonData');
    } else {
      print('❌ Error response');
    }
    
  } catch (e) {
    print('❌ Exception: $e');
  }
}
