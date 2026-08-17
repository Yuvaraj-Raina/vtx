import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:vtx_new/ApiServices/ApiService.dart';
import 'package:vtx_new/GlobalWidget/GlobalWidget.dart';
import 'package:vtx_new/Model/Model.dart';
import 'package:vtx_new/AppData/SessionManager.dart';

class DeliveryJobController extends GetxController {
  var jobs = <JobCardModel>[].obs;
  var allJobs = <JobCardModel>[];
  // var isLoading = false.obs;

  var searchQuery = "".obs;
  var startDate = Rxn<DateTime>();
  var endDate = Rxn<DateTime>();
  var jobType = "O".obs;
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

    // Print all session values
    debugPrint("User Login ID       : ${UserLoginID.value}");
    debugPrint("User Name           : ${UserName.value}");
    debugPrint("Designation         : ${UserDesignation.value}");
    debugPrint("Department Name     : ${UserDepartmentName.value}");
    debugPrint("SAP Company         : ${UserSAPCompany.value}");
    debugPrint("SAP Password        : ${UserSAPPass.value}");
    debugPrint("SAP URL             : ${UserSAPUrl.value}");
    debugPrint("Database Name       : ${UserDatabaseName.value}");
    
    final args = Get.arguments;
    if (args != null) {
      jobType.value = args['statusType'] ?? 'O';
    }


    Future.delayed(Duration(milliseconds: 200), () {
      loadJobs(jobType.value);
    });
  }

  Future<void> refreshJobs() async => await loadJobs(jobType.value);

  void updateDates(DateTime? start, DateTime? end) {
    startDate.value = start;
    endDate.value = end;
    loadJobs(jobType.value);
  }

  Future<void> loadJobs(String type) async {
    try {
      // isLoading.value = true;

      // ✅ SHOW LOADING
      GlobalWidget.showLoading(message: "Loading Job Cards...");

      final param = {
        "FormID": 8,
        "Status": type,
        "FromDate": startDate.value != null
            ? startDate.value!.toIso8601String().split('T')[0]
            : "",
        "ToDate": endDate.value != null
            ? endDate.value!.toIso8601String().split('T')[0]
            : "",
        "Code": "${UserLoginID.value}",
        "Name": "",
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

          final loadedJobs = result
              .map(
                (item) => JobCardModel(
                  docEntry: item['DocEntry']?.toString() ?? "",
                  docNum: item['DocNum']?.toString() ?? "",
                  carMake: item['CarModel'] ?? "",
                  model: item['U_NJobTyp'] ?? "",
                  chasisNo: item['ChassisNo'] ?? "",
                  dealerName: item['DealerName'] ?? "",
                  status: item['U_JobStatus'] ?? "",
                  date: item['U_DocDate'] ?? "",
                  carPlateNo: item['PlateNo'] ?? "",
                  emirateId: item['EmirateID'] ?? "",
                ),
              )
              .toList();

          allJobs = loadedJobs;
          jobs.value = loadedJobs;
        } else {
          jobs.clear();
        }
      } else {
        debugPrint("API Error: ${response.statusCode}");
        jobs.clear();
      }
    } catch (e) {
      debugPrint("Exception in loadJobs: $e");
      jobs.clear();
    } finally {
      // isLoading.value = false;

      // ✅ ALWAYS HIDE LOADING (IMPORTANT)
      GlobalWidget.hideLoading();
    }
  }

  void filterJobs(String query) {
    searchQuery.value = query;

    if (query.isEmpty) {
      jobs.value = allJobs;
    } else {
      final lowerQuery = query.toLowerCase();

      jobs.value = allJobs.where((job) {
        return job.docNum.toLowerCase().contains(lowerQuery) ||
            job.carMake.toLowerCase().contains(lowerQuery) ||
            job.model.toLowerCase().contains(lowerQuery) ||
            job.chasisNo.toLowerCase().contains(lowerQuery) ||
            job.dealerName.toLowerCase().contains(lowerQuery) ||
            job.carPlateNo.toLowerCase().contains(lowerQuery) ||
            job.emirateId.toLowerCase().contains(lowerQuery) ||
            job.status.toLowerCase().contains(lowerQuery);
      }).toList();
    }
  }
}
