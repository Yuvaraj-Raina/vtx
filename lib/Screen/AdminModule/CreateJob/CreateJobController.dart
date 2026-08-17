import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';

import 'package:http/http.dart' as http;

import 'package:vtx_new/ApiServices/ApiService.dart';
import 'package:vtx_new/ApiServices/SapService.dart';
import 'package:vtx_new/AppData/SessionManager.dart';
import 'package:vtx_new/GlobalWidget/GlobalWidget.dart';
import 'package:vtx_new/Model/Model.dart';

class CreateJobController extends GetxController {
  final TextEditingController jobType = TextEditingController();
  final TextEditingController dealerName = TextEditingController();
  final TextEditingController branchName = TextEditingController();
  final TextEditingController factoryManName = TextEditingController();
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
  final TextEditingController packageName = TextEditingController();
  final TextEditingController priceType = TextEditingController();

  final TextEditingController priceController = TextEditingController();
  final TextEditingController DCController = TextEditingController();
  final TextEditingController BMCController = TextEditingController();
  final TextEditingController SMCController = TextEditingController();
  final TextEditingController RMCController = TextEditingController();
  final TextEditingController MCController = TextEditingController();
  final TextEditingController OCController = TextEditingController();

  var jobTypeCode = "".obs;
  var dealerCode = "".obs;
  var branchCode = "".obs;
  var factoryMancode = "".obs;
  var carMakeCode = "".obs;
  var carModelCode = "".obs;
  var packageCode = "".obs;
  var priceCode = "".obs;

  var jobCode = ''.obs;
  var jobName = ''.obs;
  var bomCode = ''.obs;
  var bomName = ''.obs;
  var painting = ''.obs;
  var leather = ''.obs;
  var hydro = ''.obs;
  var department = ''.obs;
  var packDealerCode = ''.obs;
  var packDealerName = ''.obs;
  var priceName = ''.obs;

  final session = SessionManager.instance;

  var Status = ''.obs;
  var Process = ''.obs;
  var DocEntry = ''.obs;
  var DocNum = ''.obs;

  var LoginID = ''.obs;
  var DepartmentName = ''.obs;

  var isDismantlingSelected = false.obs;
  var isPaintingSelected = false.obs;
  var isLeatherSelected = false.obs;
  var isHydrodippingSelected = false.obs;
  var isRefittingSelected = false.obs;
  var isQualitySelected = true.obs;

  var currentDate = "".obs;
  var currentTime = "".obs;

  final RxList<UserModel> typeList = <UserModel>[].obs;
  final RxList<UserModel> dealersList = <UserModel>[].obs;
  final RxList<UserModel> branchesList = <UserModel>[].obs;
  final RxList<UserModel> fmList = <UserModel>[].obs;
  final RxList<UserModel> carMakeList = <UserModel>[].obs;
  final RxList<UserModel> carModelList = <UserModel>[].obs;

  final RxList<JobDetailsModel> jobDetailsList = <JobDetailsModel>[].obs;
  final RxList<UserModel> priceList = <UserModel>[].obs;
  final RxList<BomAdmin> bomDetailsList = <BomAdmin>[].obs;

  var dismantlingCode = ''.obs;
  var dismantlingName = ''.obs;

  var paintingCode = ''.obs;
  var paintingName = ''.obs;

  var leatherCode = ''.obs;
  var leatherName = ''.obs;

  var hydroCode = ''.obs;
  var hydroName = ''.obs;

  var refitCode = ''.obs;
  var refitName = ''.obs;

  var qualityCode = ''.obs;
  var qualityName = ''.obs;

  var deliveryCode = ''.obs;
  var deliveryName = ''.obs;

  @override
  void onReady() {
    super.onReady();
    getManagers(1, {
      "FormID": 1,
      "Status": "",
      "FromDate": "",
      "ToDate": "",
      "Code": "D",
      "Name": "",
      "UserID": "",
      "DeptID": "",
      "Dept": "",
    });

    getManagers(8, {
      "FormID": 8,
      "Status": "",
      "FromDate": "",
      "ToDate": "",
      "Code": "D",
      "Name": "",
      "UserID": "",
      "DeptID": "",
      "Dept": "",
    });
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

    if (Status.value == 'O') {
      Process.value = 'Created';
    } else if (Status.value == 'A') {
      Process.value = 'Updated';
    }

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

    ever(priceCode, (String code) {
      if (code == "P") {
        tempCall();
      }
    });
  }

