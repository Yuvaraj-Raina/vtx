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
import 'package:vtx_new/GlobalWidget/ImageViewPage.dart';
import 'package:vtx_new/Model/Model.dart';

import '../../../../../GlobalWidget/GlobalClass.dart';

class HydroDippingDetailController extends GetxController {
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

  final session = SessionManager.instance;

  var expectedDate = "Select Date".obs;
  var selectedDepartment = ''.obs;

  var dealerCode = ''.obs;
  var Status = ''.obs;
  var Process = ''.obs;
  var DocEntry = ''.obs;
  var DocNum = ''.obs;

  var LoginID = ''.obs;
  var DepartmentName = ''.obs;

  var techList = <Tech>[].obs;
  var bomList = <BomItem>[].obs;
  var partList = <PartItemNew>[].obs;
  var attachmentList = <ImageAttachment>[].obs;

  // NEW ITEM
  var newitemList = <NewItem>[].obs;
  var newwhsList = <Whs>[].obs;
  final TextEditingController whCodeController = TextEditingController();
  final TextEditingController onHandController = TextEditingController();
  final TextEditingController itemCodeController = TextEditingController();
  var selectedItem = "".obs;
  var selectedWh = "".obs;
  var searchQuery = "".obs;
  var warehouseSearchQuery = "".obs;

  List<String> get filteredItems {
    if (newitemList.isEmpty) return [];

    return newitemList
        .where(
          (e) =>
              (e.itemName ?? '').toLowerCase().contains(
                searchQuery.value.toLowerCase(),
              ) ||
              (e.itemCode ?? '').toLowerCase().contains(
                searchQuery.value.toLowerCase(),
              ),
        )
        .map((e) => "${e.itemName ?? 'Unknown'}|${e.itemCode ?? 'N/A'}")
        .toList();
  }

  List<String> get filteredWarehouses {
    if (newwhsList.isEmpty) return [];

    return newwhsList
        .where(
          (e) =>
              (e.whsName ?? '').toLowerCase().contains(
                warehouseSearchQuery.value.toLowerCase(),
              ) ||
              (e.whsCode ?? '').toLowerCase().contains(
                warehouseSearchQuery.value.toLowerCase(),
              ),
        )
        .map(
          (e) =>
              "${e.whsName ?? 'Unknown'}|${e.whsCode ?? 'N/A'}|${e.onhand ?? 0.0}",
        )
        .toList();
  }

  final ImagePicker _picker = ImagePicker();
  var selectedTabIndex = 0.obs;

  var isBomVerified = false.obs;
  var isBomSelected = false.obs;
  var currentDate = "".obs;
  var currentTime = "".obs;

