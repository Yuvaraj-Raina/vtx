import 'dart:convert';
import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import 'package:http/io_client.dart';
import 'package:vtx_new/ApiServices/ApiService.dart';
import 'package:vtx_new/AppData/Routes.dart';
import 'package:vtx_new/GlobalWidget/GlobalWidget.dart';

import '../AppData/SessionManager.dart';

class SAPService extends GetxService {
  String? sessionId;
  String? cookie;

  final session = SessionManager.instance;
  late http.Client httpClient;
  var dept = ''.obs;

  @override
  void onInit() {
    super.onInit();
    httpClient = getUnsafeClient();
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
    required List<String> files,
  }) async {
    try {
      GlobalWidget.showLoading(message: "Processing job...");

      int finalDocEntry = docEntry;
      int? finalDocNum;
      int? deliveryDocEntry;
      int? deliveryDocNum;
      dept.value = session.getDepartmentName();

      bool loginSuccess = await _login(baseUrl, username, password, companyDB);

      if (!loginSuccess) {
        GlobalWidget.hideLoading();
        GlobalWidget.showWarning(title: "Error", message: "SAP Login Failed");
        return;
      }

      debugPrint("Department Data : ${dept.value}");
      debugPrint("Post Data : $postData");
      debugPrint("Base URL : $baseUrl");
      debugPrint("Process : $process");
      debugPrint("Status : $status");

      if (status == 'N') {
        final responseData = await _post(Uri.parse('$baseUrl/OJCS'), postData);

        if (responseData != null) {
          finalDocEntry = responseData['DocEntry'] as int? ?? docEntry;
          finalDocNum = responseData['DocNum'] as int?;

          debugPrint(
            "Successfully Created in SAP! DocEntry: $finalDocEntry, DocNum: $finalDocNum",
          );
        }
      } else if ((dept.value == 'Leather') ||
          (dept.value == 'Painting') ||
          (dept.value == 'Quality') ||
          (dept.value == 'HydroDipping')) {
        Map<String, dynamic>? deliveryData;
        if (postData.containsKey('DeliveryData')) {
          deliveryData = postData['DeliveryData'] as Map<String, dynamic>;
          postData.remove('DeliveryData');
        }

        if (status == 'I' && deliveryData != null) {
          try {
            debugPrint("Creating Delivery Document with data: $deliveryData");

            final deliveryResponse = await _post(
              Uri.parse('$baseUrl/DeliveryNotes'),
              deliveryData,
            );

            if (deliveryResponse != null) {
              deliveryDocEntry = deliveryResponse['DocEntry'] as int?;
              deliveryDocNum = deliveryResponse['DocNum'] as int?;

              debugPrint(
                "Delivery Document Created! DocEntry: $deliveryDocEntry, DocNum: $deliveryDocNum",
              );

              if (deliveryDocNum != null) {
                postData.addAll(
                  _mapDeliveryFieldsToOJCS(
                    depart: dept.value,
                    deliveryDocNum: deliveryDocNum.toString(),
                    deliveryDocEntry: deliveryDocEntry ?? 0,
                  ),
                );
              }
            } else {
              throw Exception(
                "Delivery document creation returned null response",
              );
            }
          } catch (e) {
            debugPrint("Error creating delivery document: $e");
            GlobalWidget.hideLoading();
            GlobalWidget.showWarning(
              title: "Error",
              message: "Failed to create delivery document: $e",
            );
            await _logout(baseUrl);
            return;
          }
        }

        try {
          debugPrint("Patching OJCS with data: $postData");
          await _patch(Uri.parse('$baseUrl/OJCS($docEntry)'), postData);
          debugPrint("OJCS Patch successful");
        } catch (e) {
          debugPrint("Error patching OJCS: $e");
          GlobalWidget.hideLoading();
          GlobalWidget.showWarning(
            title: "Error",
            message: "Failed to update job card: $e",
          );
          await _logout(baseUrl);
          return;
        }

        if (files.isNotEmpty && status == 'I') {
          await _uploadImagesToServer(files);
        }
      } else {
        await _patch(Uri.parse('$baseUrl/OJCS($docEntry)'), postData);
        if (files.isNotEmpty && status == 'I') {
          await _uploadImagesToServer(files);
        }
      }

      await _logout(baseUrl);

      GlobalWidget.hideLoading();

      String successMessage =
          'JobCard $process Successfully \nDocEntry : $finalDocEntry';
      if (deliveryDocEntry != null) {
        successMessage += '\nDelivery DocEntry : $deliveryDocEntry';
      }
      if (deliveryDocNum != null) {
        successMessage += '\nDelivery DocNum : $deliveryDocNum';
      }

      GlobalWidget.showSuccess(
        title: 'Success',
        message: successMessage,
        onTap: () {
          Get.back();
          if (session.getUDsg() == 'FM') {
            Get.offNamed(AppRoutes.dashboardFactory);
          } else if (session.getUDsg() == 'A') {
            Get.offNamed(AppRoutes.dashboardAdmin);
          } else {
            Get.offNamed(AppRoutes.dashboardSupervisor);
          }
        },
      );
    } catch (e) {
      GlobalWidget.hideLoading();
      GlobalWidget.showWarning(title: "Error", message: "$e");
      debugPrint("Process Error: $e");
    }
  }

  Map<String, dynamic> _mapDeliveryFieldsToOJCS({
    required String depart,
    required String deliveryDocNum,
    required int deliveryDocEntry,
  }) {
    final now = DateTime.now();
    final currentDate =
        "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";

    debugPrint("Department : $depart");
    debugPrint("Delivery DocNum : $deliveryDocNum");
    debugPrint("Delivery DocEntry : $deliveryDocEntry");
    Map<String, dynamic> deliveryFields = {};

    switch (depart.toUpperCase()) {
      case 'PAINTING':
        deliveryFields = {"U_PNumber": deliveryDocNum, "U_DCDate": currentDate};
        break;
      case 'HYDRODIPPING':
        deliveryFields = {"U_HNumber": deliveryDocNum, "U_HDate": currentDate};
        break;
      case 'LEATHER':
        deliveryFields = {"U_LNumber": deliveryDocNum, "U_LDate": currentDate};
        break;
      case 'QUALITY':
        deliveryFields = {"U_QNumber": deliveryDocNum, "U_QDate": currentDate};
        break;
      default:
        debugPrint("Unknown process: $depart. Delivery fields not mapped.");
        break;
    }
    return deliveryFields;
  }

  Future<bool> _login(
    String baseUrl,
    String username,
    String password,
    String companyDB,
  ) async {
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

  Future<Map<String, dynamic>?> _post(
    Uri url,
    Map<String, dynamic> body,
  ) async {
    final response = await httpClient.post(
      url,
      headers: {"Content-Type": "application/json", "Cookie": cookie ?? ""},
      body: jsonEncode(body),
    );

    if (response.statusCode != 200 &&
        response.statusCode != 201 &&
        response.statusCode != 204) {
      throw Exception("POST FAILED: ${response.body}");
    }

    if (response.body.isNotEmpty) {
      try {
        return jsonDecode(response.body) as Map<String, dynamic>;
      } catch (e) {
        debugPrint("Error parsing POST response body: $e");
      }
    }
    return null;
  }

  Future<Map<String, dynamic>?> postDeliveryDocument(
    String baseUrl,
    Map<String, dynamic> deliveryData,
  ) async {
    try {
      final responseData = await _post(
        Uri.parse('$baseUrl/DeliveryNotes'),
        deliveryData,
      );
      return responseData;
    } catch (e) {
      debugPrint("Error posting delivery document: $e");
      rethrow;
    }
  }

  Future<void> _patch(Uri url, Map<String, dynamic> body) async {
    final response = await httpClient.patch(
      url,
      headers: {"Content-Type": "application/json", "Cookie": cookie ?? ""},
      body: jsonEncode(body),
    );

    // 🔹 FIX: Added 201 here as well to safeguard patch variations
    if (response.statusCode != 200 &&
        response.statusCode != 201 &&
        response.statusCode != 204) {
      throw Exception("PATCH FAILED: ${response.body}");
    }
  }

  Future<List<String>> _uploadImagesToServer(List<String> filePaths) async {
    List<String> uploadedUrls = [];

    for (var path in filePaths) {
      if (path.isEmpty) continue;

      final uri = Uri.parse('${ApiService.baseUrl}/uploadImage');
      final request = http.MultipartRequest('POST', uri);

      if (kIsWeb) {
        throw Exception("Web upload requires bytes, not file path");
      } else {
        request.files.add(await http.MultipartFile.fromPath('image', path));
      }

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

  http.Client getUnsafeClient() {
    final HttpClient httpClient = HttpClient()
      ..badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;

    return IOClient(httpClient);
  }
}