  void updateType(UserModel type) {
    jobType.text = type.name ?? '';
    jobTypeCode.value = type.code ?? '';

    dealerName.clear();
    branchName.clear();

    dealersList.clear();
    branchesList.clear();

    update();
    getManagers(2, {
      "FormID": 2,
      "Status": "",
      "FromDate": "",
      "ToDate": "",
      "Code": type.code ?? "D",
      "Name": type.name ?? "",
      "UserID": "",
      "DeptID": "",
      "Dept": "",
    });
  }

  void updateDealer(UserModel dealer) {
    dealerName.text = dealer.name ?? '';
    dealerCode.value = dealer.code ?? '';

    // Clear downstream values

    update();

    getManagers(3, {
      "FormID": 3,
      "Status": "",
      "FromDate": "",
      "ToDate": "",
      "Code":
          dealer.code ??
          "", // Passes the selected dealer code to filter managers
      "Name": dealer.name ?? "",
      "UserID": "",
      "DeptID": "",
      "Dept": "",
    });
  }

  void updateBranch(UserModel branch) {
    branchName.text = branch.name ?? '';
    branchCode.value = branch.code ?? '';

    update();

    getManagers(4, {
      "FormID": 4,
      "Status": "",
      "FromDate": "",
      "ToDate": "",
      "Code": branch.code ?? "",
      "Name": branch.name ?? "",
      "UserID": "",
      "DeptID": "",
      "Dept": "",
    });
  }

  void updateFM(UserModel fm) {
    factoryManName.text = fm.name ?? '';
    factoryMancode.value = fm.code ?? '';

    update();
    getManagers(5, {
      "FormID": 5,
      "Status": "",
      "FromDate": "",
      "ToDate": "",
      "Code": "",
      "Name": "",
      "UserID": "",
      "DeptID": "",
      "Dept": "",
    });
  }

  void updateCarMake(UserModel cm) {
    carMake.text = cm.name ?? '';
    carMakeCode.value = cm.code ?? '';

    update();
    getManagers(6, {
      "FormID": 6,
      "Status": "",
      "FromDate": "",
      "ToDate": "",
      "Code": cm.code,
      "Name": cm.name,
      "UserID": "",
      "DeptID": "",
      "Dept": "",
    });
  }

  void updateCarModel(UserModel cm) {
    carModel.text = cm.name ?? '';
    carModelCode.value = cm.code ?? '';

    update();
  }

  bool validateChassis() {
    if (chassisController.text.length != 18) {
      Get.snackbar(
        "Invalid Input",
        "Chassis number must be exactly 18 characters.",
      );
      return false;
    }
    return true;
  }

  Future<void> updatePack(JobDetailsModel type) async {
    bomCode.value = type.bomCode ?? '';
    bomName.value = type.bomName ?? '';
    painting.value = type.painting ?? '';
    leather.value = type.leather ?? '';
    hydro.value = type.hydro ?? '';
    department.value = type.department ?? '';
    dealerCode.value = type.dealerCode ?? '';
    packDealerName.value = type.dealerName ?? '';

    packageName.text = type.name ?? '';
    packageCode.value = type.code ?? '';

    isPaintingSelected.value = (type.painting == 'Y');
    isLeatherSelected.value = (type.leather == 'Y');
    isHydrodippingSelected.value = (type.hydro == 'Y');
    isRefittingSelected.value = (type.refit == 'Y');

    isDismantlingSelected.value = true;
    isRefittingSelected.value = true;
    isQualitySelected.value = true;

    await getManagers(9, {
      "FormID": 9,
      "Status": "",
      "FromDate": "",
      "ToDate": "",
      "Code": "${bomCode.value}",
      "Name": "${branchCode.value}",
      "UserID": "",
      "DeptID": "",
      "Dept": "",
    });

    await getManagers(10, {
      "FormID": 10,
      "Status": "",
      "FromDate": "",
      "ToDate": "",
      "Code": "${bomCode.value}",
      "Name": "",
      "UserID": "",
      "DeptID": "",
      "Dept": "",
    });

    update();
  }

  void priceListType(UserModel type) {
    priceType.text = type.name ?? '';
    priceCode.value = type.code ?? '';
    update();
  }

  void tempCall() {
    if (priceCode.value == "P") {
      getManagers(11, {
        "FormID": 11,
        "Status": "",
        "FromDate": "",
        "ToDate": "",
        "Code": bomCode.value,
        "Name": dealerCode.value,
        "UserID": "",
        "DeptID": "",
        "Dept": "",
      });
    }
  }

  @override
  void onClose() {
    dealerName.dispose();
    branchName.dispose();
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
    super.onClose();
  }