  @override
  void onReady() {
    super.onReady();

    getDismantlingDetail(); // ✅ SAFE place

    if (Status.value == "A") {
      getTechnician();
    } else if (Status.value == "I") {
      getBom();
      getParts();
      // getImages();
    }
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
      Process.value = 'Accept';
    } else if (Status.value == 'A') {
      Process.value = 'Start';
    } else if (Status.value == 'I') {
      Process.value = 'Completed';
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

    ever(selectedTabIndex, (index) {
      if (index == 1 && newitemList.isEmpty) {
        if (newitemList.isEmpty) getNewItem();
      }
    });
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
          dealerCode.value = data['U_DlerCode'] ?? '';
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

          /// 🔹 OPTIONAL EXTRA FIELDS
          selectedDepartment.value = data['U_DStatus'] ?? '';
          expectedDate.value = data['U_HComDate'] != null
              ? data['U_HComDate'].toString().split(' ')[0]
              : "Select Date";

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

  Future<void> getTechnician() async {
    try {
      GlobalWidget.showLoading(message: "Loading Details...");

      final param = {
        "FormID": 15,
        "Status": "",
        "FromDate": "",
        "ToDate": "",
        "Code": "H",
        "Name": "",
        "UserID": "",
        "DeptID": "",
        "Dept": "",
      };

      final url = Uri.parse(
        "${ApiService.baseUrl}/main/Get?SPName=IN_MOB_GETAll&DBName=${ApiService.dbname}&Parameter=${Uri.encodeComponent(jsonEncode(param))}",
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        GlobalWidget.hideLoading();
        final jsonData = json.decode(response.body);

        if (jsonData['status'] == 1 && jsonData['result'] != null) {
          techList.clear();

          List results = jsonData['result'];
          techList.value = results.map((item) => Tech.fromJson(item)).toList();

          debugPrint("Tech Data Loaded: ${techList.length} items");
        }
      } else {
        GlobalWidget.hideLoading();
        debugPrint("API Error: ${response.statusCode}");
      }
    } catch (e) {
      GlobalWidget.hideLoading();
      debugPrint("Exception: $e");
    }
  }

  Future<void> getBom() async {
    try {
      GlobalWidget.showLoading(message: "Loading Details...");

      final param = {
        "FormID": 11,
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
          bomList.clear();

          List results = jsonData['result'];
          bomList.value = results
              .map((item) => BomItem.fromJson(item))
              .toList();

          debugPrint("BOM Data Loaded: ${bomList.length} items");
        }
      } else {
        GlobalWidget.hideLoading();
        debugPrint("API Error: ${response.statusCode}");
      }
    } catch (e) {
      GlobalWidget.hideLoading();
      debugPrint("Exception: $e");
    }
  }

