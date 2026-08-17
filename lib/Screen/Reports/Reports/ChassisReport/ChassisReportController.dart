import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

import '../../../../ApiServices/ApiService.dart';
import '../../../../AppData/SessionManager.dart';
import '../../../../GlobalWidget/GlobalWidget.dart';

class ChassisReportController extends GetxController {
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

  // Chassis Number Controller
  final TextEditingController chassisController = TextEditingController();

  var reportData = <String, dynamic>{}.obs;
  var isLoading = false.obs;
  var hasSearched = false.obs;
  var searchError = "".obs;

  // Selected tab for switching report views: 0 = Progress List, 1 = Bar Chart, 2 = Trend Line
  var selectedTab = 0.obs;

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
  }

  @override
  void onReady() {
    super.onReady();
  }

  // Validate chassis number
  bool isValidChassisNumber(String chassisNo) {
    chassisNo = chassisNo.trim();

    if (chassisNo.isEmpty) {
      searchError.value = "Please enter chassis number";
      return false;
    }

    if (chassisNo.length != 18) {
      searchError.value = "Chassis number must be exactly 18 characters";
      return false;
    }

    if (!RegExp(r'^[A-Za-z0-9]+$').hasMatch(chassisNo)) {
      searchError.value = "Chassis number must be alphanumeric";
      return false;
    }

    searchError.value = "";
    return true;
  }

  // Search by chassis number
  Future<void> searchByChassisNumber() async {
    final chassisNo = chassisController.text.trim().toUpperCase();
    chassisController.text = chassisNo;


    // Validate
    if (!isValidChassisNumber(chassisNo)) {
      return;
    }

    try {
      isLoading.value = true;
      hasSearched.value = true;
      searchError.value = "";

      GlobalWidget.showLoading(message: "Searching Chassis: $chassisNo...");

      final param = {
        "FormID": "22",
        "Status": "${session.getUDept()}",
        "FromDate": "",
        "ToDate": "",
        "Code": chassisNo,
        "Name": "${session.getUDept()}",
        "UserID": "",
        "DeptID": "",
        "Dept": "",
      };

      final url = Uri.parse(
        "${ApiService.baseUrl}/main/Get?SPName=IN_MOB_GETAll&DBName=${ApiService.dbname}&Parameter=${Uri.encodeComponent(jsonEncode(param))}",
      );

      debugPrint("========================================");
      debugPrint("Chassis Search URL: ${url.toString()}");
      debugPrint("Parameters: ${jsonEncode(param)}");
      debugPrint("========================================");

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
        },
      ).timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw Exception('Connection timeout. Please try again.');
        },
      );

      debugPrint("Response Status: ${response.statusCode}");
      debugPrint("Response Body: ${response.body}");
      debugPrint("========================================");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['status'] == 1) {
          final List<dynamic> result = data['result'];

          if (result.isNotEmpty) {
            reportData.value = Map<String, dynamic>.from(result[0]);
            searchError.value = "";

            // Calculate overall percentage from the existing percentage fields
            _calculateOverallPercentage();

            debugPrint("========================================");
            debugPrint("Report Data: ${reportData.value}");
            debugPrint("========================================");
          } else {
            reportData.value = {};
            searchError.value = "No data found for chassis: $chassisNo";
            GlobalWidget.showError(title: "Error", message: searchError.value);
          }
        } else {
          reportData.value = {};
          searchError.value = data['message'] ?? "Failed to fetch data";
          GlobalWidget.showError(title: "Error", message: searchError.value);
        }
      } else {
        reportData.value = {};
        searchError.value = "Server error: ${response.statusCode}";
        GlobalWidget.showError(title: "Error", message: searchError.value);
      }
    } catch (e) {
      debugPrint("Exception in searchByChassisNumber: $e");
      reportData.value = {};
      searchError.value = "Failed to load data: ${e.toString()}";
      GlobalWidget.showError(title: "Error", message: searchError.value);
    } finally {
      isLoading.value = false;
      GlobalWidget.hideLoading();
    }
  }

  // Calculate overall percentage using weighted average
  void _calculateOverallPercentage() {
    if (reportData.isEmpty) return;

    // Define weights for each stage (total = 100)
    final Map<String, double> weights = {
      "FactoryManager_Pct": 15.0,
      "Dismantling_Pct": 15.0,
      "Painting_Pct": 20.0,
      "Leather_Pct": 15.0,
      "Hydrodipping_Pct": 10.0,
      "Refitting_Pct": 15.0,
      "Quality_Pct": 5.0,
      "Delivery_Pct": 5.0,
    };

    double totalWeightedPercentage = 0.0;
    double totalWeight = 0.0;

    weights.forEach((key, weight) {
      // Get percentage from response (API already returns percentages)
      final pctStr = reportData[key]?.toString() ?? "0";
      final pct = double.tryParse(pctStr) ?? 0.0;

      // Only add weight if the stage exists in the response
      if (reportData.containsKey(key)) {
        totalWeightedPercentage += (pct * weight) / 100.0;
        totalWeight += weight;
      }

      debugPrint("$key: $pct% (Weight: $weight, Contribution: ${(pct * weight) / 100.0})");
    });

    // Calculate final percentage
    double overallPct = totalWeight > 0 ? totalWeightedPercentage : 0.0;

    reportData["OverallCompletion"] = overallPct.toStringAsFixed(1);
    reportData["OverallCompletionValue"] = overallPct;

    // Also store Factory Manager Status from the response
    if (reportData.containsKey("FactoryManagerStatus")) {
      reportData["FactoryManager_Status"] = reportData["FactoryManagerStatus"]?.toString() ?? "O";
    }

    debugPrint("========================================");
    debugPrint("Total Weighted: $totalWeightedPercentage");
    debugPrint("Total Weight: $totalWeight");
    debugPrint("Overall Completion: ${overallPct.toStringAsFixed(1)}%");
    debugPrint("========================================");
  }

  // Get status color based on percentage
  Color getStatusColor(double percentage) {
    if (percentage >= 100) return Colors.green;
    if (percentage >= 60) return const Color(0xFF2AAEB3);
    if (percentage >= 25) return Colors.orange;
    return Colors.grey;
  }

  // Get status text from FactoryManagerStatus field
  String getStatusText(String status) {
    if (status.isEmpty) return 'Open';

    switch (status.toUpperCase()) {
      case 'C':
        return 'Complete';
      case 'S':
        return 'In Progress';
      case 'A':
        return 'Accepted';
      case 'O':
        return 'Open';
      case 'P':
        return 'Pending';
      default:
        return status;
    }
  }

  // Clear search
  void clearSearch() {
    chassisController.clear();
    reportData.value = {};
    hasSearched.value = false;
    searchError.value = "";
    selectedTab.value = 0;
  }

  @override
  void onClose() {
    chassisController.dispose();
    super.onClose();
  }
}