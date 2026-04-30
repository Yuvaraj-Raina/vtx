import 'dart:convert';
import 'dart:io';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';
import 'package:vtx_new/ApiServices/ApiService.dart';
import 'package:vtx_new/AppData/Routes.dart';
import 'package:vtx_new/GlobalWidget/GlobalWidget.dart';

class SAPService extends GetxService {
  String? sessionId;
  String? cookie;
  late IOClient httpClient;

  @override
  void onInit() {
    super.onInit();
    final HttpClient client = HttpClient()
      ..badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
    httpClient = IOClient(client);
  }

  Future<void> processJob({
    required String baseUrl,
    required String username,
    required String password,
    required String companyDB,
    required String process,
    required String status,
    required int docEntry,
    required Map<String, dynamic> postData,
    required List<String> files, // local file paths
  }) async {
    try {
      GlobalWidget.showLoading(message: "Processing job...");

      // ✅ Login to SAP
      bool loginSuccess = await _login(baseUrl, username, password, companyDB);
      if (!loginSuccess) {
        GlobalWidget.hideLoading();
        GlobalWidget.showWarning(title: "Error", message: "SAP Login Failed");
        return;
      }

      print("Post Data : "+postData.toString());
      print("Post Data : ${ baseUrl}");
       await _patch(Uri.parse('$baseUrl/OJCS($docEntry)'), postData);

       if (files.isNotEmpty && status == 'I') {
        await _uploadImagesToServer(files);
      }

      await _logout(baseUrl);

      GlobalWidget.hideLoading();
      GlobalWidget.showSuccess(
        title: 'Success',
        message: 'JobCard $process Successfully \n DocEntry : $docEntry',
        onTap: () {
          Get.back();
          Get.offNamed(AppRoutes.dashboardSupervisor);
        },
      );
    } catch (e) {
      GlobalWidget.hideLoading();
      GlobalWidget.showWarning(title: "Error", message: "$e");
      print("Process Error: $e");
    }
  }

  Future<bool> _login(
      String baseUrl, String username, String password, String companyDB) async {
    final response = await httpClient.post(
      Uri.parse('$baseUrl/Login'),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "UserName": username,
        "Password": password,
        "CompanyDB": companyDB,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      sessionId = data["SessionId"];
      cookie = "B1SESSION=$sessionId; ROUTEID=.node1";
      return true;
    }
    return false;
  }

  Future<void> _patch(Uri url, Map<String, dynamic> body) async {
    final response = await httpClient.patch(
      url,
      headers: {"Content-Type": "application/json", "Cookie": cookie ?? ""},
      body: jsonEncode(body),
    );

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception("PATCH FAILED: ${response.body}");
    }
  }

  Future<List<String>> _uploadImagesToServer(List<String> filePaths) async {
    List<String> uploadedUrls = [];

    for (var path in filePaths) {
      if (path.isEmpty) continue;
      final file = File(path);
      if (!file.existsSync()) continue;

      final uri = Uri.parse('${ApiService.baseUrl}/uploadImage'); // server endpoint
      final request = http.MultipartRequest('POST', uri);
      request.files.add(await http.MultipartFile.fromPath('image', file.path));

      final response = await request.send();
      final resBody = await response.stream.bytesToString();

      if (response.statusCode == 200) {
        final json = jsonDecode(resBody);
        if (json['status'] == 1) {
          uploadedUrls.add(json['fileUrl']);
        } else {
          throw Exception('Upload failed: ${json['message']}');
        }
      } else {
        throw Exception('Upload failed with status ${response.statusCode}');
      }
    }

    return uploadedUrls;
  }

  Future<void> _logout(String baseUrl) async {
    await httpClient.post(
      Uri.parse('$baseUrl/Logout'),
      headers: {"Cookie": cookie ?? ""},
    );
  }
}