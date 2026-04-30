import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:lottie/lottie.dart';
import 'package:vtx_new/ApiServices/ApiService.dart';
import 'package:vtx_new/AppData/Routes.dart';
import 'package:vtx_new/AppData/SessionManager.dart';
import 'package:vtx_new/GlobalWidget/GlobalWidget.dart';

class SupervisorDashBoardController extends GetxController {
  final session = SessionManager.instance;

  final RxInt jobsTotal = 0.obs;
  final RxInt jobsAssigned = 0.obs;
  final RxInt jobsAccepted = 0.obs;
  final RxInt jobsStarted = 0.obs;
  final RxInt jobsCompleted = 0.obs;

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
    print("User Login ID       : ${UserLoginID.value}");
    print("User Name           : ${UserName.value}");
    print("Designation         : ${UserDesignation.value}");
    print("Department Name     : ${UserDepartmentName.value}");
    print("SAP Company         : ${UserSAPCompany.value}");
    print("SAP Password        : ${UserSAPPass.value}");
    print("SAP URL             : ${UserSAPUrl.value}");
    print("Database Name       : ${UserDatabaseName.value}");
    print("Database Code       : ${UserDepartmentCode.value}");
  }

  Future<void> loadDatas() async {
    jobsTotal.value = 0;
    jobsAssigned.value = 0;
    jobsAccepted.value = 0;
    jobsStarted.value = 0;
    jobsCompleted.value = 0;
    int formid;

    switch (UserDepartmentCode.value) {
      case 6:
        formid = 19;
        break;

      case 7:
        formid = 20;
        break;

      default:
        formid = 18;
    }

    try {
      GlobalWidget.showLoading(message: "Loading Job Cards...");

      final param = {
        "FormID": formid,
        "Status": "${session.getUDept()}",
        "FromDate": "",
        "ToDate": "",
        "Code": "${UserLoginID.value}",
        "Name": "${session.getUDept()}",
        "UserID": "",
        "DeptID": "",
        "Dept": "",
      };

      final url = Uri.parse(
        "${ApiService.baseUrl}/main/Get?SPName=IN_MOB_GETAll&DBName=${ApiService.dbname}&Parameter=${Uri.encodeComponent(jsonEncode(param))}",
      );

      print("URL : " + url.toString());

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['status'] == 1) {
          final List<dynamic> result = data['result'];

          if (result.isNotEmpty) {
            final item = result[0];

            jobsTotal.value = item['TotalCount'] ?? 0;
            jobsAssigned.value = item['AssignedCount'] ?? 0;
            jobsAccepted.value = item['AcceptCount'] ?? 0;
            jobsStarted.value = item['StartCount'] ?? 0;
            jobsCompleted.value = item['CompleteCount'] ?? 0;
          }
        }
      } else {
        jobsTotal.value = 0;
        jobsAssigned.value = 0;
        jobsAccepted.value = 0;
        jobsStarted.value = 0;
        jobsCompleted.value = 0;
        print("API Error: ${response.statusCode}");
      }
    } catch (e) {
      print("Exception in loadJobs: $e");
    } finally {
      GlobalWidget.hideLoading();
    }
  }

  Future<void> logout() async {
    try {
      await SessionManager.instance.logout();
      Get.offAllNamed('/login');
      print("User logged out successfully.");
    } catch (e) {
      print("Logout failed: $e");
    }
  }

  void navigateToJobs(String type) {
    if (session.getUDept() == '1') {
      Get.toNamed(AppRoutes.dismantlingjob, arguments: {'statusType': type});
    } else if (session.getUDept() == '2') {
      Get.toNamed(AppRoutes.paintingjob, arguments: {'statusType': type});
    } else if (session.getUDept() == '3') {
      Get.toNamed(AppRoutes.leatherjob, arguments: {'statusType': type});
    } else if (session.getUDept() == '4') {
      Get.toNamed(AppRoutes.hydrodippingjob, arguments: {'statusType': type});
    } else if (session.getUDept() == '5') {
      Get.toNamed(AppRoutes.refittingjob, arguments: {'statusType': type});
    } else if (session.getUDept() == '6') {
      Get.toNamed(AppRoutes.qualityjob, arguments: {'statusType': type});
    } else if (session.getUDept() == '7') {
      Get.toNamed(AppRoutes.deliveryjob, arguments: {'statusType': type});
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
    Get.toNamed(AppRoutes.reports, arguments: {'statusType': "type"});
  }
}
