import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:signature/signature.dart';
import 'package:vtx_new/ApiServices/ApiService.dart';
import 'package:vtx_new/ApiServices/SapService.dart';
import 'package:vtx_new/AppData/SessionManager.dart';
import 'package:vtx_new/GlobalWidget/GlobalWidget.dart';
import 'package:vtx_new/Model/Model.dart';

class DeliveryDetailController extends GetxController {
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

  var Status = ''.obs;
  var Process = ''.obs;
  var DocEntry = ''.obs;
  var DocNum = ''.obs;

  var LoginID = ''.obs;
  var DepartmentName = ''.obs;

  var attachmentList = <ImageAttachment>[].obs;

  final ImagePicker _picker = ImagePicker();
  var selectedTabIndex = 0.obs;

  var currentDate = "".obs;
  var currentTime = "".obs;

  final SignatureController customerSignatureController = SignatureController(
    penStrokeWidth: 3,
    penColor: const Color(0xFF000000),
    exportBackgroundColor: const Color(0xFFFFFFFF),
  );

  var customerSignatureFile = Rx<File?>(null);

  @override
  void onReady() {
    super.onReady();
    getDeliveryDetail();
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

    // deliverySignatureController.dispose();
    customerSignatureController.dispose();
    getDeliveryDetail();
    super.onClose();
  }

  Future<void> getDeliveryDetail() async {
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

      debugPrint("URL : JOB : " + url.toString());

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

          /// 🔹 OPTIONAL EXTRA FIELDS
          selectedDepartment.value = data['U_DStatus'] ?? '';
          expectedDate.value = data['U_DteIn'] != null
              ? data['U_DteIn'].toString().split(' ')[0]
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

  Future<void> captureImage() async {
    final XFile? photo = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 80,
    );

    if (photo != null) {
      final newImage = ImageAttachment(
        docEntry: int.tryParse(DocEntry.value),
        user: session.getULoginId(),
        stage: "P",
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
    } else if (Status.value == "I") {
      if (customerSignatureFile.value == null) {
        GlobalWidget.showWarning(
          title: "Alert",
          message: "Customer signature is required!",
        );
        return;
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
    List<Map<String, dynamic>> jcs11 = [];


    for (var e in attachmentList) {
      jcs11.add({
        "DocEntry": docEntry,
        "U_DStage": "Delivery",
        "U_User": LoginID.value,
        "U_DteTim": date,
        "U_Attach": getFileName(e.attachmentPath.toString()),
      });
    }

    if (customerSignatureFile != null && customerSignatureFile.value != null) {
      final signatureFile = customerSignatureFile.value;
      if (signatureFile != null && signatureFile.existsSync()) {
        jcs11.add({
          "DocEntry": docEntry,
          "U_DStage": "Delivery",
          "U_User": LoginID.value,
          "U_DteTim": date,
          "U_Attach": getFileName(signatureFile.path),
        });
      }
    }

    return {
      "Status": "C",
      "U_Status": "D",
      "U_DelDate": date + ' ' + time,
      "U_QRemarks": remarksContoller.text.toString(),
      "INS_JCS11Collection": jcs11,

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

    if (customerSignatureFile != null && customerSignatureFile.value != null) {
      final signatureFile = customerSignatureFile.value;
      if (signatureFile != null && signatureFile.existsSync()) {
        images.add(signatureFile.path);
      }
    }


    debugPrint("Images : " + images.toString());
    return images;
  }

  String getFileName(String path) {
    if (path.isEmpty) return '';
    return session.getViewUrl() + path.split('/').last;
  }

  Future<void> saveCustomerSignature() async {
    if (customerSignatureController.isEmpty) {
      Get.snackbar("Error", "Customer signature required");
      return;
    }

    final data = await customerSignatureController.toPngBytes();
    if (data == null) return;

    final dir = await getTemporaryDirectory();
    final file = File(
      '${dir.path}/customer_sign_${DateTime.now().millisecondsSinceEpoch}.png',
    );

    await file.writeAsBytes(data);
    customerSignatureFile.value = file;

    // Print the file path
    debugPrint('Customer Signature saved at: ${customerSignatureFile.value}');
    debugPrint('Customer Signature saved at: ${file.path}');
    print('Customer Signature saved at: ${file.path}');

    // Also print file size for verification
    final fileSize = await file.length();
    debugPrint('File size: $fileSize bytes');
    print('File size: $fileSize bytes');
  }

  /// Clear
  // void clearDeliverySignature() => deliverySignatureController.clear();
  void clearCustomerSignature() => customerSignatureController.clear();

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
}
