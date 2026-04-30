import 'dart:convert';

import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:vtx_new/ApiServices/ApiService.dart';
import 'package:vtx_new/AppData/SessionManager.dart';
import 'package:vtx_new/GlobalWidget/GlobalWidget.dart';

class JobStageModel {
  final String title;
  final String status;
  final bool isDone;
  final bool isActive;
  final IconData icon;

  JobStageModel({
    required this.title,
    required this.status,
    required this.isDone,
    required this.isActive,
    required this.icon,
  });

  factory JobStageModel.fromJson(Map<String, dynamic> json) {
    return JobStageModel(
      title: json['title'] ?? '',
      status: json['status'] ?? '',
      isDone: json['isDone'] == 1,
      isActive: json['isActive'] == 1,
      icon: getIcon(json['title'] ?? ''),
    );
  }
}

class JobCardReportModel {
  final String docNum;
  final String carModel;
  final String plateNo;
  final List<JobStageModel> stages;

  JobCardReportModel({
    required this.docNum,
    required this.carModel,
    required this.plateNo,
    required this.stages,
  });

  factory JobCardReportModel.fromJson(Map<String, dynamic> json) {
    return JobCardReportModel(
      docNum: json['docNum'] ?? '',
      carModel: json['carModel'] ?? '',
      plateNo: json['plateNo'] ?? '',
      stages: (json['stages'] as List<dynamic>)
          .map((e) => JobStageModel.fromJson(e))
          .toList(),
    );
  }
}

IconData getIcon(String title) {
  switch (title) {
    case 'Dismantling':
      return Icons.build_rounded;
    case 'Painting':
      return Icons.format_paint_rounded;
    case 'Leather Work':
      return Icons.airline_seat_recline_extra_rounded;
    case 'Hydro Dipping':
      return Icons.water_drop_rounded;
    case 'Refitting':
      return Icons.settings_rounded;
    case 'Quality Check':
      return Icons.verified_user_rounded;
    default:
      return Icons.work_outline;
  }
}

class ReportController extends GetxController {
  var jobReports = <JobCardReportModel>[].obs;
  var filteredReports = <JobCardReportModel>[].obs;

  final session = SessionManager.instance;

  var UserLoginID = "".obs;
  var UserDesignation = "".obs;
  var UserSAPCompany = "".obs;
  var UserSAPPass = "".obs;
  var UserSAPUrl = "".obs;
  var UserName = "".obs;
  var UserDepartmentName = "".obs;
  var UserDatabaseName = "".obs;


  @override
  void onReady() {
    // TODO: implement onReady
    super.onReady();
    loadDatas();
  }


  @override
  void onInit() {
    super.onInit();
    jobReports.clear();
    filteredReports.clear();

    UserLoginID.value = session.getULoginId();
    UserDesignation.value = session.getUDsg();
    UserSAPCompany.value = session.getSAPCompany();
    UserSAPPass.value = session.getSAPPass();
    UserSAPUrl.value = session.getSAPUrl();
    UserName.value = session.getUSaleEmp();
    UserDepartmentName.value = session.getDepartmentName();
    UserDatabaseName.value = session.getDataBase();

    // Print all session values
    print("User Login ID       : ${UserLoginID.value}");
    print("User Name           : ${UserName.value}");
    print("Designation         : ${UserDesignation.value}");
    print("Department Name     : ${UserDepartmentName.value}");
    print("SAP Company         : ${UserSAPCompany.value}");
    print("SAP Password        : ${UserSAPPass.value}");
    print("SAP URL             : ${UserSAPUrl.value}");
    print("Database Name       : ${UserDatabaseName.value}");


  }

  Future<void> loadDatas() async {

    try {
      GlobalWidget.showLoading(message: "Loading Job Cards...");

      final param = {
        "FormID": 21,
        "Status": "",
        "FromDate": "",
        "ToDate": "",
        "Code": "${UserLoginID.value}",
        "Name": "${session.getUDept()}",
        "UserID": "",
        "DeptID": "",
        "Dept": "",
      };

      final url = Uri.parse(
        "${ApiService.baseUrl}/main/Get?SPName=IN_MOB_GETAll&DBName=${ApiService
            .dbname}&Parameter=${Uri.encodeComponent(jsonEncode(param))}",
      );

      print("URL : " + url.toString());

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['status'] == 1) {
          final List<dynamic> result = data['result'];

          if (result.isNotEmpty) {
            final rawData = result[0]['data'];

            if (rawData != null && rawData.toString().isNotEmpty) {
              try {
                final List<dynamic> jsonList = jsonDecode(rawData);

                jobReports.value = jsonList
                    .map((e) => JobCardReportModel.fromJson(e))
                    .toList();

                filteredReports.assignAll(jobReports);

                print("Loaded Jobs: ${jobReports.length}");
              } catch (e) {
                print("JSON Parse Error: $e");
                print("RAW DATA: $rawData");
              }
            }
          }
        }
      }
    } catch (e) {
      print("Exception in loadJobs: $e");
    } finally {
      GlobalWidget.hideLoading();
    }
  }
  void filterSearch(String query) {
    if (query.isEmpty) {
      filteredReports.assignAll(jobReports);
    } else {
      filteredReports.assignAll(
        jobReports.where((item) =>
        item.carModel.toLowerCase().contains(query.toLowerCase()) ||
            item.docNum.toLowerCase().contains(query.toLowerCase())),
      );
    }
  }

}