  Future<void> getManagers(int formID, Map<String, dynamic> param) async {
    try {
      GlobalWidget.showLoading(message: "Loading Details...");

      final url = Uri.parse(
        "${ApiService.baseUrl}/main/Get"
        "?SPName=IN_MOB_GETAll_ADMIN"
        "&DBName=${ApiService.dbname}"
        "&Parameter=${Uri.encodeComponent(jsonEncode(param))}",
      );

      final response = await http.get(url);

      debugPrint("Send url : ${url}");
      debugPrint("Send Data : ${param}");
      debugPrint("Response : ${response.body}");

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);

        if (jsonData['status'] == 1) {
          final List<dynamic> resultList = jsonData['result'] ?? [];

          List<UserModel> users = (jsonData['result'] as List? ?? [])
              .map((e) => UserModel.fromJson(e))
              .toList();

          switch (formID) {
            case 1:
              typeList.assignAll(users);
              break;
            case 2:
              dealersList.assignAll(users);
              break;
            case 3:
              branchesList.assignAll(users);
              break;
            case 4:
              fmList.assignAll(users);
              break;
            case 5:
              carMakeList.assignAll(users);
              break;
            case 6:
              carModelList.assignAll(users);
              break;
            case 8:
              List<JobDetailsModel> jobs = (jsonData['result'] as List? ?? [])
                  .map((e) => JobDetailsModel.fromJson(e))
                  .toList();

              jobDetailsList.assignAll(jobs);
              debugPrint("Loaded Count: ${jobDetailsList.length}");
              break;

            case 9:
              List<BomAdmin> jobs = (jsonData['result'] as List? ?? [])
                  .map((e) => BomAdmin.fromJson(e))
                  .toList();

              bomDetailsList.assignAll(jobs);
              debugPrint("Loaded Count: ${jobDetailsList.length}");
              break;
            case 10:
              priceList.assignAll(users);
              break;
            case 11:
              if (resultList.isNotEmpty) {
                final data = resultList[0];

                priceController.text = data['Price']?.toString() ?? '0.00';
                DCController.text = data['U_DC']?.toString() ?? '0.00';
                BMCController.text = data['U_BMC']?.toString() ?? '0.00';
                SMCController.text = data['U_SMC']?.toString() ?? '0.00';
                RMCController.text = data['U_RMC']?.toString() ?? '0.00';
                MCController.text = data['U_MC']?.toString() ?? '0.00';
                OCController.text = data['U_OC']?.toString() ?? '0.00';

                update();
              }
              break;
          }
        } else {
          debugPrint("API Status Failed");
        }
      } else {
        debugPrint("HTTP Error: ${response.statusCode}");
      }
    } catch (e) {
      debugPrint("Exception: $e");
    } finally {
      GlobalWidget.hideLoading();
    }
  }

  Future<void> selectDate() async {
    final isDark = Get.isDarkMode;

    DateTime? picked = await showDatePicker(
      context: Get.context!,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF2AAEB3),
              primary: const Color(0xFF2AAEB3),
              onPrimary: Colors.white,
              surface: isDark ? const Color(0xFF1E293B) : Colors.white,
              onSurface: isDark ? Colors.white : const Color(0xFF1E293B),
            ),
            dialogTheme: DialogThemeData(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
            ),
          ),
          child: child!,
        );
      },
    );
  }

  void SaveValidation() {
    // 1. Job Type Validation
    if (jobType.text.trim().isEmpty) {
      GlobalWidget.showError(
        title: "Job Context",
        message: "Please choose a valid Job Type.",
      );
      return;
    }

    // 2. Dealer Validation
    if (dealerName.text.trim().isEmpty) {
      GlobalWidget.showError(
        title: "Job Context",
        message: "Dealer assignment is required.",
      );
      return;
    }

    // 3. Branch Validation
    if (branchName.text.trim().isEmpty) {
      GlobalWidget.showError(
        title: "Job Context",
        message: "Please select an operational Branch.",
      );
      return;
    }

    // 4. Factory Manager Validation
    if (factoryManName.text.trim().isEmpty) {
      GlobalWidget.showError(
        title: "Job Context",
        message: "Please assign a Factory Manager.",
      );
      return;
    }

    if (cusNameController.text.trim().isEmpty) {
      GlobalWidget.showError(
        title: "Customer Information",
        message: "Customer Name field cannot be empty.",
      );
      return;
    }

    if (cusNoController.text.trim().isEmpty) {
      GlobalWidget.showError(
        title: "Customer Information",
        message: "Customer Contact Number is required.",
      );
      return;
    }

    if (carMake.text.trim().isEmpty) {
      GlobalWidget.showError(
        title: "Vehicle Details",
        message: "Please select a valid Car Make.",
      );
      return;
    }

    if (carModel.text.trim().isEmpty) {
      GlobalWidget.showError(
        title: "Vehicle Details",
        message: "Please select a valid Car Model.",
      );
      return;
    }

    if (chassisController.text.trim().isEmpty) {
      GlobalWidget.showError(
        title: "Vehicle Details",
        message: "Chassis Number is required.",
      );
      return;
    }

    if (chassisController.text.trim().length != 18) {
      GlobalWidget.showError(
        title: "Invalid Input",
        message:
            "Chassis number mismatch. It must contain exactly 18 characters (Current: ${chassisController.text.length}).",
      );
      return;
    }

    if (mileageController.text.trim().isEmpty) {
      GlobalWidget.showError(
        title: "Vehicle Details",
        message: "Please key in current Mileage counters.",
      );
      return;
    }

    if (priceCode.value.isEmpty) {
      GlobalWidget.showError(
        title: "Price Details",
        message: "Please Select Price Type.",
      );
      return;
    }

    if (priceCode.value == 'M' && priceController.text.trim().isEmpty) {
      GlobalWidget.showError(
        title: "Price Details",
        message: "Please Enter value for Price",
      );
      return;
    }

    saveJob();
  }

  Future<void> saveJob() async {
    final sap = Get.find<SAPService>();

    await sap.processJob(
      baseUrl: session.getSAPUrl(),
      username: session.getSAPUser(),
      password: session.getSAPPass(),
      companyDB: session.getSAPCompany(),
      process: Process.value,
      status: "N",
      docEntry: int.tryParse(DocEntry.value.toString()) ?? 0,
      postData: buildPostData(
        status: "N",
        docEntry: int.tryParse(DocEntry.value.toString()) ?? 0,
      ),
      files: [], // ✅ ADD THIS
    );
  }

  Map<String, dynamic> buildPostData({
    required String status,
    required int docEntry,
  }) {
    var paintingCode = ''.obs;
    var paintingName = ''.obs;
    var leatherCode = ''.obs;
    var leatherName = ''.obs;
    var hydroCode = ''.obs;
    var hydroName = ''.obs;

    List<Map<String, dynamic>> jcs2 = [];
    int lineId2 = 1;
    for (var e in bomDetailsList) {
      if (e.stage == 'P' && isPaintingSelected.value == true) {
        paintingCode.value = e.mainItemCode.toString();
        paintingName.value = e.mainItemName.toString();

        jcs2.add({
          "DocEntry": docEntry,
          "LineId": lineId2,
          "U_PItmCode": e.itemCode.toString(),
          "U_PItmName": e.itemName.toString(),
          "U_PQty": (e.qty ?? 0.0).toDouble(),
          "U_PConQty": 0.0,
          "U_PExtQty": 0.0,
          "U_PTotQty": 0.0,
          "U_PONQty": e.onHand.toString(),
          "U_PWhsCode": e.whsCode.toString(),
          "U_PSerNReq": e.serialRequired.toString(),
        });
        lineId2++;
      }
    }

    List<Map<String, dynamic>> jcs4 = [];
    int lineId4 = 1;
    for (var e in bomDetailsList) {
      if (e.stage == 'L' && isLeatherSelected.value == true) {
        leatherCode.value = e.mainItemCode.toString();
        leatherName.value = e.mainItemName.toString();

        jcs4.add({
          "DocEntry": docEntry,
          "LineId": lineId4,
          "U_LItmCode": e.itemCode.toString(),
          "U_LItmName": e.itemName.toString(),
          "U_LQty": (e.qty ?? 0.0).toDouble(),
          "U_LConQty": 0.0,
          "U_LExtQty": 0.0,
          "U_LTotQty": 0.0,
          "U_LONQty": e.onHand.toString(),
          "U_LWhsCode": e.whsCode.toString(),
          "U_LSerNReq": e.serialRequired.toString(),
        });
        lineId4++;
      }
    }

    List<Map<String, dynamic>> jcs6 = [];
    int lineId6 = 1;
    for (var e in bomDetailsList) {
      if (e.stage == 'H' && isHydrodippingSelected.value == true) {
        hydroCode.value = e.mainItemCode.toString();
        hydroName.value = e.mainItemName.toString();

        jcs6.add({
          "DocEntry": docEntry,
          "LineId": lineId6,
          "U_YItmCode": e.itemCode.toString(),
          "U_YItmName": e.itemName.toString(),
          "U_YQty": (e.qty ?? 0.0).toDouble(),
          "U_YConQty": 0.0,
          "U_YExtQty": 0.0,
          "U_YTotQty": 0.0,
          "U_YONQty": e.onHand.toString(),
          "U_YWhsCode": e.whsCode.toString(),
          "U_YSerNReq": e.serialRequired.toString(),
        });
        lineId6++;
      }
    }

    double _parseDouble(String text) {
      return double.tryParse(text) ?? 0.00;
    }

    double netAmount =
        _parseDouble(priceController.text) -
        (_parseDouble(DCController.text) +
            _parseDouble(BMCController.text) +
            _parseDouble(SMCController.text) +
            _parseDouble(MCController.text) +
            _parseDouble(RMCController.text) +
            _parseDouble(OCController.text));

    return {
      "U_NJobTyp": jobTypeCode.value,
      "U_DlerCode": dealerCode.value,
      "U_DlerName": dealerName.text,

      "U_MgrName": session.getUSaleEmp(),

      "U_BranchCd": branchCode.value,
      "U_BranchNm": branchName.text,

      "U_FacMgr": factoryManName.text,
      "U_Customer": cusNameController.text,
      "U_MobNo": cusNoController.text,
      "U_CusRefNo": cusRefNoController.text,

      "U_CarMake": carMakeCode.value,
      "U_CarMake1": carMake.text,

      "U_Model": carModel.text,
      "U_Model1": carModelCode.value,

      "U_PlateCode": plateCodeController.text,
      "U_CarPltNo": plateNumController.text,
      "U_ChasisNo": chassisController.text,

      "U_VSB": vsbController.text,
      "U_Others": remarksContoller.text,

      "U_FMStat": "O",
      "U_MgrBulk": "O",
      "U_Status": "O",

      "U_PackCode": packageCode.value,
      "U_PackName": packageName.text,

      "U_ProdCode": bomCode.value,
      "U_ProdName": bomName.value,

      "U_PItmCode": paintingCode.value,
      "U_PItmName": paintingName.value,

      "U_LItmCode": leatherCode.value,
      "U_LItmName": leatherName.value,

      "U_HItmCode": hydroCode.value,
      "U_HItmName": hydroName.value,

      "U_Paint": isPaintingSelected.value ? 'Y' : 'N',
      "U_Leath": isLeatherSelected.value ? 'Y' : 'N',
      "U_HydoDipp": isHydrodippingSelected.value ? 'Y' : 'N',

      "U_Dismte": isDismantlingSelected.value ? 'Y' : 'N',
      "U_Painting": isPaintingSelected.value ? 'Y' : 'N',
      "U_LeaSec": isLeatherSelected.value ? 'Y' : 'N',
      "U_HydoDip": isHydrodippingSelected.value ? 'Y' : 'N',
      "U_Refit": isRefittingSelected.value ? 'Y' : 'N',
      "U_QuaCon": isQualitySelected.value ? 'Y' : 'N',

      "U_Price": priceController.text.isNotEmpty
          ? priceController.text.toString()
          : "0.00",
      "U_Dlercomn": DCController.text.isNotEmpty
          ? DCController.text.toString()
          : "0.00",
      "U_Mgrcomm": BMCController.text.isNotEmpty
          ? BMCController.text.toString()
          : "0.00",
      "U_SalmanCM": SMCController.text.isNotEmpty
          ? SMCController.text.toString()
          : "0.00",
      "U_Mangmnt": MCController.text.isNotEmpty
          ? MCController.text.toString()
          : "0.00",
      "U_RMComsn": RMCController.text.isNotEmpty
          ? RMCController.text.toString()
          : "0.00",
      "U_OthComsn": OCController.text.isNotEmpty
          ? OCController.text.toString()
          : "0.00",

      "U_NetAmt": netAmount.toStringAsFixed(4),

      "U_Manual" : priceCode.value == 'P' ? 2 : 1,
      "INS_JCS2Collection": jcs2,
      "INS_JCS4Collection": jcs4,
      "INS_JCS6Collection": jcs6,
    };
  }

  List<String> getAllImages() {
    List<String> images = [];

    return images;
  }

  String getFileName(String path) {
    if (path.isEmpty) return '';
    return session.getViewUrl()+path.split('/').last;
  }

  String getCurrentDate() {
    final now = DateTime.now();
    return "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
  }

  String getCurrentTime() {
    final now = DateTime.now();
    int hour = now.hour;
    final minute = now.minute.toString().padLeft(2, '0');

    final period = hour >= 12 ? "PM" : "AM";
    hour = hour % 12;
    if (hour == 0) hour = 12;

    return "$hour:$minute $period";
  }
}
