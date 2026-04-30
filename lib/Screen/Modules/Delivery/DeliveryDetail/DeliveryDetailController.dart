import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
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
  var LoginID = ''.obs;
  var DepartmentName = ''.obs;

  var attachmentList = <ImageAttachment>[].obs;


  final ImagePicker _picker = ImagePicker();
  var selectedTabIndex = 0.obs;

  var currentDate = "".obs;
  var currentTime = "".obs;


  // final SignatureController deliverySignatureController = SignatureController(
  //   penStrokeWidth: 3,
  //   penColor: const Color(0xFF000000),
  //   exportBackgroundColor: const Color(0xFFFFFFFF),
  // );
  final SignatureController customerSignatureController = SignatureController(
    penStrokeWidth: 3,
    penColor: const Color(0xFF000000),
    exportBackgroundColor: const Color(0xFFFFFFFF),
  );

  /// Store files
  // var deliverySignatureFile = Rx<File?>(null);
  var customerSignatureFile = Rx<File?>(null);



  @override
  void onReady() {
    super.onReady();

    // getDismantlingDetail(); // ✅ SAFE place

    // if (Status.value == "A") {
    //   getTechnician();
    // } else if (Status.value == "I") {
    //   getBom();
    //   getParts();
    //   // getImages();
    // }
  }

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map;
    Status.value = args['status'] ?? '';
    DocEntry.value = args['docEntry'] ?? '';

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

    print("Status : ${Status.value}");
    print("DocEntry : ${DocEntry.value}");
    print("LoginID : ${LoginID.value}");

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

      print("URL : JOB : " + url.toString());

      final response = await http.get(url);

      if (response.statusCode == 200) {
        GlobalWidget.hideLoading();
        final jsonData = json.decode(response.body);

        if (jsonData['status'] == 1 && jsonData['result'] != null) {
          final data = jsonData['result'][0];

          /// 🔹 SET DATA TO CONTROLLERS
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
          print("Data Loaded Successfully");
        }
      } else {
        print("API Error: ${response.statusCode}");
      }
    } catch (e) {
      GlobalWidget.hideLoading();
      print("Exception: $e");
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

      print("New Image Added:");
      print("attachmentPath  : ${newImage.localFile?.path}");
      print("LineId: ${newImage.lineId}");
      print("Server: ${newImage.server}");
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
        "U_PStatus": "A",
        "U_PDteIn": date + ' ' + time,
        "U_PAccept": remarksContoller.text.toString(),
      };
    }



    return {};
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

    print("Images : " + images.toString());
    return images;
  }

  String getFileName(String path) {
    if (path.isEmpty) return '';
    return path.split('/').last;
  }

  // Future<void> saveDeliverySignature() async {
  //   if (deliverySignatureController.isEmpty) {
  //     Get.snackbar("Error", "Delivery person signature required");
  //     return;
  //   }
  //
  //   final data = await deliverySignatureController.toPngBytes();
  //   if (data == null) return;
  //
  //   final dir = await getTemporaryDirectory();
  //   final file = File('${dir.path}/delivery_sign_${DateTime.now().millisecondsSinceEpoch}.png');
  //
  //   await file.writeAsBytes(data);
  //   deliverySignatureFile.value = file;
  // }

  /// Save Customer Signature
  Future<void> saveCustomerSignature() async {
    if (customerSignatureController.isEmpty) {
      Get.snackbar("Error", "Customer signature required");
      return;
    }

    final data = await customerSignatureController.toPngBytes();
    if (data == null) return;

    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/customer_sign_${DateTime.now().millisecondsSinceEpoch}.png');

    await file.writeAsBytes(data);
    customerSignatureFile.value = file;
  }

  /// Clear
  // void clearDeliverySignature() => deliverySignatureController.clear();
  void clearCustomerSignature() => customerSignatureController.clear();


}