  Future<void> getParts() async {
    try {
      GlobalWidget.showLoading(message: "Loading Parts...");

      final param = {
        "FormID": 13,
        "Status": "",
        "FromDate": "",
        "ToDate": "",
        "Code": DocEntry.value,
        "Name": "HydroDipping",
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
          partList.clear();

          List results = jsonData['result'];
          partList.value = results
              .map((item) => PartItemNew.fromJson(item))
              .toList();

          debugPrint("Parts Loaded: ${partList.length}");
        }
      } else {
        GlobalWidget.hideLoading();
        debugPrint("API Error: ${response.statusCode}");
      }
    } catch (e) {
      GlobalWidget.hideLoading();
      debugPrint("Exception: $e");
    }
  }

  Future<void> getImages() async {
    try {
      GlobalWidget.showLoading(message: "Loading Images...");

      final param = {
        "FormID": 14,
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
        "${ApiService.baseUrl}/main/Get"
        "?SPName=IN_MOB_GETAll"
        "&DBName=${ApiService.dbname}"
        "&Parameter=${Uri.encodeComponent(jsonEncode(param))}",
      );

      debugPrint("IMAGE API URL: $url");

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);

        if (jsonData['status'] == 1 && jsonData['result'] != null) {
          attachmentList.clear();

          List results = jsonData['result'];

          attachmentList.value = results
              .map((item) => ImageAttachment.fromJson(item))
              .toList();

          debugPrint("Images Loaded: ${attachmentList.length}");
        } else {
          debugPrint("No Images Found");
        }
      } else {
        debugPrint("API Error: ${response.statusCode}");
      }
    } catch (e) {
      debugPrint("Exception in getImages: $e");
    } finally {
      GlobalWidget.hideLoading();
    }
  }

  Future<void> getNewItem() async {
    try {
      GlobalWidget.showLoading(message: "Loading Details...");

      final param = {
        "FormID": 16,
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

      final response = await http.get(url);

      if (response.statusCode == 200) {
        GlobalWidget.hideLoading();
        final jsonData = json.decode(response.body);

        if (jsonData['status'] == 1 && jsonData['result'] != null) {
          newitemList.clear();

          List results = jsonData['result'];
          newitemList.value = results
              .map((item) => NewItem.fromJson(item))
              .toList();

          debugPrint("NEW ITEM Data Loaded: ${newitemList.length} items");
        }
      } else {
        GlobalWidget.hideLoading();
        debugPrint("API Error: ${response.statusCode}");
      }
    } catch (e) {
      GlobalWidget.hideLoading();
      debugPrint("Exception: $e");
    }
  }

  Future<void> getNewWhs(itemname, itemcode) async {
    try {
      GlobalWidget.showLoading(message: "Loading Details...");

      final param = {
        "FormID": 17,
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

      final response = await http.get(url);

      if (response.statusCode == 200) {
        GlobalWidget.hideLoading();
        final jsonData = json.decode(response.body);

        if (jsonData['status'] == 1 && jsonData['result'] != null) {
          newwhsList.clear();

          List results = jsonData['result'];
          newwhsList.value = results.map((item) => Whs.fromJson(item)).toList();

          debugPrint("WHS Data Loaded: ${newwhsList.length} items");
        }
      } else {
        GlobalWidget.hideLoading();
        debugPrint("API Error: ${response.statusCode}");
      }
    } catch (e) {
      GlobalWidget.hideLoading();
      debugPrint("Exception: $e");
    }
  }

  void removeItem(int index) {
    final itemToRemove = bomList[index];

    if (itemToRemove.standartItem == 'STD') {
      GlobalWidget.showConfirmation(
        title: "Sorry",
        message:
            "You Cannot Delete this Item ${itemToRemove.itemName} Because it is a StandartItem",
        onConfirm: () {},
      );
    } else {
      GlobalWidget.showConfirmation(
        title: "Alert",
        message: "Are you Sure to Delete this Item ${itemToRemove.itemName}",
        confirmText: "Delete",
        onConfirm: () {
          bomList.removeAt(index);
        },
      );
    }

    update();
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

    if (picked != null) {
      expectedDate.value =
          "${picked.day} ${_getMonth(picked.month)} ${picked.year}";
    }
  }

  String _getMonth(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return months[month - 1];
  }

  void deletePart(int index) {
    final itemToRemove = partList[index];

    if (itemToRemove.standard == 'STD') {
      GlobalWidget.showConfirmation(
        title: "Sorry",
        message:
            "You Cannot Delete this Item ${itemToRemove.partName} Because it is a StandartItem",
        onConfirm: () {},
      );
    } else {
      GlobalWidget.showConfirmation(
        title: "Alert",
        message: "Are you Sure to Delete this Item ${itemToRemove.partName}",
        onConfirm: () {
          partList.removeAt(index);
        },
      );
    }

    update();
  }

  void viewImage(int index) {
    final path = partList[index];
    String fullUrl = "${path.image}";
    debugPrint("IMAGE PATH : $fullUrl");

    Get.to(() => ImageViewPage(imageUrl: fullUrl)); // Using GetX navigation
  }

  String getCurrentDate() {
    final now = DateTime.now();
    return "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
  }

  void toggleTable(bool value) {
    isBomSelected.value = value;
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

  Future<void> captureImage() async {
    final XFile? photo = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 80,
    );

    if (photo != null) {
      final newImage = ImageAttachment(
        docEntry: int.tryParse(DocEntry.value),
        user: session.getULoginId(),
        stage: "H",
        server: "0",
        localFile: File(photo.path),
        attachmentPath: photo.path,
        dateTime: DateTime.now().toString(),
        lineId: attachmentList.length + 1,
      );

      attachmentList.add(newImage);

      debugPrint("New Image Added:");
      debugPrint("attachmentPath  : ${newImage.localFile?.path}");
      debugPrint("LineId: ${newImage.lineId}");
      debugPrint("Server: ${newImage.server}");
    }
  }

  void removeAttachmentByItem(ImageAttachment img) {
    attachmentList.remove(img);
    attachmentList.refresh();
  }

  void SaveValidation() {
    if (remarksContoller.text.isEmpty) {
      GlobalWidget.showWarning(
        title: "Validation",
        message: "Please Enter Remarks ! ",
      );
      return;
    } else if (Status.value == "O") {
      saveJob();
    } else if (Status.value == "A") {
      bool hasAssigned = techList.any((e) => e.assigned);

      if (!hasAssigned) {
        GlobalWidget.showWarning(
          title: "Alert",
          message: "At-least Assigned One Technician !",
        );
        return;
      }
      saveJob();
    } else if (Status.value == "I") {
      if (!isBomVerified.value) {
        GlobalWidget.showWarning(
          title: "Action Required",
          message: "Please verify the BOM !",
        );
        return; // Stops the function here
      }

      if (attachmentList.length < 2) {
        GlobalWidget.showWarning(
          title: "Alert",
          message: "Please upload at least 2 images!",
        );
        return;
      }

      saveJob();
    }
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
      files: getAllImages(), // ✅ ADD THIS
    );
  }

  Map<String, dynamic> buildPostData({
    required String status, // O, A, I
    required int docEntry,
  }) {
    final now = DateTime.now();
    final date = now.toString().split(' ')[0];
    final time = now.toString().split(' ')[1].substring(0, 8);

    if (status == 'O') {
      return {
        "U_YStatus": "A",
        "U_YDteIn1": date + ' ' + time,
        "U_HComDate": formatForSapB1(expectedDate.value),
        "U_HAccept": remarksContoller.text.toString(),
      };
    }

    if (status == 'A') {
      List<Map<String, dynamic>> jcs12 = [];

      for (var e in techList) {
        // ✅ Only include checked items
        if (e.assigned) {
          jcs12.add({
            "DocEntry": docEntry,
            "U_TStage": "P",
            "U_Tech": e.techName,
          });
        }
      }

      return {
        "U_YStatus": "I",
        "U_YDteOut1": date + ' ' + time,
        "U_HStart": remarksContoller.text.toString(),
        "INS_JCS12Collection": jcs12,
      };
    }

    if (status == 'I') {
      int lineId6 = 1;
      List<Map<String, dynamic>> jcs6 = [];
      for (var e in bomList) {
        jcs6.add({
          "DocEntry": docEntry,
          "LineId": lineId6,

          "Object": e.object.toString(),

          "U_YItmCode": e.itemCode.toString(),
          "U_YItmName": e.itemName.toString(),
          "U_YQty": (e.qty ?? 0.0).toDouble(),
          "U_YConQty": (e.consumedQty ?? 0.0).toDouble(),
          "U_YExtQty": (e.extraQty ?? 0.0).toDouble(),
          "U_YTotQty": (e.totalQty ?? 0.0).toDouble(),
          "U_YONQty": (e.onHandQty ?? 0.0).toDouble(),
          "U_YWhsCode": e.whsCode.toString(),
          "U_YSerNReq": e.serialRequired.toString(),
          "U_YSerNo": e.serialNumber.toString(),
        });
        lineId6++;
      }

      List<Map<String, dynamic>> jcs11 = [];
      for (var e in attachmentList) {
        jcs11.add({
          "DocEntry": docEntry,
          "U_DStage": "HydroDipping",
          "U_User": LoginID.value,
          "U_DteTim": date,
          "U_Attach": getFileName(e.attachmentPath.toString()),
        });
      }

      return {
        "U_YStatus": "C",
        "U_YComplet": date + ' ' + time,
        "U_HComRek": remarksContoller.text.toString(),
        "INS_JCS6Collection": jcs6,
        "INS_JCS11Collection": jcs11,
        "DeliveryData": buildDeliveryDocumentData(docEntry),
      };
    }

    return {};
  }

  Map<String, dynamic> buildDeliveryDocumentData(int docEntry) {
    final now = DateTime.now();
    final currentDate = "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";

    List<Map<String, dynamic>> documentLines = [];

    for (var bomItem in bomList) {
      double totalQty = (bomItem.totalQty ?? 0.0).toDouble();

      if (totalQty > 0) {
        documentLines.add({
          "ItemCode": bomItem.itemCode.toString(),
          "ItemDescription": bomItem.itemName.toString(),
          "Quantity": totalQty,
          "UnitPrice":  "0.00",
          "WarehouseCode": bomItem.whsCode.toString(),
          "VatGroup": "",
          "CostingCode": "",
          "COGSCostingCode": "",
          "U_BaseType": "OJCS",
          "U_BaseNum": "",
          "U_BaseEntry": docEntry,
        });
      }
    }

    return {
      "Series": "", // Required - don't remove
      "DocDate": currentDate,
      "DocDueDate": currentDate,
      "TaxDate": currentDate,
      "CardCode": dealerCode.value.toString(),
      "CardName": dealerName.text.toString(),
      "DocumentLines": documentLines,
      "U_ExeDt": currentDate,
      "U_WhsName": "", // Make sure this is set
      "U_JobNumber": DocNum.value,
      "U_JobCEntry": DocEntry.value,
      "U_Stage": "4",
    };
  }


  List<String> getAllImages() {
    List<String> images = [];

    for (var e in attachmentList) {
      if (e.server == "0" &&
          e.attachmentPath != null &&
          e.attachmentPath!.isNotEmpty) {
        images.add(e.attachmentPath!);
      }
    }

    debugPrint("Images : " + images.toString());
    return images;
  }

  String getFileName(String path) {
    if (path.isEmpty) return '';
    return session.getViewUrl()+path.split('/').last;
  }

  void selectAll(bool value) {
    for (var tech in techList) {
      tech.assigned = value;
    }
    techList.refresh();
  }

  void showAddPartDialog(BuildContext context) {
    resetDialogFields();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _AddItemBottomSheet(controller: this),
    );
  }

  void resetDialogFields() {
    itemCodeController.clear();
    whCodeController.clear();
    onHandController.clear();
    selectedItem.value = '';
    selectedWh.value = '';
    searchQuery.value = '';
    warehouseSearchQuery.value = '';
  }

  void toggleAssigned(int index, bool value) {
    techList[index].assigned = value;
    techList.refresh(); // 🔥 IMPORTANT
  }

  void calculateQty(BomItem item) {
    double consumed = item.consumedQty ?? 0.0;
    double extra = item.extraQty ?? 0.0;

    item.totalQty = consumed + extra;
  }
}

