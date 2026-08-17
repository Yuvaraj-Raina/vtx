import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:vtx_new/ApiServices/ApiService.dart';
import 'package:vtx_new/AppData/SessionManager.dart';
import 'package:vtx_new/GlobalWidget/GlobalWidget.dart';


class ReportController extends GetxController {
  var jobReports = <JobCardReportModel>[].obs;
  var filteredReports = <JobCardReportModel>[].obs;
  var activeFilter = 'All'.obs;
  final session = SessionManager.instance;

  var UserLoginID = "".obs;
  var UserDesignation = "".obs;
  var UserSAPCompany = "".obs;
  var UserSAPPass = "".obs;
  var UserSAPUrl = "".obs;
  var UserName = "".obs;
  var UserDepartmentName = "".obs;
  var UserDatabaseName = "".obs;
  var UserDepartmentCode = 0.obs;

  var startDate = Rxn<DateTime>();
  var endDate = Rxn<DateTime>();



  void filterByStatus(String status) {
    activeFilter.value = status;

    if (status == 'All') {
      filteredReports.assignAll(jobReports);
    } else {
      filteredReports.assignAll(jobReports.where((report) {
        String currentStatus = "Open";
        if (report.stages.any((s) => s.isActive)) {
          currentStatus = "In Progress";
        } else if (report.stages.every((s) => s.isDone)) {
          currentStatus = "Completed";
        }

        return currentStatus == status;
      }).toList());
    }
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
    UserDepartmentCode.value = int.tryParse(session.getUDept().toString()) ?? 0;

    debugPrint("User Login ID       : ${UserLoginID.value}");
    debugPrint("User Name           : ${UserName.value}");
    debugPrint("Designation         : ${UserDesignation.value}");
    debugPrint("Department Name     : ${UserDepartmentName.value}");
    debugPrint("SAP Company         : ${UserSAPCompany.value}");
    debugPrint("SAP Password        : ${UserSAPPass.value}");
    debugPrint("SAP URL             : ${UserSAPUrl.value}");
    debugPrint("Database Name       : ${UserDatabaseName.value}");

    WidgetsBinding.instance.addPostFrameCallback((_) {
      loadDatas("", "");
    });
  }

  Future<void> loadDatas(fromdate, todate) async {
    try {
      GlobalWidget.showLoading(message: "Loading Job Cards...");

      final param = {
        "FormID": 21,
        "Status": "${session.getUDept()}",
        "FromDate": fromdate,
        "ToDate": todate,
        "Code": (UserDepartmentCode.value == 8 || UserDepartmentCode.value == 9)
            ? "${session.getUSaleEmp()}"
            : "${UserLoginID.value}",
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
            final rawData = result[0]['data'];

            if (rawData != null && rawData.toString().isNotEmpty) {
              try {
                final List<dynamic> jsonList = jsonDecode(rawData);

                jobReports.value = jsonList
                    .map((e) => JobCardReportModel.fromJson(e))
                    .toList();

                filteredReports.assignAll(jobReports);

                debugPrint("Loaded Jobs: ${jobReports.length}");
              } catch (e) {
                debugPrint("JSON Parse Error: $e");
                debugPrint("RAW DATA: $rawData");
              }
            }
          }
        }
      }
    } catch (e) {
      debugPrint("Exception in loadJobs: $e");
    } finally {
      GlobalWidget.hideLoading();
    }
  }

  void filterSearch(String query) {
    if (query.isEmpty) {
      filteredReports.assignAll(jobReports);
    } else {
      filteredReports.assignAll(
        jobReports.where(
          (item) =>
              item.carModel.toLowerCase().contains(query.toLowerCase()) ||
              item.docNum.toLowerCase().contains(query.toLowerCase()),
        ),
      );
    }
  }
}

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
  final String carMake;
  final String chassisNo;
  final String branchName;
  final String managerName;
  final String plateNo;
  final List<JobStageModel> stages;

  JobCardReportModel({
    required this.docNum,
    required this.carModel,
    required this.carMake,
    required this.chassisNo,
    required this.branchName,
    required this.managerName,
    required this.plateNo,
    required this.stages,
  });


  factory JobCardReportModel.fromJson(Map<String, dynamic> json) {
    return JobCardReportModel(
      docNum: json['docNum'] ?? '',
      carModel: json['carModel'] ?? '',
      carMake: json['carMake'] ?? '',
      chassisNo: json['chassisNo'] ?? '',
      branchName: json['branchName'] ?? '',
      managerName: json['managerName'] ?? '',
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