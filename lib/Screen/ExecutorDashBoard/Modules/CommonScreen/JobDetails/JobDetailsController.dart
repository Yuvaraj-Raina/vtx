import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:vtx_new/ApiServices/ApiService.dart';
import 'package:vtx_new/AppData/SessionManager.dart';
import 'package:vtx_new/GlobalWidget/GlobalWidget.dart';

import '../../../../../GlobalWidget/ImageViewPage.dart';

class JobAttachment {
  final int docEntry;
  final String stage;
  final String user;
  final String attachUrl;

  JobAttachment({
    required this.docEntry,
    required this.stage,
    required this.user,
    required this.attachUrl,
  });

  factory JobAttachment.fromJson(Map<String, dynamic> json) {
    return JobAttachment(
      docEntry: json['DocEntry'] ?? 0,
      stage: json['U_DStage'] ?? '',
      user: json['U_User'] ?? '',
      attachUrl: json['U_Attach'] ?? '',
    );
  }
}

class JobDetailsController extends GetxController {
  final TextEditingController jobType = TextEditingController();
  final TextEditingController dealerName = TextEditingController();
  final TextEditingController branchManagerName = TextEditingController();
  final TextEditingController branchName = TextEditingController();
  final TextEditingController rmName = TextEditingController();
  final TextEditingController carMake = TextEditingController();
  final TextEditingController carModel = TextEditingController();
  final TextEditingController cusNameController = TextEditingController();
  final TextEditingController cusNoController = TextEditingController();
  final TextEditingController cusRefNoController = TextEditingController();
  final TextEditingController vsbController = TextEditingController();
  final TextEditingController wipeController = TextEditingController();
  final TextEditingController plateCodeController = TextEditingController();
  final TextEditingController plateNumController = TextEditingController();
  final TextEditingController chassisController = TextEditingController();
  final TextEditingController mileageController = TextEditingController();
  final TextEditingController remarksContoller = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController DCController = TextEditingController();
  final TextEditingController BMCController = TextEditingController();
  final TextEditingController SMCController = TextEditingController();
  final TextEditingController RMCController = TextEditingController();
  final TextEditingController MCController = TextEditingController();
  final TextEditingController OCController = TextEditingController();
  final TextEditingController factoryManName = TextEditingController();
  final TextEditingController packageName = TextEditingController();
  final TextEditingController priceType = TextEditingController();
  final TextEditingController netAmount = TextEditingController();

  final session = SessionManager.instance;

  var expectedDate = "".obs;
  var selectedDepartment = ''.obs;
  var departmentCode = ''.obs;
  var Status = ''.obs;
  var DocEntry = ''.obs;
  var DocNum = ''.obs;
  var LoginID = ''.obs;
  var DepartmentName = ''.obs;
  var priceCode = ''.obs;

  // Additional codes
  var jobTypeCode = ''.obs;
  var dealerCode = ''.obs;
  var branchCode = ''.obs;
  var carMakeCode = ''.obs;
  var carModelCode = ''.obs;
  var packageCode = ''.obs;
  var bomCode = ''.obs;
  var bomName = ''.obs;
  var paintingCode = ''.obs;
  var paintingName = ''.obs;
  var leatherCode = ''.obs;
  var leatherName = ''.obs;
  var hydroCode = ''.obs;
  var hydroName = ''.obs;

  var currentDate = "".obs;
  var currentTime = "".obs;

  // Work selection states
  var isDismantlingSelected = false.obs;
  var isPaintingSelected = false.obs;
  var isLeatherSelected = false.obs;
  var isHydrodippingSelected = false.obs;
  var isRefittingSelected = false.obs;
  var isQualitySelected = false.obs;

  // Attachments list
  final RxList<JobAttachment> attachmentList = <JobAttachment>[].obs;

  // Load / error states (used by the design to show retry UI)
  var isLoadError = false.obs;

  // Helper method to get job type name from code
  String getJobTypeName(String code) {
    switch (code.toUpperCase()) {
      case 'N':
        return 'New Job';
      case 'C':
        return 'Complimentary';
      case 'F':
        return 'FOC';
      case 'W':
        return 'Warranty';
      default:
        return code.isEmpty ? '—' : code;
    }
  }

  Map<String, List<JobAttachment>> get groupedAttachments {
    final map = <String, List<JobAttachment>>{};
    for (var attachment in attachmentList) {
      map.putIfAbsent(attachment.stage, () => []).add(attachment);
    }
    return map;
  }

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map;
    Status.value = args['status'] ?? '';
    DocEntry.value = args['docEntry'] ?? '';
    DocNum.value = args['docNum'] ?? '';

