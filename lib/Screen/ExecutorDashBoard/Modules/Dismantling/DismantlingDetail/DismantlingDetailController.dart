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

import '../../../../../GlobalWidget/GlobalClass.dart';

class DismantlingDetailController extends GetxController {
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
  final TextEditingController trolleyContoller = TextEditingController();

  final session = SessionManager.instance;

  var expectedDate = "Select Date".obs;
  var selectedDepartment = ''.obs;
  var departmentCode = ''.obs;
  var selectedPrintType = ''.obs;
  var selectedPrintCode = ''.obs;
  var selectedPrintStatus = ''.obs;
  var selectedPrintStatusCode = ''.obs;

  var Status = ''.obs;
  var Process = ''.obs;
  var DocEntry = ''.obs;
  var DocNum = ''.obs;

  var LoginID = ''.obs;
  var DepartmentName = ''.obs;

  final RxList<Uint8List> imageList = RxList<Uint8List>();
  final RxList<PartItem> partList = RxList<PartItem>();

  var techList = <Tech>[].obs;

  RxInt mainSequence = 1.obs;
  RxInt subSequence = 1.obs;

  final ImagePicker _picker = ImagePicker();

  final TextEditingController partNameController = TextEditingController();
  final TextEditingController remarkController = TextEditingController();
  final TextEditingController noOfPartsController = TextEditingController();
  Uint8List? currentImageBytes;

  final List<String> departments = [
    "Select Department",
    "Painting",
    "Leather",
    "HydroDipping",
    "ReFitting",
    "Quality",
  ];
  final List<String> departmentCodes = ["", "D", "P", "L", "H", "R", "Q"];

  final List<String> printTypes = ["Select Print", "Single", "Multiple"];
  final List<String> printTypeCodes = ["", "S", "M"];

  final List<String> printStatuses = ["Select Print", "Yes", "No"];
  final List<String> printStatusCodes = ["", "Y", "N"];

  var currentDate = "".obs;
  var currentTime = "".obs;

