import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:vtx_new/AppData/SessionManager.dart';

class ApiService {
  ApiService._();
  static final ApiService instance = ApiService._();

  static String baseUrl = '';
  static String dbname = '';
  static String versionUrl = 'http://amgsap-crm.dyndns.org:2326';


  Future<double> checkVersion({
    required int formId,
    required String code,

  }) async {

    debugPrint("VERSION CHECK : ${baseUrl}");
    debugPrint("VERSION CHECK : ${dbname}");
    debugPrint("VERSION CHECK : ${baseUrl}/executeSP");
    final uri = Uri.parse('${baseUrl}/executeSP');

    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        "SPName": "IN_MOB_VERSION",
        "DBName": dbname,
        "PostData": {
          "FormID": formId,
          "Code": code
        }
      }),
    );

    debugPrint("Version Response: ${response.body}");

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      final list = data['result'];
      if (list != null && list.isNotEmpty) {
        return double.tryParse(
          list[0]['U_Version'].toString(),
        ) ??
            0.0;
      }
    }

    throw Exception('Version check failed');
  }


  Future<Map<String, dynamic>?> login({
    required String userId,
    required String password,
  }) async {
    final uri = Uri.parse('${baseUrl}/executeSP');

    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        "SPName": "IN_MOB_LOGIN",
        "DBName": dbname,
        "PostData": {
          "UserID": userId,
          "UserPassword": password,
          "IMEI": "1234567890",
          "Version": "1.0"
        }
      }),

    );

    debugPrint("Response : ${response.body}");

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      final list = data['result']; // ✅ always lowercase now
      if (list != null && list.isNotEmpty) {
        return list[0];
      }
      return null;
    }

    throw Exception('Login failed: ${response.statusCode}');
  }


  Future<List<dynamic>> getData({
    required String spName,
    Map<String, dynamic>? parameter,
  }) async {
    try {
      final db = SessionManager.instance.getDataBase();

      final encodedParam = Uri.encodeComponent(
        jsonEncode(parameter ?? {}),
      );

      final url =
          '${versionUrl}/main/Get'
          '?SPName=$spName'
          '&Parameter=$encodedParam'
          '&DBName=${dbname}';

      debugPrint("GET API URL: $url");

      final response = await http.get(Uri.parse(url));

      debugPrint("GET Response: ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['status'] == 1) {
          return data['result'] ?? [];
        } else {
          throw Exception(data['message'] ?? 'API Error');
        }
      } else {
        throw Exception('HTTP Error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('GET API Failed: $e');
    }
  }


  /// Send FCM token
  Future<void> sendFcmToken(String userId, String token) async {
    final uri = Uri.parse('${versionUrl}/fcm');
    await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'FormID': '1',
        'UserID': userId,
        'UserPassword': '',
        'FCM': token,
      }),
    );
  }


  Future<void> logout() async {
    // Clear minimal session
    await SessionManager.instance.logout();

  }

}