    LoginID.value = session.getULoginId();
    DepartmentName.value = session.getDepartmentName();

    final now = DateTime.now();
    currentDate.value =
    "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";

    int hour = now.hour;
    final minute = now.minute.toString().padLeft(2, '0');
    final period = hour >= 12 ? "PM" : "AM";
    hour = hour % 12;
    if (hour == 0) hour = 12;
    currentTime.value = "$hour:$minute $period";

    debugPrint("Status : ${Status.value}");
    debugPrint("DocEntry : ${DocEntry.value}");
    debugPrint("LoginID : ${LoginID.value}");
  }

  @override
  void onReady() {
    super.onReady();
    getDismantlingDetail();
  }

  @override
  void onClose() {
    dealerName.dispose();
    branchManagerName.dispose();
    branchName.dispose();
    rmName.dispose();
    carMake.dispose();
    carModel.dispose();
    cusNameController.dispose();
    cusNoController.dispose();
    cusRefNoController.dispose();
    vsbController.dispose();
    wipeController.dispose();
    plateCodeController.dispose();
    plateNumController.dispose();
    chassisController.dispose();
    mileageController.dispose();
    remarksContoller.dispose();
    priceController.dispose();
    DCController.dispose();
    BMCController.dispose();
    SMCController.dispose();
    RMCController.dispose();
    MCController.dispose();
    OCController.dispose();
    jobType.dispose();
    factoryManName.dispose();
    packageName.dispose();
    priceType.dispose();
    netAmount.dispose();
    super.onClose();
  }

  /// Repairs known malformations in the backend's hand-built JSON so a
  /// single bad field doesn't blank out the whole screen:
  ///
  /// 1. Unterminated empty-string values — e.g. when U_DteIn is NULL the
  ///    backend emits `"U_DteIn":"}` instead of `"U_DteIn":""}` (classic
  ///    symptom of raw SQL string concatenation dropping the closing
  ///    quote on NULL). We detect an opening `"` immediately followed by
  ///    a JSON structural character (`,`, `}`, `]`) with no closing quote,
  ///    and insert the missing one.
  /// 2. Trailing commas before a closing `}` or `]` (e.g. in the
  ///    Attachment array), which are invalid JSON on their own.
  ///
  /// Ideally the backend fixes root cause #1 (wrap the date field in
  /// ISNULL/COALESCE before concatenation) — this is a client-side
  /// safety net in the meantime.
  String _sanitizeJson(String raw) {
    // Fix unterminated empty-string values: "key":"} -> "key":""}
    var fixed = raw.replaceAllMapped(
      RegExp(r':\s*"(?=[,}\]])'),
          (m) => ':""',
    );
    // Fix trailing commas before a closing } or ] — e.g. the SP appends
    // '",' before the final '}' on every row, producing "field":"value",}
    // NOTE: replaceAll does NOT support $1 backreferences (that literally
    // inserts the text "$1"); replaceAllMapped + match.group(1) is required.
    fixed = fixed.replaceAllMapped(
      RegExp(r',\s*([}\]])'),
          (m) => m.group(1)!,
    );
    return fixed;
  }

  Future<void> getDismantlingDetail() async {
    try {
      isLoadError.value = false;
      GlobalWidget.showLoading(message: "Loading Details...");
      final param = {
        "FormID": 23,
        "Status": "",
        "FromDate": "",
        "ToDate": "",
        "Code": DocEntry.value,
        "Name": "",
        "UserID": "",
        "DeptID": "",
        "Dept": ""
      };

      final url = Uri.parse(
          "${ApiService.baseUrl}/main/Get?SPName=IN_MOB_GETAll&DBName=${ApiService.dbname}&Parameter=${Uri.encodeComponent(jsonEncode(param))}");

      debugPrint("URL : " + url.toString());

      final response = await http.get(url);

      if (response.statusCode == 200) {
        GlobalWidget.hideLoading();
        final jsonData = json.decode(response.body);

        if (jsonData['status'] == 1 && jsonData['result'] != null) {
          final result = jsonData['result'][0];

          // Sanitize before decoding — backend sometimes emits trailing
          // commas which are invalid JSON and would otherwise throw here.
          final cleanedResultStr = _sanitizeJson(result['Result']);
          final nestedJson = json.decode(cleanedResultStr);

          // Get Header Data
          if (nestedJson['Header'] != null && nestedJson['Header'].isNotEmpty) {
            final headerData = nestedJson['Header'][0];
            _parseHeaderData(headerData);
          }

          // Get Attachment Data
          if (nestedJson['Attachment'] != null && nestedJson['Attachment'].isNotEmpty) {
            _parseAttachmentData(nestedJson['Attachment']);
          }

          update();
          debugPrint("Data Loaded Successfully");
        } else {
          isLoadError.value = true;
          debugPrint("API returned status != 1 or empty result");
        }
      } else {
        GlobalWidget.hideLoading();
        isLoadError.value = true;
        debugPrint("API Error: ${response.statusCode}");
      }
    } catch (e, st) {
      GlobalWidget.hideLoading();
      isLoadError.value = true;
      debugPrint("Exception: $e\n$st");
      GlobalWidget.showError(title: "$e\n$st", message: "Failed to load job details. Please retry.");
    }
  }

  void _parseHeaderData(Map<String, dynamic> data) {
    // Job Context Fields
    jobTypeCode.value = data['U_NJobTyp'] ?? '';
    jobType.text = getJobTypeName(jobTypeCode.value);

    dealerCode.value = data['U_DlerCode'] ?? '';
    dealerName.text = data['U_DlerName'] ?? '';

    branchManagerName.text = data['U_MgrName'] ?? '';

    branchCode.value = data['U_BranchCd'] ?? '';
    branchName.text = data['U_BranchNm'] ?? '';

    factoryManName.text = data['U_FacMgr'] ?? '';

    // Customer Information
    cusNameController.text = data['U_Customer'] ?? '';
    cusNoController.text = data['U_MobNo'] ?? '';
    cusRefNoController.text = data['U_CusRefNo'] ?? '';

    // Vehicle Details
    carMakeCode.value = data['U_CarMake'] ?? '';
    carMake.text = data['U_CarMake1'] ?? '';

    carModel.text = data['U_Model'] ?? '';
    carModelCode.value = data['U_Model1'] ?? '';

    plateCodeController.text = data['U_PlateCode'] ?? '';
    plateNumController.text = data['U_CarPltNo'] ?? '';
    chassisController.text = data['U_ChasisNo'] ?? '';
    vsbController.text = data['U_VSB'] ?? '';

    // Remarks (U_Others field)
    remarksContoller.text = data['U_Others'] ?? '';

    // Package Information
    packageCode.value = data['U_PackCode'] ?? '';
    packageName.text = data['U_PackName'] ?? '';

    // BOM Information
    bomCode.value = data['U_ProdCode'] ?? '';
    bomName.value = data['U_ProdName'] ?? '';

    // Department Item Codes
    paintingCode.value = data['U_PItmCode'] ?? '';
    paintingName.value = data['U_PItmName'] ?? '';
    leatherCode.value = data['U_LItmCode'] ?? '';
    leatherName.value = data['U_LItmName'] ?? '';
    hydroCode.value = data['U_HItmCode'] ?? '';
    hydroName.value = data['U_HItmName'] ?? '';

    // Work Selection States
    isPaintingSelected.value = (data['U_Paint'] ?? 'N') == 'Y';
    isLeatherSelected.value = (data['U_Leath'] ?? 'N') == 'Y';
    isHydrodippingSelected.value = (data['U_HydoDipp'] ?? 'N') == 'Y';
    isDismantlingSelected.value = (data['U_Dismte'] ?? 'N') == 'Y';
    isRefittingSelected.value = (data['U_Refit'] ?? 'N') == 'Y';
    isQualitySelected.value = (data['U_QuaCon'] ?? 'N') == 'Y';

    // Price Information
    priceController.text = data['U_Price'] ?? '';
    DCController.text = data['U_Dlercomn'] ?? '';
    BMCController.text = data['U_Mgrcomm'] ?? '';
    SMCController.text = data['U_SalmanCM'] ?? '';
    MCController.text = data['U_Mangmnt'] ?? '';
    RMCController.text = data['U_RMComsn'] ?? '';
    OCController.text = data['U_OthComsn'] ?? '';
    netAmount.text = data['U_NetAmt'] ?? '';

    // Manual/Price Type
    final manualValue = data['U_Manual'];
    if (manualValue == '2' || manualValue == 2) {
      priceType.text = "PriceList";
    } else {
      priceType.text = "Manual";
    }

    // Execution Details
    selectedDepartment.value = data['U_FMStat'] ?? '';
    expectedDate.value = data['U_DteIn'] != null
        ? data['U_DteIn'].toString().split(' ')[0]
        : "";
  }

  void _parseAttachmentData(List<dynamic> attachments) {
    attachmentList.clear();

    for (var attachment in attachments) {
      attachmentList.add(JobAttachment.fromJson(attachment));
    }

    debugPrint("Attachments loaded: ${attachmentList.length}");
  }

  void viewImage(String fullUrl) {
    debugPrint("IMAGE PATH : $fullUrl");

    Get.to(() => ImageViewPage(imageUrl: fullUrl)); // Using GetX navigation
  }

}