  @override
  void onReady() {
    super.onReady();

    getDismantlingDetail(); // ✅ SAFE place
    getTechnician();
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

    print("Status : ${Status.value} ");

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
    remarkController.dispose();
    noOfPartsController.dispose();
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

  Future<void> getTechnician() async {
    try {
      GlobalWidget.showLoading(message: "Loading Details...");

      final param = {
        "FormID": 15,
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

          /// 🔹 OPTIONAL EXTRA FIELDS
          selectedDepartment.value = data['U_DStatus'] ?? '';
          expectedDate.value = data['U_DComDate'] != null
              ? data['U_DComDate'].toString().split(' ')[0]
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

  Future<void> pickImages() async {
    final List<XFile>? pickedFiles = await _picker.pickMultiImage();
    if (pickedFiles != null) {
      for (var file in pickedFiles) {
        final bytes = await file.readAsBytes();
        addImage(bytes);
      }
    }
  }

  Future<void> pickCameraImage() async {
    final XFile? pickedFile = await _picker.pickImage(
      source: ImageSource.camera,
    );
    if (pickedFile != null) {
      final bytes = await pickedFile.readAsBytes();
      addImage(bytes);
    }
  }

  void addImage(Uint8List bytes) {
    imageList.add(bytes);
  }

  void deleteImage(int index) {
    if (index >= 0 && index < imageList.length) {
      imageList.removeAt(index);
      if (index < partList.length) partList.removeAt(index);
    }
  }
 
  void addPart({
    required String partName,
    required String remark,
    required int noOfParts,
    Uint8List? imageBytes,
    required String department,
    required String departmentCode,
    required String printCode,
    required String printStatusCode,
    required String imagepath,
  }) {
    // ✅ Get values
    String chassisNo = chassisController.text.isEmpty
        ? "0000"
        : chassisController.text;

    String docEntry = DocEntry.value.isEmpty ? "0000000" : DocEntry.value;

    // ✅ Extract last 4 digits of chassis
    String last4Digits = chassisNo.length >= 4
        ? chassisNo.substring(chassisNo.length - 4)
        : chassisNo.padLeft(4, '0');

    // ✅ Sequence (001, 002, ...)
    String seq = mainSequence.value.toString().padLeft(3, '0');

    // ✅ Final Barcode
    String barcode = '$docEntry-$last4Digits-$seq';

    // ✅ Increment sequence
    mainSequence.value++;

    // ✅ Image conversion
    String base64Str = imageBytes != null ? base64Encode(imageBytes) : '';

    // ✅ Create Part Object
    PartItem part = PartItem(
      barcode: barcode,
      remark: remark,
      partsCount: noOfParts,
      department: department,
      departmentCode: departmentCode,
      imageBytes: imageBytes,
      base64: base64Str,
      partName: partName,
      // printCode: printCode,
      // printStatusCode: printStatusCode,
      printCode: "",
      printStatusCode: "",
      imagepath: imagepath,
    );

    // ✅ Store image separately if needed
    if (imageBytes != null) {
      addImage(imageBytes);
    }

    // ✅ Add to list
    partList.add(part);
  }

  void deletePart(int index) {
    if (index >= 0 && index < partList.length) {
      partList.removeAt(index);
      if (index < imageList.length) {
        imageList.removeAt(index);
      }
    }
  }

  void resetDialogFields() {
    partNameController.clear();
    remarkController.clear();
    noOfPartsController.clear();
    currentImageBytes = null;
    selectedDepartment.value = '';
    departmentCode.value = '';
    selectedPrintType.value = '';
    selectedPrintCode.value = '';
    selectedPrintStatus.value = '';
    selectedPrintStatusCode.value = '';
  }

  void showAddPartDialog(BuildContext context) {
    resetDialogFields();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _AddPartBottomSheet(controller: this),
    );
  }

  void SaveValidation() {
    if (remarksContoller.text.isEmpty) {
      GlobalWidget.showWarning(
        title: "Validation",
        message: "Please Enter Remaarks ! ",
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
      if (trolleyContoller.text.isEmpty) {
        GlobalWidget.showWarning(
          title: "Alert",
          message: "Please Enter Trolley Number !",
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
    required String status,
    required int docEntry,
  }) {
    final now = DateTime.now();
    final date = now.toString().split(' ')[0];
    final time = now.toString().split(' ')[1].substring(0, 8);

    if (status == 'O') {
      return {
        "U_DStatus": "A",
        "U_NDteIn": date + ' ' + time,
        "U_DComDate": formatForSapB1(expectedDate.value),
        "U_DAccept": remarksContoller.text.toString(),
      };
    }

    if (status == 'A') {
      int lineId12 = 1;

      List<Map<String, dynamic>> jcs12 = [];

      for (var e in techList) {
        // ✅ Only include checked items
        if (e.assigned) {
          jcs12.add({
            "DocEntry": docEntry,
            "LineId": lineId12,
            "U_TStage": "D",
            "U_Tech": e.techName,
          });

          lineId12++;
        }
      }

      return {
        "U_DStatus": "I",
        "U_NDteOut": date + ' ' + time,
        "U_DStart": remarksContoller.text.toString(),
        "INS_JCS12Collection": jcs12,
      };
    }

    if (status == 'I') {
      int lineId1 = 1;
      int lineId3 = 1;
      int lineId5 = 1;
      int lineId7 = 1;
      int lineId8 = 1;
      int lineId11 = 1;

      /// 🔹 JCS1
      List<Map<String, dynamic>> jcs1 = [];
      for (var e in partList) {
        jcs1.add({
          "DocEntry": docEntry,
          "LineId": lineId1,
          "U_SNo": lineId1,
          "U_DPrint": e.printCode,
          "U_Print": e.printStatusCode,
          "U_PartCode": e.barcode,
          "U_PartName": e.partName,
          "U_DPart": e.department,
          "U_ImgAttch": getFileName(e.imagepath),
          "U_BarCode": e.barcode,
          "U_Remarks": e.remark,
          "U_NoOfPart": e.partsCount,
        });
        lineId1++;
      }

      /// 🔹 JCS3 (PAINT)
      List<Map<String, dynamic>> jcs3 = [];
      for (var e in partList) {
        if (e.departmentCode == "P") {
          jcs3.add({
            "DocEntry": docEntry,
            "LineId": lineId3,
            "U_PartCode": e.barcode,
            "U_PartName": e.partName,
            "U_PRemarks": e.remark,
            "U_PBarCode": e.barcode,
            "U_PNoOfPrt": e.partsCount,
          });
          lineId3++;
        }
      }

      /// 🔹 JCS5 (LEATHER)
      List<Map<String, dynamic>> jcs5 = [];
      for (var e in partList) {
        if (e.departmentCode == "L") {
          jcs5.add({
            "DocEntry": docEntry,
            "LineId": lineId5,
            "U_LPrtCode": e.barcode,
            "U_LPrtName": e.partName,
            "U_LRemarks": e.remark,
            "U_LBarCode": e.barcode,
            "U_LNoOfPrt": e.partsCount,
          });
          lineId5++;
        }
      }

      /// 🔹 JCS7 (HYDRO)
      List<Map<String, dynamic>> jcs7 = [];
      for (var e in partList) {
        if (e.departmentCode == "H") {
          jcs7.add({
            "DocEntry": docEntry,
            "LineId": lineId7,
            "U_YPrtCode": e.barcode,
            "U_YPrtName": e.partName,
            "U_HRemarks": e.remark,
            "U_HBarCode": e.barcode,
            "U_HNoOfPrt": e.partsCount,
          });
          lineId7++;
        }
      }

      /// 🔹 JCS8 (REFITTING)
      List<Map<String, dynamic>> jcs8 = [];
      for (var e in partList) {
        jcs8.add({
          "DocEntry": docEntry,
          "LineId": lineId8,
          // "U_SNo": lineId8,
          "U_DPrint": e.printCode,
          "U_DPart": e.department,
          "U_NoOfPart": e.partsCount,
          "U_Print": e.printStatusCode,
          "U_ImgAttch": getFileName(e.imagepath),
          "U_BarCode": e.barcode,
          "U_Remarks": e.remark,
        });
        lineId8++;
      }

      /// 🔹 JCS11 (DELIVERY)
      List<Map<String, dynamic>> jcs11 = [];
      for (var e in partList) {
        jcs11.add({
          "DocEntry": docEntry,
          "LineId": lineId11,
          "U_DStage": "Dismantling",
          "U_User": LoginID.value,
          "U_DteTim": date,
          "U_Attach": getFileName(e.imagepath),
        });
        lineId11++;
      }

      return {
        "U_DStatus": "C",
        "U_ComDate": date + ' ' + time,
        "U_DComRek": remarksContoller.text.toString(),
        "U_TrolNo": trolleyContoller.text.toString(),
        "INS_JCS1Collection": jcs1,
        "INS_JCS3Collection": jcs3,
        "INS_JCS5Collection": jcs5,
        "INS_JCS7Collection": jcs7,
        "INS_JCS8Collection": jcs8,
        "INS_JCS11Collection": jcs11,
      };
    }

    return {};
  }

  List<String> getAllImages() {
    List<String> images = [];

    for (var e in partList) {
      if (e.imagepath != null && e.imagepath.isNotEmpty) {
        images.add(e.imagepath);
      }
    }
    return images;
  }

  String getFileName(String path) {
    if (path.isEmpty) return '';
    return session.getViewUrl() + path.split('/').last;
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

  void toggleAssigned(int index, bool value) {
    techList[index].assigned = value;
    techList.refresh(); // 🔥 IMPORTANT
  }

  void selectAll(bool value) {
    for (var tech in techList) {
      tech.assigned = value;
    }
    techList.refresh();
  }
}

class _AddPartBottomSheet extends StatefulWidget {
  final DismantlingDetailController controller;
  const _AddPartBottomSheet({required this.controller});

  @override
  State<_AddPartBottomSheet> createState() => _AddPartBottomSheetState();
}

class _AddPartBottomSheetState extends State<_AddPartBottomSheet> {
  final ImagePicker _picker = ImagePicker();
  String? _imagePath;

  static const Color _primaryTeal = Color(0xFF2AAEB3);
  static const Color _navyDark = Color(0xFF1E293B);

  @override
  Widget build(BuildContext context) {
    final isDark = Get.isDarkMode;

    return Container(
      height: MediaQuery.of(context).size.height * 0.88,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF111827) : const Color(0xFFF8FAFC),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(35)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Column(
        children: [
          // 1. Sleek Handle Bar
          Container(
            margin: const EdgeInsets.only(top: 15, bottom: 5),
            width: 50,
            height: 5,
            decoration: BoxDecoration(
              color: isDark ? Colors.white12 : Colors.black12,
              borderRadius: BorderRadius.circular(10),
            ),
          ),

          // 2. Modern Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 15),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _primaryTeal.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.settings_input_component_rounded,
                    color: _primaryTeal,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 15),
                Text(
                  "Part Details",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: isDark ? Colors.white : _navyDark,
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: CircleAvatar(
                    backgroundColor: isDark
                        ? Colors.white10
                        : Colors.black.withOpacity(0.05),
                    child: Icon(
                      Icons.close_rounded,
                      size: 20,
                      color: isDark ? Colors.white : _navyDark,
                    ),
                  ),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 25),
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 3. Premium Image Preview Section
                  const SizedBox(height: 10),
                  _buildSectionLabel("EVIDENCE PHOTO"),
                  GestureDetector(
                    onTap: () => _showImageSourceDialog(),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      height: 180,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: isDark
                            ? Colors.white.withOpacity(0.02)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: isDark ? Colors.white10 : Colors.grey[300]!,
                          width: 2,
                        ),
                        boxShadow: [
                          if (!isDark)
                            BoxShadow(
                              color: Colors.black.withOpacity(0.03),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                        ],
                      ),
                      child: widget.controller.currentImageBytes != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(22),
                              child: Image.memory(
                                widget.controller.currentImageBytes!,
                                fit: BoxFit.cover,
                              ),
                            )
                          : Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: _primaryTeal.withOpacity(0.1),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.add_a_photo_rounded,
                                    size: 30,
                                    color: _primaryTeal,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  "Capture or Upload Image",
                                  style: GoogleFonts.plusJakartaSans(
                                    color: Colors.grey[500],
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),

                  const SizedBox(height: 25),
                  _buildSectionLabel("PRIMARY INFORMATION"),

                  // Part Name Field
                  _buildModernTextField(
                    controller: widget.controller.partNameController,
                    label: "Part Name",
                    hint: "e.g. Front Bumper",
                    icon: Icons.precision_manufacturing_outlined,
                    isDark: isDark,
                  ),
                  const SizedBox(height: 15),

                  // Qty Field
                  _buildModernTextField(
                    controller: widget.controller.noOfPartsController,
                    label: "Number of Parts",
                    hint: "1",
                    icon: Icons.numbers_rounded,
                    isDark: isDark,
                    keyboardType: TextInputType.number,
                  ),

                  const SizedBox(height: 15),
                  _buildModernTextField(
                    controller: widget.controller.remarkController,
                    label: "Remark",
                    hint: "Internal notes...",
                    icon: Icons.notes_rounded,
                    isDark: isDark,
                    maxLines: 2,
                  ),

                  const SizedBox(height: 50),

                  _buildSectionLabel("LOGISTICS & STATUS"),

                  const SizedBox(height: 25),

                  _buildDropdown(
                    value: widget.controller.selectedDepartment.value.isEmpty
                        ? null
                        : widget.controller.selectedDepartment.value,
                    items: widget.controller.departments,
                    hint: "Select Department",
                    label: "Department",
                    icon: Icons.lan_outlined,
                    onChanged: (value) {
                      if (value != null) {
                        int index = widget.controller.departments.indexOf(
                          value,
                        );
                        widget.controller.selectedDepartment.value = value;
                        widget.controller.departmentCode.value =
                            widget.controller.departmentCodes[index];
                      }
                    },
                  ),

                  // const SizedBox(height: 15),
                  //
                  // _buildDropdown(
                  //   value: widget.controller.selectedPrintType.value.isEmpty
                  //       ? null
                  //       : widget.controller.selectedPrintType.value,
                  //   items: widget.controller.printTypes,
                  //   hint: "Select Print Type",
                  //   label: "Print Type",
                  //   icon: Icons.print_outlined,
                  //   onChanged: (value) {
                  //     if (value != null) {
                  //       int index = widget.controller.printTypes.indexOf(value);
                  //       widget.controller.selectedPrintType.value = value;
                  //       widget.controller.selectedPrintCode.value =
                  //           widget.controller.printTypeCodes[index];
                  //     }
                  //   },
                  // ),
                  // const SizedBox(height: 15),
                  //
                  // _buildDropdown(
                  //   value: widget.controller.selectedPrintStatus.value.isEmpty
                  //       ? null
                  //       : widget.controller.selectedPrintStatus.value,
                  //   items: widget.controller.printStatuses,
                  //   hint: "Select Print Status",
                  //   label: "Print Status",
                  //   icon: Icons.fact_check_outlined,
                  //   onChanged: (value) {
                  //     if (value != null) {
                  //       int index = widget.controller.printStatuses.indexOf(
                  //         value,
                  //       );
                  //       widget.controller.selectedPrintStatus.value = value;
                  //       widget.controller.selectedPrintStatusCode.value =
                  //           widget.controller.printStatusCodes[index];
                  //     }
                  //   },
                  // ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),

          Container(
            padding: const EdgeInsets.fromLTRB(25, 20, 25, 35),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF111827) : Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      side: BorderSide(color: Colors.grey[300]!),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Text(
                      "Cancel",
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[600],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  flex: 2,
                  child: Container(
                    decoration: BoxDecoration(
                      boxShadow: [
                        BoxShadow(
                          color: _primaryTeal.withOpacity(0.3),
                          blurRadius: 12,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: ElevatedButton(
                      onPressed: () {
                        if (widget.controller.currentImageBytes == null) {
                          GlobalWidget.showWarning(
                            title: "Photo Required",
                            message:
                                "Please capture or upload an evidence photo.",
                          );
                          return;
                        }

                        if (widget.controller.partNameController.text.isEmpty) {
                          GlobalWidget.showWarning(
                            title: "Required",
                            message: "Please enter part name",
                          );
                          return;
                        }

                        if (widget
                            .controller
                            .noOfPartsController
                            .text
                            .isEmpty) {
                          GlobalWidget.showWarning(
                            title: "Required",
                            message: "Please enter No Of Parts",
                          );
                          return;
                        }

                        if (widget.controller.remarkController.text.isEmpty) {
                          GlobalWidget.showWarning(
                            title: "Required",
                            message: "Please enter Remarks",
                          );
                          return;
                        }

                        if (widget
                            .controller
                            .selectedDepartment
                            .value
                            .isEmpty) {
                          GlobalWidget.showWarning(
                            title: "Required",
                            message: "Please Select Department",
                          );
                          return;
                        }

                        // if (widget.controller.selectedPrintType.value.isEmpty) {
                        //   GlobalWidget.showWarning(
                        //     title: "Required",
                        //     message: "Please Select PrintType",
                        //   );
                        //   return;
                        // }

                        // if (widget
                        //     .controller
                        //     .selectedPrintStatus
                        //     .value
                        //     .isEmpty) {
                        //   GlobalWidget.showWarning(
                        //     title: "Required",
                        //     message: "Please Select Print Status",
                        //   );
                        //   return;
                        // }

                        if (_imagePath != null) {
                          Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(
                              "File: ${_imagePath!.split('/').last}",
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 10,
                                color: Colors.grey[500],
                              ),
                            ),
                          );
                        }

                        widget.controller.addPart(
                          partName: widget.controller.partNameController.text,
                          remark: widget.controller.remarkController.text,
                          noOfParts:
                              int.tryParse(
                                widget.controller.noOfPartsController.text,
                              ) ??
                              1,
                          imageBytes: widget.controller.currentImageBytes,
                          department:
                              widget.controller.selectedDepartment.value,
                          departmentCode:
                              widget.controller.departmentCode.value,
                          printCode: widget.controller.selectedPrintCode.value,
                          printStatusCode:
                              widget.controller.selectedPrintStatusCode.value,
                          imagepath: _imagePath ?? "",
                        );
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primaryTeal,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        "Add Parts",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 10),
      child: Text(
        text,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: _primaryTeal,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildModernTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    required bool isDark,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      style: GoogleFonts.plusJakartaSans(
        color: isDark ? Colors.white : _navyDark,
        fontWeight: FontWeight.w600,
      ),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        hintStyle: GoogleFonts.plusJakartaSans(
          color: Colors.grey[400],
          fontSize: 13,
        ),
        labelStyle: GoogleFonts.plusJakartaSans(
          color: Colors.grey[500],
          fontWeight: FontWeight.w500,
        ),
        prefixIcon: Icon(icon, color: _primaryTeal, size: 20),
        filled: true,
        fillColor: isDark ? Colors.white.withOpacity(0.03) : Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 16,
        ),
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
    );
  }

  Widget _buildDropdown({
    required String? value,
    required List<String> items,
    required String hint,
    required String label,
    required IconData icon,
    required Function(String?) onChanged,
  }) {
    final isDark = Get.isDarkMode;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Floating-style label above the field for better readability
        Padding(
          padding: const EdgeInsets.only(left: 8, bottom: 8),
          child: Text(
            label.toUpperCase(),
            style: GoogleFonts.plusJakartaSans(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
              color: _primaryTeal.withOpacity(0.8),
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              if (!isDark)
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
            ],
          ),
          child: DropdownButtonFormField<String>(
            value: value,
            isExpanded: true, // Prevents text overflow
            icon: Icon(
              Icons.unfold_more_rounded,
              color: _primaryTeal.withOpacity(0.5),
              size: 20,
            ),
            alignment: Alignment.centerLeft,
            // Premium Popup Styling
            dropdownColor: isDark ? const Color(0xFF1E293B) : Colors.white,
            borderRadius: BorderRadius.circular(20),
            elevation: 16,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : _navyDark,
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: GoogleFonts.plusJakartaSans(
                fontSize: 14,
                color: Colors.grey[400],
              ),
              prefixIcon: Container(
                margin: const EdgeInsets.all(12),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: _primaryTeal.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: _primaryTeal, size: 18),
              ),
              filled: true,
              fillColor: isDark ? Colors.white.withOpacity(0.04) : Colors.white,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 18,
              ),
              // Default State
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide(
                  color: isDark
                      ? Colors.white.withOpacity(0.08)
                      : Colors.grey[200]!,
                  width: 1,
                ),
              ),
              // Focused State
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: const BorderSide(color: _primaryTeal, width: 1.5),
              ),
            ),
            items: items.map((String item) {
              return DropdownMenuItem<String>(
                value: item,
                child: Text(
                  item,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: isDark ? Colors.white : _navyDark,
                  ),
                ),
              );
            }).toList(),
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(25),
        decoration: BoxDecoration(
          color: Get.isDarkMode ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Select Source",
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _sourceOption(
                  Icons.camera_alt_rounded,
                  "Camera",
                  ImageSource.camera,
                ),
                // _sourceOption(
                //   Icons.photo_library_rounded,
                //   "Gallery",
                //   ImageSource.gallery,
                // ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _sourceOption(IconData icon, String label, ImageSource source) {
    return InkWell(
      onTap: () async {
        Navigator.pop(context);
        final XFile? pickedFile = await _picker.pickImage(source: source);
        if (pickedFile != null) {
          final bytes = await pickedFile.readAsBytes();
          setState(() {
            widget.controller.currentImageBytes = bytes;
            _imagePath = pickedFile.path;
          });
        }
      },
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: _primaryTeal.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(icon, color: _primaryTeal, size: 30),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