class _AddItemBottomSheet extends StatefulWidget {
  final HydroDippingDetailController controller;
  const _AddItemBottomSheet({required this.controller});

  @override
  State<_AddItemBottomSheet> createState() => _AddItemBottomSheetState();
}

class _AddItemBottomSheetState extends State<_AddItemBottomSheet> {
  static const Color _primaryTeal = Color(0xFF2AAEB3);
  static const Color _navyDark = Color(0xFF1E293B);

  @override
  Widget build(BuildContext context) {
    final isDark = Get.isDarkMode;
    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF111827) : const Color(0xFFF8FAFC),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(35)),
      ),
      child: Column(
        children: [
          // --- Top handle ---
          Container(
            margin: const EdgeInsets.only(top: 15, bottom: 5),
            width: 50,
            height: 5,
            decoration: BoxDecoration(
              color: isDark ? Colors.white12 : Colors.black12,
              borderRadius: BorderRadius.circular(10),
            ),
          ),

          // --- Scrollable Inputs (take all remaining space) ---
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 25),
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 15),
                  _buildSectionLabel("ITEM IDENTIFICATION"),

                  // Item Dropdown
                  Obx(
                    () => _buildSearchableDropdown(
                      label: "Item Name",
                      hint: "Search and select item...",
                      icon: Icons.inventory_2_outlined,
                      selectedItem: widget.controller.selectedItem.value,
                      onTap: () => _showItemSearchPicker(),
                    ),
                  ),
                  const SizedBox(height: 12),

                  _buildModernTextField(
                    controller: widget.controller.itemCodeController,
                    label: "Item Code",
                    hint: "Code",
                    icon: Icons.qr_code_2_rounded,
                    isDark: isDark,
                    readOnly: true,
                  ),

                  const SizedBox(height: 20),
                  _buildSectionLabel("LOCATION & STOCK"),

                  // Warehouse Dropdown
                  Obx(
                    () => _buildSearchableDropdown(
                      label: "Warehouse",
                      hint: "Search warehouse...",
                      icon: Icons.storefront_outlined,
                      selectedItem: widget.controller.selectedWh.value,
                      onTap: () => _showWarehouseSearchPicker(),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Row for Whs Code & On Hand
                  Row(
                    children: [
                      Expanded(
                        child: _buildModernTextField(
                          controller: widget.controller.whCodeController,
                          label: "Whs Code",
                          hint: "Code",
                          icon: Icons.fmd_good_outlined,
                          isDark: isDark,
                          readOnly: true,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildModernTextField(
                          controller: widget.controller.onHandController,
                          label: "On Hand",
                          hint: "0.00",
                          icon: Icons.analytics_outlined,
                          isDark: isDark,
                          readOnly: true,
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),

          // --- Footer Button (always at bottom) ---
          _buildFooter(isDark),
        ],
      ),
    );
    // return Container(
    //   height: MediaQuery.of(context).size.height * 0.9,
    //   decoration: BoxDecoration(
    //     color: isDark ? const Color(0xFF111827) : const Color(0xFFF8FAFC),
    //     borderRadius: const BorderRadius.vertical(top: Radius.circular(35)),
    //   ),
    //   child: Column(
    //     children: [
    //       Container(
    //         margin: const EdgeInsets.only(top: 15, bottom: 5),
    //         width: 50,
    //         height: 5,
    //         decoration: BoxDecoration(
    //           color: isDark ? Colors.white12 : Colors.black12,
    //           borderRadius: BorderRadius.circular(10),
    //         ),
    //       ),
    //
    //       // --- Scrollable Inputs ---
    //       Flexible(
    //         child: SingleChildScrollView(
    //           padding: const EdgeInsets.symmetric(horizontal: 25),
    //           physics: const BouncingScrollPhysics(),
    //           child: Column(
    //             crossAxisAlignment: CrossAxisAlignment.start,
    //             mainAxisSize: MainAxisSize.max, // shrink-wrap content
    //             children: [
    //               const SizedBox(height: 15),
    //               _buildSectionLabel("ITEM IDENTIFICATION"),
    //
    //               // Item Dropdown
    //               Obx(() => _buildSearchableDropdown(
    //                 label: "Item Name",
    //                 hint: "Search and select item...",
    //                 icon: Icons.inventory_2_outlined,
    //                 selectedItem: widget.controller.selectedItem.value,
    //                 onTap: () => _showItemSearchPicker(),
    //               )),
    //               const SizedBox(height: 12),
    //
    //               _buildModernTextField(
    //                 controller: widget.controller.itemCodeController,
    //                 label: "Item Code",
    //                 hint: "Code",
    //                 icon: Icons.qr_code_2_rounded,
    //                 isDark: isDark,
    //                 readOnly: true,
    //               ),
    //
    //               const SizedBox(height: 20),
    //               _buildSectionLabel("LOCATION & STOCK"),
    //
    //               // Warehouse Dropdown
    //               Obx(() => _buildSearchableDropdown(
    //                 label: "Warehouse",
    //                 hint: "Search warehouse...",
    //                 icon: Icons.storefront_outlined,
    //                 selectedItem: widget.controller.selectedWh.value,
    //                 onTap: () => _showWarehouseSearchPicker(),
    //               )),
    //               const SizedBox(height: 12),
    //
    //               // Row for Whs Code & On Hand
    //               Row(
    //                 children: [
    //                   Expanded(
    //                     child: _buildModernTextField(
    //                       controller: widget.controller.whCodeController,
    //                       label: "Whs Code",
    //                       hint: "Code",
    //                       icon: Icons.fmd_good_outlined,
    //                       isDark: isDark,
    //                       readOnly: true,
    //                     ),
    //                   ),
    //                   const SizedBox(width: 12),
    //                   Expanded(
    //                     child: _buildModernTextField(
    //                       controller: widget.controller.onHandController,
    //                       label: "On Hand",
    //                       hint: "0.00",
    //                       icon: Icons.analytics_outlined,
    //                       isDark: isDark,
    //                       readOnly: true,
    //                       keyboardType: TextInputType.number,
    //                     ),
    //                   ),
    //                 ],
    //               ),
    //               const SizedBox(height: 8),
    //             ],
    //           ),
    //         ),
    //       ),
    //
    //       // --- Footer Button ---
    //       _buildFooter(isDark),
    //     ],
    //   ),
    // );
  }

  // ---------------- ITEM PICKER ----------------
  void _showItemSearchPicker() {
    final isDark = Get.isDarkMode;
    final RxList<String> itemsToShow = <String>[].obs;
    itemsToShow.value = widget.controller.filteredItems;

    _openPickerSheet(
      title: "Select Item",
      isDark: isDark,
      onSearch: (val) {
        widget.controller.searchQuery.value = val;
        itemsToShow.value = widget.controller.filteredItems;
      },
      content: Obx(
        () => ListView.separated(
          padding: const EdgeInsets.all(20),
          shrinkWrap: true,
          itemCount: itemsToShow.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final parts = itemsToShow[index].split('|');
            return _buildPickerCard(
              name: parts[0],
              code: parts.length > 1 ? parts[1] : "N/A",
              isDark: isDark,
              icon: Icons.inventory_2_outlined,
              onTap: () async {
                widget.controller.selectedItem.value = parts[0];

                if (parts.length > 1)
                  widget.controller.itemCodeController.text = parts[1];

                await widget.controller.getNewWhs(
                  widget.controller.selectedItem.value,
                  widget.controller.itemCodeController.text,
                );
                Get.back();
              },
            );
          },
        ),
      ),
    );
  }

  // ---------------- WAREHOUSE PICKER ----------------
  void _showWarehouseSearchPicker() {
    final isDark = Get.isDarkMode;
    final RxList<String> whsToShow = <String>[].obs;
    whsToShow.value = widget.controller.filteredWarehouses;

    _openPickerSheet(
      title: "Select Warehouse",
      isDark: isDark,
      onSearch: (val) {
        widget.controller.warehouseSearchQuery.value = val;
        whsToShow.value = widget.controller.filteredWarehouses;
      },
      content: Obx(
        () => ListView.separated(
          padding: const EdgeInsets.all(20),
          shrinkWrap: true,
          itemCount: whsToShow.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final parts = whsToShow[index].split('|');
            final name = parts[0];
            final code = parts.length > 1 ? parts[1] : "N/A";
            final onHand = parts.length > 2 ? parts[2] : "0.00";

            return _buildPickerCard(
              name: name,
              code: "$code    |    OnHand: $onHand",
              isDark: isDark,
              icon: Icons.storefront_outlined,
              onTap: () {
                widget.controller.selectedWh.value = name;
                widget.controller.whCodeController.text = code;
                widget.controller.onHandController.text = onHand;
                Get.back();
              },
            );
          },
        ),
      ),
    );
  }

  // ---------------- PICKER SHEET ----------------
  void _openPickerSheet({
    required String title,
    required bool isDark,
    required Function(String) onSearch,
    required Widget content,
  }) {
    Get.bottomSheet(
      Container(
        height: Get.height * 0.8,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF111827) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(35)),
        ),
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: isDark ? Colors.white12 : Colors.black12,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Text(
                title,
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w800,
                  fontSize: 20,
                  color: isDark ? Colors.white : _navyDark,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: TextField(
                onChanged: onSearch,
                style: GoogleFonts.plusJakartaSans(
                  color: isDark ? Colors.white : Colors.black,
                ),
                decoration: InputDecoration(
                  hintText: "Search...",
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: _primaryTeal,
                  ),
                  filled: true,
                  fillColor: isDark ? Colors.white10 : Colors.grey[100],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            Expanded(child: content),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  // ---------------- PICKER CARD ----------------
  Widget _buildPickerCard({
    required String name,
    required String code,
    required bool isDark,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: isDark ? Colors.white.withOpacity(0.03) : Colors.white,
          border: Border.all(
            color: isDark ? Colors.white10 : Colors.grey[200]!,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: _primaryTeal.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: _primaryTeal, size: 20),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: isDark ? Colors.white : _navyDark,
                    ),
                  ),
                  Text(
                    "Code: $code",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.add_circle_outline_rounded,
              color: _primaryTeal,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- DROPDOWNS & FIELDS ----------------
  Widget _buildSearchableDropdown({
    required String label,
    required String hint,
    required IconData icon,
    required String selectedItem,
    required VoidCallback onTap,
  }) {
    final isDark = Get.isDarkMode;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFieldLabel(label),
        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: BoxDecoration(
              color: isDark ? Colors.white.withOpacity(0.03) : Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isDark ? Colors.white12 : Colors.grey[200]!,
              ),
            ),
            child: Row(
              children: [
                Icon(icon, color: _primaryTeal, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    selectedItem.isEmpty ? hint : selectedItem,
                    style: GoogleFonts.plusJakartaSans(
                      color: selectedItem.isEmpty
                          ? Colors.grey[400]
                          : (isDark ? Colors.white : _navyDark),
                      fontWeight: selectedItem.isEmpty
                          ? FontWeight.w400
                          : FontWeight.w600,
                    ),
                  ),
                ),
                const Icon(
                  Icons.unfold_more_rounded,
                  color: _primaryTeal,
                  size: 18,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildModernTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    required bool isDark,
    bool readOnly = false,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFieldLabel(label),
        TextField(
          controller: controller,
          readOnly: readOnly,
          keyboardType: keyboardType,
          style: GoogleFonts.plusJakartaSans(
            color: isDark ? Colors.white : _navyDark,
            fontWeight: FontWeight.w600,
          ),
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon, color: _primaryTeal, size: 20),
            filled: true,
            fillColor: isDark ? Colors.white.withOpacity(0.03) : Colors.white,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide(
                color: isDark ? Colors.white12 : Colors.grey[200]!,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: const BorderSide(color: _primaryTeal, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }

  // ---------------- FOOTER ----------------
  Widget _buildFooter(bool isDark) {
    return Container(
      padding: const EdgeInsets.fromLTRB(25, 20, 25, 40),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF111827) : Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: () {
          if (widget.controller.selectedItem.value.isEmpty) {
            GlobalWidget.showWarning(
              title: "Alert",
              message: "Please select an item !",
            );
            return;
          }

          if (widget.controller.selectedWh.value.isEmpty) {
            GlobalWidget.showWarning(
              title: "Alert",
              message: "Please select an WareHouse !",
            );
            return;
          }

          final newItem = BomItem(
            itemName: widget.controller.selectedItem.value,
            itemCode: widget.controller.itemCodeController.text,
            whsCode: widget.controller.whCodeController.text,
            onHandQty: double.tryParse(widget.controller.onHandController.text),
            consumedQty: 1.00,
            qty: 1.00,
            extraQty: 0.00,
            standartItem: "NEW",
          );

          widget.controller.bomList.add(newItem);

          // Close bottom sheet
          Get.back();

          // Optional: Show a confirmation
          Get.snackbar("Success", "Item added to BOM");
          Get.back();
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: _primaryTeal,
          minimumSize: const Size(double.infinity, 56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        child: Text(
          "Add to BOM",
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  // ---------------- LABELS ----------------
  Widget _buildFieldLabel(String label) => Padding(
    padding: const EdgeInsets.only(left: 8, bottom: 8),
    child: Text(
      label.toUpperCase(),
      style: GoogleFonts.plusJakartaSans(
        fontSize: 10,
        fontWeight: FontWeight.w800,
        color: _primaryTeal,
        letterSpacing: 1.1,
      ),
    ),
  );

  Widget _buildSectionLabel(String text) => Padding(
    padding: const EdgeInsets.only(left: 4, bottom: 12),
    child: Text(
      text,
      style: GoogleFonts.plusJakartaSans(
        fontSize: 11,
        fontWeight: FontWeight.w900,
        color: _primaryTeal,
        letterSpacing: 1.2,
      ),
    ),
  );
}
