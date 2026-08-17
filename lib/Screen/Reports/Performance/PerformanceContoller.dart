import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:vtx_new/ApiServices/ApiService.dart';
import 'package:vtx_new/AppData/SessionManager.dart';
import 'package:vtx_new/GlobalWidget/GlobalWidget.dart';

class PerformanceController extends GetxController {
  final session = SessionManager.instance;

  var jobsTotal = 0.obs;
  var jobsAssigned = 0.obs;
  var jobsAccepted = 0.obs;
  var jobsStarted = 0.obs;
  var jobsCompleted = 0.obs;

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
    UserLoginID.value = session.getULoginId();
    UserDesignation.value = session.getUDsg();
    UserSAPCompany.value = session.getSAPCompany();
    UserSAPPass.value = session.getSAPPass();
    UserSAPUrl.value = session.getSAPUrl();
    UserName.value = session.getUSaleEmp();
    UserDepartmentName.value = session.getDepartmentName();
    UserDatabaseName.value = session.getDataBase();
    UserDepartmentCode.value = int.tryParse(session.getUDept().toString()) ?? 0;
     debugPrint("User Login ID       : ${UserLoginID.value}");
    debugPrint("User Name           : ${UserName.value}");
    debugPrint("Designation         : ${UserDesignation.value}");
    debugPrint("Department Name     : ${UserDepartmentName.value}");
    debugPrint("SAP Company         : ${UserSAPCompany.value}");
    debugPrint("SAP Password        : ${UserSAPPass.value}");
    debugPrint("SAP URL             : ${UserSAPUrl.value}");
    debugPrint("Database Name       : ${UserDatabaseName.value}");
    debugPrint("Database Code       : ${UserDepartmentCode.value}");

    loadDatas();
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
        "Code": (UserDepartmentCode.value == 8 || UserDepartmentCode.value == 9) ? "${session.getUSaleEmp()}" : "${UserLoginID.value}",
        "Name": "${session.getUDept()}",
        "UserID": "",
        "DeptID": "",
        "Dept": "",
      };

      final url = Uri.parse(
        "${ApiService.baseUrl}/main/Get?SPName=IN_MOB_GETAll&DBName=${ApiService.dbname}&Parameter=${Uri.encodeComponent(jsonEncode(param))}",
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
        debugPrint("API Error: ${response.statusCode}");
      }
    } catch (e) {
      debugPrint("Exception in loadJobs: $e");
    } finally {
      GlobalWidget.hideLoading();
    }
  }

}