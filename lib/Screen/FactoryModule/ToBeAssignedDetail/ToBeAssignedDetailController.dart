import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:vtx_new/ApiServices/ApiService.dart';
import 'package:vtx_new/ApiServices/SapService.dart';
import 'package:vtx_new/AppData/SessionManager.dart';
import 'package:vtx_new/GlobalWidget/GlobalWidget.dart';
import 'package:vtx_new/Model/Model.dart';

class ToBeAssignedDetailController extends GetxController {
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
  final TextEditingController packCodeController = TextEditingController();
  final TextEditingController packNameController = TextEditingController();
  final TextEditingController packPriceController = TextEditingController();

  final session = SessionManager.instance;

  var isD = 'N'.obs;
  var isP = 'N'.obs;
  var isL = 'N'.obs;
  var isH = 'N'.obs;
  var isR = 'N'.obs;
  var isQ = 'N'.obs;
  var isDel = 'N'.obs;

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
  var isQualitySelected = false.obs;
  var isDeliverySelected = false.obs;

  var currentDate = "".obs;
  var currentTime = "".obs;

  var dismantleList = <UserModel>[].obs;
  var paintList = <UserModel>[].obs;
  var leatherList = <UserModel>[].obs;
  var hydroList = <UserModel>[].obs;
  var refitList = <UserModel>[].obs;
  var qualityList = <UserModel>[].obs;
  var deliveryList = <UserModel>[].obs;

  var selectedDismantlingUser = Rxn<UserModel>();
  var selectedPaintingUser = Rxn<UserModel>();
  var selectedLeatherUser = Rxn<UserModel>();
  var selectedHydroUser = Rxn<UserModel>();
  var selectedRefitUser = Rxn<UserModel>();
  var selectedQualityUser = Rxn<UserModel>();
  var selectedDeliveryUser = Rxn<UserModel>();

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

