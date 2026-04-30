import 'dart:io';
import 'dart:typed_data';

class JobCardModel {
  final String docEntry;
  final String docNum;
  final String carMake;
  final String model;
  final String chasisNo;
  final String dealerName;
  final String status;
  final String date;
  final String carPlateNo;
  final String emirateId;

  JobCardModel({
    required this.docEntry,
    required this.docNum,
    required this.carMake,
    required this.model,
    required this.chasisNo,
    required this.dealerName,
    required this.status,
    required this.date,
    required this.carPlateNo,
    required this.emirateId,
  });
}

class PartItem {
  String barcode;
  String remark;
  int partsCount;
  String department;
  String departmentCode;
  Uint8List? imageBytes;
  String base64;
  String partName;
  String printCode;
  String printStatusCode;
  String imagepath;

  PartItem({
    required this.barcode,
    required this.remark,
    required this.partsCount,
    required this.department,
    required this.departmentCode,
    this.imageBytes,
    required this.base64,
    required this.partName,
    required this.printCode,
    required this.printStatusCode,
    required this.imagepath,
  });
}

class BomItem {
  int? docEntry;
  int? lineId;
  int? visOrder;
  String? object;
  int? logInst;

  String? itemCode;
  String? itemName;

  double? qty;
  double? consumedQty;
  double? extraQty;
  double? totalQty;

  String? whsCode;
  double? onHandQty;

  String? serialRequired;
  String? serialNumber;

  String? standartItem;

  BomItem({
    this.docEntry,
    this.lineId,
    this.visOrder,
    this.object,
    this.logInst,
    this.itemCode,
    this.itemName,
    this.qty,
    this.consumedQty,
    this.extraQty,
    this.totalQty,
    this.whsCode,
    this.onHandQty,
    this.serialRequired,
    this.serialNumber,
    this.standartItem,
  });

  factory BomItem.fromJson(Map<String, dynamic> json) {
    final consumed = _toDouble(json['ConsumedQty']) ?? 0.0;
    final extra = _toDouble(json['ExtraQty']) ?? 0.0;

    return BomItem(
      docEntry: json['DocEntry'],
      lineId: json['LineId'],
      visOrder: json['VisOrder'],
      object: json['Object'],
      logInst: json['LogInst'],

      itemCode: json['ItemCode'],
      itemName: json['ItemName'],

      qty: _toDouble(json['Qty']),
      consumedQty: consumed,
      extraQty: extra,

      totalQty: consumed + extra, // initial total

      whsCode: json['WhsCode'],
      onHandQty: _toDouble(json['OnHandQty']),

      serialRequired: json['SerialRequired'],
      serialNumber: json['SerialNumber'],

      standartItem: json['StandartItem'],
    );
  }

  static double? _toDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString());
  }

  /// dynamic getter if you want to always calculate total
  double get calculatedTotal => (consumedQty ?? 0) + (extraQty ?? 0);
}

class PartItemNew {
  final int? docEntry;
  final int? lineId;
  final int? visOrder;
  final String? object;

  final String? sNo;
  final String? partCode;
  final String? partName;
  final String? barcode;
  final String? remarks;

  final String? print;
  final int? partsCount;

  final String? dPrint;
  final String? department;
  final String? image;
  final String? standard;

  PartItemNew({
    this.docEntry,
    this.lineId,
    this.visOrder,
    this.object,
    this.sNo,
    this.partCode,
    this.partName,
    this.barcode,
    this.remarks,
    this.print,
    this.partsCount,
    this.dPrint,
    this.department,
    this.image,
    this.standard,
  });

  factory PartItemNew.fromJson(Map<String, dynamic> json) {
    return PartItemNew(
      docEntry: json['DocEntry'],
      lineId: json['LineId'],
      visOrder: json['VisOrder'],
      object: json['Object'],

      sNo: json['U_SNo'],
      partCode: json['U_PartCode'],
      partName: json['U_PartName'],
      barcode: json['U_BarCode'],
      remarks: json['U_Remarks'],

      print: json['U_Print'],
      partsCount: _toInt(json['U_NoOfPart']),

      dPrint: json['U_DPrint'],
      department: json['U_DPart'],
      image: json['U_ImgAttch'],
      standard: json['StandartItem'],
    );
  }

  static int? _toInt(dynamic value) {
    if (value == null) return null;
    return int.tryParse(value.toString());
  }
}

class ImageAttachment {
  int? docEntry;
  int? lineId;
  int? visOrder;
  String? object;
  String? stage;
  String? user;
  String? server;
  String? dateTime;
  String? attachmentPath;
  File? localFile;

  ImageAttachment({
    this.docEntry,
    this.lineId,
    this.visOrder,
    this.object = "OJCS",
    this.stage,
    this.user,
    this.server,
    this.dateTime,
    this.attachmentPath,
    this.localFile,
  });

  factory ImageAttachment.fromJson(Map<String, dynamic> json) {
    return ImageAttachment(
      docEntry: json['DocEntry'],
      lineId: json['LineId'],
      visOrder: json['VisOrder'],
      object: json['Object'],
      stage: json['U_DStage'],
      user: json['U_User'],
      server: json['Server'],
      dateTime: json['U_DteTim'],
      attachmentPath: json['U_Attach'],
    );
  }

  Map<String, dynamic> toJson() => {
    "DocEntry": docEntry,
    "LineId": lineId,
    "VisOrder": visOrder,
    "Object": object,
    "U_DStage": stage,
    "U_User": user,
    "Server": server,
    "U_DteTim": dateTime,
    "U_Attach": attachmentPath,
  };
}

class Tech {
  String? department;
  String? techCode;
  String? techName;

  bool assigned;

  Tech({
    this.department,
    this.techCode,
    this.techName,
    this.assigned = false, // default = N
  });

  factory Tech.fromJson(Map<String, dynamic> json) {
    return Tech(
      department: json['Department'],
      techCode: json['TechCode'],
      techName: json['TechName'],

      // ✅ Convert API "Y"/"N" → bool
      assigned: json['Assigned'] == 'Y',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "Department": department,
      "TechCode": techCode,
      "TechName": techName,
      "Assigned": assigned ? "Y" : "N",
    };
  }
}

class NewItem {
  String? itemName;
  String? itemCode;

  NewItem({
    this.itemName,
    this.itemCode,
  });

  factory NewItem.fromJson(Map<String, dynamic> json) {
    return NewItem(
      itemName: json['ItemName'],
      itemCode: json['ItemCode'],

    );
  }

  Map<String, dynamic> toJson() {
    return {
      "ItemName": itemName,
      "ItemCode": itemCode,
    };
  }
}

class Whs {
  String? whsName;
  String? whsCode;
  String? onhand; // <- keep string

  Whs({
    this.whsName,
    this.whsCode,
    this.onhand,
  });

  factory Whs.fromJson(Map<String, dynamic> json) {
    return Whs(
      whsName: json['WhsName'],
      whsCode: json['WhsCode'],
      onhand: json['OnHand']?.toString(),
    );
  }
}


// REPORTS

