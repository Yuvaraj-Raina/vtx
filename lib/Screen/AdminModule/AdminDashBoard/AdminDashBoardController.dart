import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

import '../../../ApiServices/ApiService.dart';
import '../../../AppData/Routes.dart';
import '../../../AppData/SessionManager.dart';
import '../../../GlobalWidget/GlobalWidget.dart';

class AdminDashBoardController extends GetxController {
  final session = SessionManager.instance;

  final RxInt jobsTotal = 0.obs;
  final RxInt jobsCreated = 0.obs;

  var UserLoginID = "".obs;
  var UserDesignation = "".obs;
  var UserSAPCompany = "".obs;
  var UserSAPPass = "".obs;
  var UserSAPUrl = "".obs;
  var UserName = "".obs;
  var UserDepartmentName = "".obs;
  var UserDatabaseName = "".obs;
  var UserDepartmentCode = 0.obs;

  @override
  void onReady() {
    super.onReady();
    loadDatas();
  }

  @override
  void onInit() {
    super.onInit();
    // Assign session values to observable variables
    UserLoginID.value = session.getULoginId();
    UserDesignation.value = session.getUDsg();
    UserSAPCompany.value = session.getSAPCompany();
    UserSAPPass.value = session.getSAPPass();
    UserSAPUrl.value = session.getSAPUrl();
    UserName.value = session.getUSaleEmp();
    UserDepartmentName.value = session.getDepartmentName();
    UserDatabaseName.value = session.getDataBase();
    UserDepartmentCode.value = int.tryParse(session.getUDept().toString()) ?? 0;

    // Print all session values
    debugPrint("User Login ID       : ${UserLoginID.value}");
    debugPrint("User Name           : ${UserName.value}");
    debugPrint("Designation         : ${UserDesignation.value}");
    debugPrint("Department Name     : ${UserDepartmentName.value}");
    debugPrint("SAP Company         : ${UserSAPCompany.value}");
    debugPrint("SAP Password        : ${UserSAPPass.value}");
    debugPrint("SAP URL             : ${UserSAPUrl.value}");
    debugPrint("Database Name       : ${UserDatabaseName.value}");
    debugPrint("Database Code       : ${UserDepartmentCode.value}");
  }

  Future<void> loadDatas() async {
    jobsTotal.value = 0;

    try {
      GlobalWidget.showLoading(message: "Loading Job Cards...");

      final param = {
        "FormID": 7,
        "Status": "${session.getUDept()}",
        "FromDate": "",
        "ToDate": "",
        "Code": "${UserLoginID.value}",
        "Name": "${session.getUSaleEmp()}",
        "UserID": "",
        "DeptID": "",
        "Dept": "",
      };

      final url = Uri.parse(
        "${ApiService.baseUrl}/main/Get?SPName=IN_MOB_GETAll_ADMIN&DBName=${ApiService.dbname}&Parameter=${Uri.encodeComponent(jsonEncode(param))}",
      );

      debugPrint("URL : " + param.toString());
      debugPrint("URL : " + url.toString());

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['status'] == 1) {
          final List<dynamic> result = data['result'];

          if (result.isNotEmpty) {
            final item = result[0];

            jobsTotal.value = item['TotalCount'] ?? 0;
            jobsCreated.value = item['MonthCount'] ?? 0;
          }
        }
      } else {
        jobsTotal.value = 0;
        debugPrint("API Error: ${response.statusCode}");
      }
    } catch (e) {
      debugPrint("Exception in loadJobs: $e");
    } finally {
      GlobalWidget.hideLoading();
    }
  }

  Future<void> logout() async {
    try {
      await SessionManager.instance.logout();
      Get.offAllNamed('/login');
      debugPrint("User logged out successfully.");
    } catch (e) {
      debugPrint("Logout failed: $e");
    }
  }

  void navigateToJobs(String type) {
    if (session.getUDsg() == 'A') {
      if (type == "O") {
        Get.toNamed(
          AppRoutes.createjob,
          arguments: {'status': 'O', 'docEntry': '0'},
        );
      } else {
        Get.toNamed(
          AppRoutes.alterjob,
          arguments: {'statusType': 'C', 'docEntry': '0'},
        );
      }
    } else {
      GlobalWidget.showError(
        title: "Sorry",
        message: "Department Not Mentioned For You !.. Contact Admin",
      );
    }
  }


  void navigateToPerformance() {
    Get.toNamed(AppRoutes.performance, arguments: {'statusType': "type"});
  }

  void navigateToReports() {
    Get.toNamed(AppRoutes.jobreports, arguments: {'statusType': "type"});
  }

  void navigateToChassisReports() {
    Get.toNamed(AppRoutes.chassisreports, arguments: {'statusType': "type"});
  }

}