    getDismantlingDetail(); // ✅ SAFE place
    getManager();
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
      Process.value = 'Assigned';
    } else if (Status.value == 'A') {
      Process.value = 'Update';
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
    super.onClose();
  }

  Future<void> getManager() async {
    try {
      GlobalWidget.showLoading(message: "Loading Details...");

      final param = {
        "FormID": 1,
        "Status": "",
        "FromDate": "",
        "ToDate": "",
        "Code": "D",
        "Name": "",
        "UserID": "",
        "DeptID": "",
        "Dept": "",
      };

      final url = Uri.parse(
        "${ApiService.baseUrl}/main/Get?SPName=IN_MOB_GETAll_FACTORY&DBName=${ApiService.dbname}&Parameter=${Uri.encodeComponent(jsonEncode(param))}",
      );

      final response = await http.get(url);

      debugPrint("MANAGER Send : ${url}");
      debugPrint("MANAGER Response : ${response.body}");
      if (response.statusCode == 200) {
        GlobalWidget.hideLoading();
        final jsonData = json.decode(response.body);

        if (jsonData['status'] == 1) {
          String resultString = jsonData['result'][0]['ResultJSON'];

          final resultJson = json.decode(resultString);

          dismantleList.value = (resultJson['DismantleUser'] as List? ?? [])
              .map((e) => UserModel.fromJson(e))
              .toList();

          paintList.value = (resultJson['PaintUser'] as List? ?? [])
              .map((e) => UserModel.fromJson(e))
              .toList();

          leatherList.value = (resultJson['LeatherUser'] as List? ?? [])
              .map((e) => UserModel.fromJson(e))
              .toList();

          hydroList.value = (resultJson['HydroUser'] as List? ?? [])
              .map((e) => UserModel.fromJson(e))
              .toList();

          refitList.value = (resultJson['RefitUser'] as List? ?? [])
              .map((e) => UserModel.fromJson(e))
              .toList();

          qualityList.value = (resultJson['QualityUser'] as List? ?? [])
              .map((e) => UserModel.fromJson(e))
              .toList();

          deliveryList.value = (resultJson['DeliveryUser'] as List? ?? [])
              .map((e) => UserModel.fromJson(e))
              .toList();
        }
      } else {
        GlobalWidget.hideLoading();
      }
    } catch (e) {
      GlobalWidget.hideLoading();
    }
  }

  Future<void> getDismantlingDetail() async {
    try {
      GlobalWidget.showLoading(message: "Loading Details...");
      final param = {
        "FormID": 1,
        "Status": "",
        "FromDate": "",
        "ToDate": "",
        "Code": DocEntry.value,
        "Name": "",
        "UserID": "",
        "DeptID": "",
        "Dept": "",
      };

      final url = Uri.parse(
        "${ApiService.baseUrl}/main/Get?SPName=IN_MOB_GETAll&DBName=${ApiService.dbname}&Parameter=${Uri.encodeComponent(jsonEncode(param))}",
      );

      debugPrint("URL : " + url.toString());

      final response = await http.get(url);

      if (response.statusCode == 200) {
        GlobalWidget.hideLoading();
        final jsonData = json.decode(response.body);

        if (jsonData['status'] == 1 && jsonData['result'] != null) {
          final data = jsonData['result'][0];

          /// 🔹 SET DATA TO CONTROLLERS
          jobType.text = getJobTypeName(data['U_NJobTyp']);
          dealerName.text = data['U_DlerName'] ?? '';
          branchManagerName.text = data['U_BRMangr'] ?? '';
          branchName.text = data['U_BranchNm'] ?? '';
          rmName.text = data['U_Salname'] ?? '';

          carMake.text = data['U_CarMake1'] ?? '';
          carModel.text = data['U_Model'] ?? '';

          cusNameController.text = data['U_Customer'] ?? '';
          cusNoController.text = data['U_MobNo'] ?? '';
          cusRefNoController.text = data['U_CusRefNo'] ?? '';
          vsbController.text = data['U_VSB'] ?? '';
          wipeController.text = data['U_WIP'] ?? '';
          plateCodeController.text = data['U_PlateCode'] ?? '';
          plateNumController.text = data['U_CarPltNo'] ?? '';
          chassisController.text = data['U_ChasisNo'] ?? '';
          mileageController.text = data['U_OthrDet'] ?? '';

          packCodeController.text = data['U_PackCode'] ?? '';
          packNameController.text = data['U_PackName'] ?? '';
          packPriceController.text = data['Price'] ?? '';

          isDismantlingSelected.value = isYes(data['U_Dismte'] ?? 'N');
          isPaintingSelected.value = isYes(data['U_Painting'] ?? 'N');
          isLeatherSelected.value = isYes(data['U_LeaSec'] ?? 'N');
          isHydrodippingSelected.value = isYes(data['U_HydoDip'] ?? 'N');
          isRefittingSelected.value = isYes(data['U_Refit'] ?? 'N');
          isQualitySelected.value = isYes(data['U_QuaCon'] ?? 'N');
          isDeliverySelected.value = true;

          isD.value = data['U_Dismte'] ?? 'N';
          isP.value = data['U_Painting'] ?? 'N';
          isL.value = data['U_LeaSec'] ?? 'N';
          isH.value = data['U_HydoDip'] ?? 'N';
          isR.value = data['U_Refit'] ?? 'N';
          isQ.value = data['U_QuaCon'] ?? 'N';
          isDel.value = 'Y';

          update();
          debugPrint("Data Loaded Successfully");
        }
      } else {
        debugPrint("API Error: ${response.statusCode}");
      }
    } catch (e) {
      GlobalWidget.hideLoading();
      debugPrint("Exception: $e");
    }
  }

  bool isYes(dynamic value) {
    return value?.toString().toUpperCase() == 'Y';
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

    // if (picked != null) {
    //   expectedDate.value =
    //   "${picked.day} ${_getMonth(picked.month)} ${picked.year}";
    // }
  }

  void SaveValidation() {
    if (isD.value == 'Y' &&
        (dismantlingCode.value.isEmpty || dismantlingName.value.isEmpty)) {
      GlobalWidget.showError(
        title: "Sorry",
        message: "Assign user for Dismantling!",
      );
      return;
    }

    if (isP.value == 'Y' &&
        (paintingCode.value.isEmpty || paintingName.value.isEmpty)) {
      GlobalWidget.showError(
        title: "Sorry",
        message: "Assign user for Painting!",
      );
      return;
    }

    if (isL.value == 'Y' &&
        (leatherCode.value.isEmpty || leatherName.value.isEmpty)) {
      GlobalWidget.showError(
        title: "Sorry",
        message: "Assign user for Leather Work!",
      );
      return;
    }

    if (isH.value == 'Y' &&
        (hydroCode.value.isEmpty || hydroName.value.isEmpty)) {
      GlobalWidget.showError(
        title: "Sorry",
        message: "Assign user for Hydrodipping!",
      );
      return;
    }

    if (isR.value == 'Y' &&
        (refitCode.value.isEmpty || refitName.value.isEmpty)) {
      GlobalWidget.showError(
        title: "Sorry",
        message: "Assign user for Refitting!",
      );
      return;
    }

    if (isQ.value == 'Y' &&
        (qualityCode.value.isEmpty || qualityName.value.isEmpty)) {
      GlobalWidget.showError(
        title: "Sorry",
        message: "Assign user for Quality Check!",
      );
      return;
    }

    if (isDel.value == 'Y' &&
        (deliveryCode.value.isEmpty || deliveryName.value.isEmpty)) {
      GlobalWidget.showError(
        title: "Sorry",
        message: "Assign user for Delivery!",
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
      status: Status.value,
      docEntry: int.tryParse(DocEntry.value.toString()) ?? 0,
      postData: buildPostData(
        status: Status.value,
        docEntry: int.tryParse(DocEntry.value.toString()) ?? 0,
      ),
      files: [], // ✅ ADD THIS
    );
  }

  Map<String, dynamic> buildPostData({
    required String status,
    required int docEntry,
  }) {
    // if (status == 'O') {
    return {
      "U_DLogin": dismantlingCode.value,
      "U_DExeName": dismantlingName.value,
      "U_DStatus": "O",

      "U_PLogin": paintingCode.value,
      "U_PExeName": paintingName.value,
      "U_PStatus": "O",

      "U_LLogin": leatherCode.value,
      "U_LExeName": leatherName.value,
      "U_LStatus": "O",

      "U_YLogin": hydroCode.value,
      "U_YExeName": hydroName.value,
      "U_YStatus": "O",

      "U_RLogin": refitCode.value,
      "U_RExeName": refitName.value,
      "U_RStatus": "O",

      "U_QLogin": qualityCode.value,
      "U_QExeName": qualityName.value,
      "U_QStatus": "O",

      "U_VLogin": deliveryCode.value,
      "U_VExeName": deliveryName.value,

      "U_FacMgr": session.getUSaleEmp(),
      "U_FMStat": "A",
    };
    // }

    return {};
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
