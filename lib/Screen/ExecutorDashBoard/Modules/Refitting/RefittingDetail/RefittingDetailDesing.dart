import 'dart:typed_data'; // Add this import
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:vtx_new/GlobalWidget/GlobalWidget.dart';
import 'package:vtx_new/Model/Model.dart';

import 'RefittingDetailController.dart';

class RefittingDetailDesing extends StatefulWidget {
  const RefittingDetailDesing({super.key});

  @override
  State<RefittingDetailDesing> createState() => _RefittingDetailDesing();
}

class _RefittingDetailDesing extends State<RefittingDetailDesing> {
  final RefittingDetailController controller = Get.put(
    RefittingDetailController(),
  );

  static const Color _primaryTeal = Color(0xFF2AAEB3);
  static const Color _navyDark = Color(0xFF1E293B);

  @override
  Widget build(BuildContext context) {
    final isDark = Get.isDarkMode;

    // Theme-based background colors
    final bgColor = isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9);
    final cardColor = isDark ? const Color(0xFF1E293B) : Colors.white;

    return Obx(
      () => Scaffold(
        backgroundColor: bgColor,
        body: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            _buildSliverAppBar(isDark),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 25, 20, 120),
                child: Column(
                  children: [
                    // Wrap your section so it listens for changes
                    GetBuilder<RefittingDetailController>(
                      builder: (controller) {
                        return _buildGlassSection(
                          context: context,
                          title: "Job Context",
                          icon: Icons.assignment_outlined,
                          isDark: isDark,
                          children: [
                            _buildDetailRow("Type", controller.jobType.text, isDark),
                            const SizedBox(height: 20),
                            _buildDetailRow(
                              "Dealer",
                              controller.dealerName.text,
                              isDark,
                            ),
                            const SizedBox(height: 20),
                            _buildDetailRow(
                              "Manager",
                              controller.branchManagerName.text,
                              isDark,
                            ),
                            const SizedBox(height: 20),
                            _buildDetailRow(
                              "Branch",
                              controller.branchName.text,
                              isDark,
                            ),
                            const SizedBox(height: 20),
                            _buildDetailRow(
                              "RM",
                              controller.rmName.text,
                              isDark,
                            ),
                          ],
                        );
                      },
                    ),

                    const SizedBox(height: 20),

                    GetBuilder<RefittingDetailController>(
                      builder: (controller) {
                        return _buildGlassSection(
                          context: context,
                          title: "Vehicle & Customer",
                          icon: Icons.directions_car_filled_outlined,
                          isDark: isDark,
                          children: [
                            // --- Section 1: Customer Profile ---
                            _buildSectionHeader(
                              "Customer Information",
                              Icons.person_search_rounded,
                              isDark,
                            ),
                            _buildInfoTile(
                              label: "Customer Name",
                              value: controller.cusNameController.text,
                              icon: Icons.person_outline,
                              isDark: isDark,
                            ),
                            const SizedBox(height: 15),
                            _buildInfoTile(
                              label: "Contact",
                              value: controller.cusNoController.text,
                              icon: Icons.phone_outlined,
                              isDark: isDark,
                            ),

                            const SizedBox(height: 15),
                            _buildInfoTile(
                              label: "Reference Number",
                              value: controller.cusRefNoController.text,
                              icon: Icons.receipt_long_rounded,
                              isDark: isDark,
                            ),

                            const SizedBox(height: 24),

                            // --- Section 2: Vehicle Specs ---
                            _buildSectionHeader(
                              "Vehicle Details",
                              Icons.minor_crash_rounded,
                              isDark,
                            ),
                            const SizedBox(height: 15),
                            _buildInfoTile(
                              label: "Make",
                              value: controller.carMake.text,
                              icon: Icons.branding_watermark_outlined,
                              isDark: isDark,
                            ),
                            const SizedBox(height: 15),
                            _buildInfoTile(
                              label: "Model",
                              value: controller.carModel.text,
                              icon: Icons.model_training_outlined,
                              isDark: isDark,
                            ),
                            const SizedBox(height: 15),
                            _buildInfoTile(
                              label: "Plate Code",
                              value: controller.plateCodeController.text,
                              icon: Icons.tag,
                              isDark: isDark,
                            ),
                            const SizedBox(height: 15),
                            _buildInfoTile(
                              label: "Plate Num",
                              value: controller.plateNumController.text,
                              icon: Icons.numbers,
                              isDark: isDark,
                            ),
                            const SizedBox(height: 15),
                            _buildInfoTile(
                              label: "Chassis Number",
                              value: controller.chassisController.text,
                              icon: Icons.fingerprint_rounded,
                              isDark: isDark,
                              isHighlight:
                                  true, // Special styling for important IDs
                            ),

                            const SizedBox(height: 15),
                            _buildInfoTile(
                              label: "Mileage (KM)",
                              value: controller.mileageController.text,
                              icon: Icons.speed,
                              isDark: isDark,
                            ),
                            const SizedBox(height: 15),
                            _buildInfoTile(
                              label: "VSB",
                              value: controller.vsbController.text,
                              icon: Icons.verified_user_outlined,
                              isDark: isDark,
                            ),
                          ],
                        );
                      },
                    ),

                    const SizedBox(height: 20),
                    // 4. Execution Details
                    _buildGlassSection(
                      context: context,
                      title: "Execution",
                      icon: Icons.build_circle_outlined,
                      isDark: isDark,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _buildInfoBox(
                                "Date In",
                                controller.currentDate.value, // ✅ current date
                                isDark,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildInfoBox(
                                "Time In",
                                controller.currentTime.value, // ✅ current time
                                isDark,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 15),
                        _buildClickableTile(
                        context,
                        "Expected Completion",
                        controller.expectedDate,
                        isDark,
                        isEditable: controller.Status.value == 'O',
                      ),

                        const SizedBox(height: 15),

                        GlobalWidget.buildEditableInfoTile(
                          label: "Remarks *",
                          controller: controller.remarksContoller,
                          icon: Icons.edit_note,
                          isDark: isDark,
                          keyboardType: TextInputType.multiline,
                          textInputAction: TextInputAction.newline,
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Obx(() {
                      if (controller.Status.value == 'A') {
                        return _buildTechTable(isDark);
                      }
                      return const SizedBox(); // hide UI
                    }),
                    const SizedBox(height: 20),

                    Obx(() {
                      if (controller.Status.value == 'I') {
                        return buildToggleAndTable(context);
                      }
                      return const SizedBox(); // hide UI
                    }),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
        floatingActionButton: controller.selectedTabIndex.value == 1
            ? Padding(
                padding: const EdgeInsets.only(bottom: 100.0, right: 8.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    // --- Premium Pill Toggle ---
                    Obx(
                      () => GestureDetector(
                        onTap: () => controller.isBomVerified.toggle(),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          height: 40,
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          decoration: BoxDecoration(
                            color: controller.isBomVerified.value
                                ? const Color(0xFF008080)
                                : Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(25),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Logic to swap text and circle based on state
                              if (!controller.isBomVerified.value) ...[
                                const Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 10),
                                  child: Text(
                                    "BOM",
                                    style: TextStyle(
                                      color: Colors.black54,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                              Container(
                                width: 32,
                                height: 32,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white,
                                ),
                                child: Icon(
                                  controller.isBomVerified.value
                                      ? Icons.check_rounded
                                      : Icons.close_rounded,
                                  size: 20,
                                  color: controller.isBomVerified.value
                                      ? const Color(0xFF008080)
                                      : Colors.grey,
                                ),
                              ),
                              if (controller.isBomVerified.value) ...[
                                const Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 10),
                                  child: Text(
                                    "VERIFIED",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // --- Primary Action Button ---
                    Container(
                      height: 64,
                      width: 64,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF00C9C9), Color(0xFF004D40)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF008080).withOpacity(0.4),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () => controller.showAddPartDialog(context),
                          child: const Icon(
                            Icons.add_rounded,
                            color: Colors.white,
                            size:
                                36, // Slightly larger for better "Add" presence
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              )
            : null,

        floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
        bottomSheet: _buildBottomActions(context, isDark),
      ),
    );
  }

  Widget buildToggleAndTable(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        /// --- 1. THE 3-WAY TAB SWITCHER ---
        Obx(
          () => Container(
            margin: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: isDark ? Colors.white10 : Colors.grey[200],
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                _buildTabButton(
                  "Parts",
                  controller.selectedTabIndex.value == 0,
                  () => controller.selectedTabIndex.value = 0,
                  isDark,
                  Icons.inventory_2_outlined,
                ),
                // _buildTabButton(
                //   "BOM",
                //   controller.selectedTabIndex.value == 1,
                //       () => controller.selectedTabIndex.value = 1,
                //   isDark,
                //   Icons.list_alt_rounded,
                // ),
                _buildTabButton(
                  "Images",
                  controller.selectedTabIndex.value == 2,
                  () => controller.selectedTabIndex.value = 2,
                  isDark,
                  Icons.camera_enhance_outlined,
                ),
              ],
            ),
          ),
        ),

        /// --- 2. THE DYNAMIC CONTENT AREA ---
        Obx(() {
          final index = controller.selectedTabIndex.value;

          switch (index) {
            case 0: // PARTS TAB
              return controller.partList.isEmpty
                  ? _buildEmptyState("No parts found!")
                  : _buildPartsTable(isDark);
            case 1: // BOM TAB
              return controller.bomList.isEmpty
                  ? _buildEmptyState("No BOM items found!")
                  : _buildBomTable(isDark);
            case 2: // IMAGES TAB
              return _buildImageGrid(isDark);
            default:
              return const SizedBox();
          }
        }),
      ],
    );
  }

  Widget _buildTabButton(
    String label,
    bool isActive,
    VoidCallback onTap,
    bool isDark,
    IconData icon, // 5th argument
  ) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isActive
                ? (isDark ? Colors.blueGrey[800] : Colors.white)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(15),
            boxShadow: isActive
                ? [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : [],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: isActive ? Colors.blue : Colors.grey[500],
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  color: isActive ? Colors.blue : Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImageGrid(bool isDark) {
    return Obx(() {
      final filteredList = controller.attachmentList
          .where((img) => img.server == "0") // ✅ filter here
          .toList();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
            child: Text(
              "Inspection Photos",
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w800,
                fontSize: 14,
                color: isDark ? Colors.white70 : Colors.black87,
                letterSpacing: 0.5,
              ),
            ),
          ),

          // Capture Area
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: GestureDetector(
              onTap: () => controller.captureImage(),
              child: Container(
                height: 100,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(isDark ? 0.05 : 0.02),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.blue.withOpacity(0.3),
                    width: 1.5,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.add_a_photo_rounded,
                        color: Colors.blue,
                        size: 24,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Tap to launch camera",
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: Colors.blue,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Grid
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 0.85,
            ),
            itemCount: filteredList.length,
            itemBuilder: (context, index) {
              final img = filteredList[index];

              return _buildImageCard(img, index, isDark, controller);
            },
          ),

          const SizedBox(height: 30),
        ],
      );
    });
  }

  Widget _buildImageCard(
    ImageAttachment img,
    int index,
    bool isDark,
    RefittingDetailController controller,
  ) {
    return Container(
      key: ValueKey(img.lineId), // ✅ IMPORTANT
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[900] : Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.3 : 0.05),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          /// IMAGE AREA
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(24),
                  ),
                  child: img.localFile != null
                      ? Image.file(img.localFile!, fit: BoxFit.cover)
                      : Container(color: Colors.grey[300]),
                ),

                /// ❌ DELETE BUTTON
                Positioned(
                  top: 10,
                  right: 10,
                  child: GestureDetector(
                    onTap: () {
                      controller.removeAttachmentByItem(img); // ✅ FIXED
                    },
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.8),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.delete_sweep_rounded,
                        size: 16,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          /// FOOTER
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Image #${index + 1}",
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      "Inspection",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 10,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
                const Icon(Icons.check_circle, color: Colors.green, size: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBomTable(bool isDark) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDark ? Colors.white10 : Colors.grey[200]!,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// 🔹 HEADER
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
              decoration: BoxDecoration(
                color: isDark
                    ? Colors.white.withOpacity(0.05)
                    : Colors.grey[100],
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(20),
                ),
              ),
              child: Row(
                children: [
                  _buildHeaderCell("ITEM CODE", 110),
                  _buildHeaderCell("ITEM NAME", 300),
                  _buildHeaderCell("QTY", 100),
                  _buildHeaderCell("CON QTY", 100),
                  _buildHeaderCell("EXTRA QTY", 100),
                  _buildHeaderCell("TOTAL QTY", 100),
                  _buildHeaderCell("ON HAND", 100),
                  _buildHeaderCell("WHS", 100),
                  _buildHeaderCell("DELETE", 80),
                ],
              ),
            ),

            /// 🔹 ROWS
            ...controller.bomList.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;

              return _buildTableRow(
                isDark: isDark,
                isLast: index == controller.bomList.length - 1,
                cells: [
                  _buildTableCell(
                    item.itemCode ?? "-",
                    110,
                    isDark,
                    isBarcode: true,
                  ),
                  _buildTableCell(
                    item.itemName ?? "-",
                    300,
                    isDark,
                    isBold: true,
                  ),

                  /// QTY
                  _buildTableCell(
                    (item.qty ?? 0).toStringAsFixed(2),
                    100,
                    isDark,
                    isQty: true,
                  ),

                  /// CONSUMED (EDITABLE)
                  GestureDetector(
                    onTap: () {
                      _showConsumedQtyDialog(item, isDark);
                    },
                    child: _buildTableCell(
                      (item.consumedQty ?? 0).toStringAsFixed(2),
                      100,
                      isDark,
                      isQty: true,
                    ),
                  ),

                  /// EXTRA QTY
                  GestureDetector(
                    onTap: () {
                      double qty = item.qty ?? 0;
                      double consumed = item.consumedQty ?? 0;
                      if (consumed != qty) {
                        /// 🔥 RESET
                        item.extraQty = 0;
                        item.totalQty = consumed;

                        controller.bomList.refresh();

                        GlobalWidget.showWarning(
                          title: "Not Allowed",
                          message: "Extra Qty allowed only when Consumed = Qty",
                        );
                        return;
                      }

                      _showExtraQtyDialog(item, isDark);
                    },
                    child: _buildTableCell(
                      (item.extraQty ?? 0).toStringAsFixed(2),
                      100,
                      isDark,
                      isQty: true,
                    ),
                  ),

                  /// TOTAL
                  _buildTableCell(
                    (item.totalQty ?? 0).toStringAsFixed(2),
                    100,
                    isDark,
                    isQty: true,
                    textColor: (item.totalQty ?? 0) > (item.onHandQty ?? 0)
                        ? Colors.red
                        : null,
                  ),

                  // /// QTY
                  // _buildTableCell(
                  //   (item.qty ?? 0).toStringAsFixed(2),
                  //   100,
                  //   isDark,
                  //   isQty: true,
                  // ),
                  //
                  // /// CONSUMED
                  // GestureDetector(
                  //   onTap: () {
                  //     _showConsumedQtyDialog(item, isDark);
                  //   },
                  //   child: _buildTableCell(
                  //     (item.consumedQty ?? 0).toStringAsFixed(2),
                  //     100,
                  //     isDark,
                  //     isQty: true,
                  //   ),
                  // ),
                  //
                  //
                  // /// 🔥 CLICKABLE EXTRA QTY
                  // GestureDetector(
                  //   onTap: () {
                  //     double qty = item.qty ?? 0;
                  //     double consumed = item.consumedQty ?? 0;
                  //
                  //     if (consumed != qty) {
                  //       /// 🔥 RESET EXTRA IF INVALID
                  //       item.extraQty = 0;
                  //       item.totalQty = consumed;
                  //
                  //       controller.bomList.refresh();
                  //
                  //       GlobalWidget.showWarning(title: "Not Allowed", message: "Extra Qty allowed only when Consumed = Qty");
                  //
                  //       return;
                  //     }
                  //
                  //     _showExtraQtyDialog(item, isDark);
                  //   },
                  //   child: _buildTableCell(
                  //     (item.extraQty ?? 0).toStringAsFixed(2),
                  //     100,
                  //     isDark,
                  //     isQty: true,
                  //   ),
                  // ),
                  // /// TOTAL (AUTO UPDATED)
                  //
                  // _buildTableCell(
                  //   (item.totalQty ?? 0).toStringAsFixed(2),
                  //   100,
                  //   isDark,
                  //   isQty: true,
                  //   textColor: (item.totalQty ?? 0) > (item.onHandQty ?? 0)
                  //       ? Colors.red
                  //       : null,
                  // ),

                  /// ON HAND
                  _buildTableCell(
                    (item.onHandQty ?? 0).toStringAsFixed(0),
                    100,
                    isDark,
                  ),

                  _buildTableCell(item.whsCode ?? "-", 100, isDark),

                  _buildTableAction(
                    icon: Icons.delete_outline_rounded,
                    color: Colors.red,
                    width: 80, // Smaller width inside the Row
                    onTap: () => controller.removeItem(index),
                  ),
                ],
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildPartsTable(bool isDark) {
    return Obx(() {
      if (controller.partList.isEmpty) {
        return Container(
          padding: const EdgeInsets.all(20),
          alignment: Alignment.center,
          child: Text(
            "No Parts Available",
            style: TextStyle(color: isDark ? Colors.white54 : Colors.black54),
          ),
        );
      }

      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isDark ? Colors.white10 : Colors.grey[200]!,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// 🔹 Header
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 15,
                ),
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.white.withOpacity(0.05)
                      : Colors.grey[100],
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(20),
                  ),
                ),
                child: Row(
                  children: [
                    _buildHeaderCell("BARCODE", 180),
                    _buildHeaderCell("PART NAME", 150),
                    _buildHeaderCell("QTY", 100),
                    _buildHeaderCell("DEPARTMENT", 120),
                    _buildHeaderCell("IMAGE", 80),
                    _buildHeaderCell("ACTION", 80),
                  ],
                ),
              ),

              /// 🔹 Rows
              ...controller.partList.asMap().entries.map((entry) {
                final index = entry.key;
                final part = entry.value;

                return _buildTableRow(
                  isDark: isDark,
                  isLast: index == controller.partList.length - 1,
                  cells: [
                    _buildTableCell(
                      part.barcode ?? "-",
                      180,
                      isDark,
                      isBarcode: true,
                    ),
                    _buildTableCell(
                      part.partName ?? "-",
                      150,
                      isDark,
                      isBold: true,
                    ),
                    _buildTableCell(
                      "${part.partsCount ?? 0}",
                      100,
                      isDark,
                      isQty: true,
                    ),
                    _buildTableCell(part.department ?? "-", 120, isDark),
                    _buildTableAction(
                      icon: Icons.visibility_outlined,
                      color: Colors.blue,
                      width: 80, // Smaller width inside the Row
                      onTap: () => controller.viewImage(index),
                    ),
                    // Delete Button
                    _buildTableAction(
                      icon: Icons.delete_outline_rounded,
                      color: Colors.red,
                      width: 80, // Smaller width inside the Row
                      onTap: () => controller.deletePart(index),
                    ),
                  ],
                );
              }).toList(),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildTechTable(bool isDark) {
    return Obx(() {
      if (controller.techList.isEmpty) {
        return Container(
          padding: const EdgeInsets.all(20),
          alignment: Alignment.center,
          child: Text(
            "No Technicians Available",
            style: TextStyle(color: isDark ? Colors.white54 : Colors.black54),
          ),
        );
      }

      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isDark ? Colors.white10 : Colors.grey[200]!,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// 🔹 Header
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 15,
                ),
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.white.withOpacity(0.05)
                      : Colors.grey[100],
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(20),
                  ),
                ),
                child: Row(
                  children: [
                    _buildHeaderCell("TECH CODE", 150),
                    _buildHeaderCell("TECH NAME", 180),
                    _buildHeaderCell("DEPARTMENT", 150),

                    /// ✅ ASSIGN ALL HEADER
                    SizedBox(
                      width: 100,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "ASSIGN",
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white70 : Colors.black87,
                            ),
                          ),
                          const SizedBox(width: 4),
                          SizedBox(
                            height: 24,
                            width: 24,
                            child: Checkbox(
                              value: controller.techList.every(
                                (e) => e.assigned,
                              ),
                              activeColor: Colors.blue,
                              onChanged: (val) {
                                controller.selectAll(val ?? false);
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              /// 🔹 Rows
              ...controller.techList.asMap().entries.map((entry) {
                final index = entry.key;
                final tech = entry.value;

                return _buildTableRow(
                  isDark: isDark,
                  isLast: index == controller.techList.length - 1,
                  cells: [
                    _buildTableCell(tech.techCode ?? "-", 150, isDark),
                    _buildTableCell(
                      tech.techName ?? "-",
                      180,
                      isDark,
                      isBold: true,
                    ),
                    _buildTableCell(tech.department ?? "-", 150, isDark),

                    /// ✅ CHECKBOX COLUMN
                    SizedBox(
                      width: 100,
                      child: Center(
                        child: Checkbox(
                          value: tech.assigned,
                          activeColor: Colors.blue,
                          onChanged: (val) {
                            controller.toggleAssigned(index, val ?? false);
                          },
                        ),
                      ),
                    ),
                  ],
                );
              }).toList(),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildTableAction({
    required VoidCallback onTap,
    required IconData icon,
    required Color color,
    double width = 70,
  }) {
    return SizedBox(
      width: width,
      child: IconButton(
        onPressed: onTap,
        icon: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1), // Dynamic background tint
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            color: color, // Dynamic icon color
            size: 18,
          ),
        ),
      ),
    );
  }

  Widget _buildTableRow({
    required List<Widget> cells,
    required bool isLast,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isDark ? Colors.transparent : Colors.white,
        border: isLast
            ? null
            : Border(
                bottom: BorderSide(
                  color: isDark ? Colors.white10 : Colors.grey[100]!,
                ),
              ),
      ),
      child: Row(children: cells),
    );
  }

  Widget _buildEmptyState(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Text(
          message,
          style: GoogleFonts.plusJakartaSans(color: Colors.grey, fontSize: 14),
        ),
      ),
    );
  }

  Widget _buildHeaderCell(String text, double width) {
    return Container(
      width: width,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text.toUpperCase(),
              style: GoogleFonts.plusJakartaSans(
                color: Colors.blueGrey,
                fontWeight: FontWeight.w800,
                fontSize: 10,
                letterSpacing: 1.2,
              ),
            ),
          ),
          // Subtle vertical divider to separate columns
          Container(height: 12, width: 1, color: Colors.grey.withOpacity(0.2)),
        ],
      ),
    );
  }

  void _showConsumedQtyDialog(BomItem item, bool isDark) {
    final textController = TextEditingController(
      text: (item.consumedQty ?? 0).toStringAsFixed(2),
    );

    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: isDark ? Colors.grey[900] : Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- Header Section ---
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.inventory_2_outlined,
                      color: Colors.orange,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      "Update Consumed Qty",
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // --- Item Info Card ---
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.white.withOpacity(0.05)
                      : Colors.grey[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isDark ? Colors.white10 : Colors.grey[200]!,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.itemName ?? "Unknown Item",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Max Available: ${item.qty?.toStringAsFixed(2) ?? "0.00"}",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // --- Input Field ---
              Text(
                "Enter Consumed Quantity",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: textController,
                autofocus: true,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: isDark ? Colors.black26 : Colors.white,
                  hintText: "0.00",
                  suffixText: "Qty",
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: isDark ? Colors.white10 : Colors.grey[300]!,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: Colors.orange,
                      width: 2,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // --- Action Buttons ---
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Get.back(),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        "Cancel",
                        style: GoogleFonts.plusJakartaSans(
                          color: Colors.grey[600],
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        double newConsumed =
                            double.tryParse(textController.text) ?? 0;
                        double qty = item.qty ?? 0;

                        if (newConsumed > qty || newConsumed < 0) {
                          GlobalWidget.showWarning(
                            title: "Invalid Quantity",
                            message:
                                "Consumed Qty must be between 0 and Max Qty",
                          );
                          return;
                        }

                        item.consumedQty = newConsumed;
                        if (newConsumed != qty) item.extraQty = 0;
                        item.totalQty =
                            (item.consumedQty ?? 0) + (item.extraQty ?? 0);

                        controller.bomList.refresh();
                        Get.back();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        "Update",
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: false,
    );
  }

  void _showExtraQtyDialog(BomItem item, bool isDark) {
    final textController = TextEditingController(
      text: (item.extraQty ?? 0).toStringAsFixed(2),
    );

    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: isDark ? Colors.grey[900] : Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- Header Section ---
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.blue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.add_box_outlined,
                      color: Colors.blue,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      "Adjust Extra Quantity",
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // --- Item Info Card ---
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.white.withOpacity(0.05)
                      : Colors.grey[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isDark ? Colors.white10 : Colors.grey[200]!,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.itemName ?? "Unknown Item",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Code: ${item.itemCode}",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // --- Input Field ---
              Text(
                "Enter Additional Quantity",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: textController,
                autofocus: true,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: isDark ? Colors.black26 : Colors.white,
                  hintText: "0.00",
                  suffixText: "Qty",
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: isDark ? Colors.white10 : Colors.grey[300]!,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Colors.blue, width: 2),
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // --- Action Buttons ---
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Get.back(),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        "Cancel",
                        style: GoogleFonts.plusJakartaSans(
                          color: Colors.grey[600],
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        double newExtra =
                            double.tryParse(textController.text) ?? 0;
                        double qty = item.qty ?? 0;
                        double consumed = item.consumedQty ?? 0;

                        if (consumed != qty) {
                          item.extraQty = 0;
                          item.totalQty = consumed;
                          controller.bomList.refresh();
                          GlobalWidget.showWarning(
                            title: "Invalid",
                            message: "Extra allowed only when Consumed = Qty",
                          );
                          return;
                        }

                        if (newExtra < 0) {
                          GlobalWidget.showWarning(
                            title: "Invalid",
                            message: "Extra Qty cannot be negative",
                          );
                          return;
                        }

                        item.extraQty = newExtra;
                        item.totalQty = consumed + newExtra;
                        controller.bomList.refresh();
                        Get.back();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        "Update",
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: false,
    );
  }

  Widget _buildTableCell(
    String text,
    double width,
    bool isDark, {
    bool isBarcode = false,
    bool isBold = false,
    bool isQty = false,
    bool isItalic = false,
    Color? textColor, // <--- Add this
  }) {
    return SizedBox(
      width: width,
      child: Align(
        alignment: Alignment.centerLeft,
        child: Container(
          padding: isQty
              ? const EdgeInsets.symmetric(horizontal: 8, vertical: 4)
              : EdgeInsets.zero,
          decoration: isQty
              ? BoxDecoration(
                  color: isDark
                      ? Colors.white.withOpacity(0.05)
                      : Colors.grey[100],
                  borderRadius: BorderRadius.circular(6),
                )
              : null,
          child: Text(
            text,
            style: isBarcode
                ? GoogleFonts.jetBrainsMono(
                    fontSize: 12,
                    color: isDark
                        ? Colors.tealAccent[100]
                        : const Color(0xFF008080),
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  )
                : GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: isBold || isQty
                        ? FontWeight.w700
                        : FontWeight.w500,
                    fontStyle: isItalic ? FontStyle.italic : FontStyle.normal,
                    // --- MODIFIED COLOR LOGIC ---
                    color:
                        textColor ??
                        (isQty
                            ? (isDark
                                  ? Colors.blueAccent[100]
                                  : Colors.blue[700])
                            : (isDark
                                  ? Colors.white.withOpacity(0.9)
                                  : const Color(0xFF1A1C1E))),
                  ),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
        ),
      ),
    );
  }

  Widget _buildSliverAppBar(bool isDark) {
    return SliverAppBar(
      expandedHeight: 180.0,
      pinned: true,
      stretch: true,
      backgroundColor: isDark ? const Color(0xFF1E293B) : _navyDark,
      leading: IconButton(
        icon: CircleAvatar(
          backgroundColor: isDark ? Colors.white10 : Colors.white24,
          child: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.white,
            size: 16,
          ),
        ),
        onPressed: () => Get.back(),
      ),
      flexibleSpace: FlexibleSpaceBar(
        centerTitle: true,
        title: Text(
          controller.DepartmentName.value,
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w900,
            fontSize: 16,
            letterSpacing: 2,
            color: Colors.white,
          ),
        ),
        background: Stack(
          fit: StackFit.expand,
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: isDark
                      ? [const Color(0xFF1E293B), const Color(0xFF0F172A)]
                      : [_navyDark, const Color(0xFF334155)],
                ),
              ),
            ),
            Positioned(
              right: -30,
              top: -30,
              child: CircleAvatar(
                radius: 80,
                backgroundColor: _primaryTeal.withOpacity(0.1),
              ),
            ),
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.handyman_rounded,
                    color: _primaryTeal,
                    size: 40,
                  ),
                  const SizedBox(height: 8),
                  Obx(
                    () => Text(
                      "Job ID: #${controller.DocEntry.value}",
                      style: GoogleFonts.jetBrainsMono(
                        color: Colors.white54,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGlassSection({
    required BuildContext context,
    required String title,
    required IconData icon,
    required List<Widget> children,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: isDark ? Colors.white10 : Colors.transparent),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.3 : 0.05),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: _primaryTeal, size: 20),
              const SizedBox(width: 10),
              Text(
                title,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: isDark ? Colors.white : _navyDark,
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Divider(
              height: 1,
              thickness: 0.5,
              color: isDark ? Colors.white10 : Colors.grey[200],
            ),
          ),
          ...children,
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              color: Colors.grey[500],
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Text(
              value.isEmpty ? "—" : value,
              textAlign: TextAlign.end,
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w700,
                color: isDark ? Colors.white : const Color(0xFF1E293B),
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoBox(String label, String value, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withOpacity(0.03) : Colors.grey[50],
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: isDark ? Colors.white10 : Colors.transparent),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11,
              color: Colors.grey[500],
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: isDark ? Colors.white : _navyDark,
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildClickableTile(
      BuildContext context,
      String label,
      RxString obs,
      bool isDark, {
        bool isEditable = false,
      }) {
    return Obx(
          () => GestureDetector(
        onTap: isEditable ? () => controller.selectDate() : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            color: isDark ? const Color(0xFF1E293B) : Colors.white,
            border: Border.all(
              color: isDark ? Colors.white.withOpacity(0.1) : Colors.grey[200]!,
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: isDark ? Colors.black26 : Colors.black.withOpacity(0.04),
                blurRadius: 15,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFF2AAEB3),
                      const Color(0xFF2AAEB3).withOpacity(0.7),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF2AAEB3).withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.calendar_today_rounded,
                  size: 20,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label.toUpperCase(),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                        color: Colors.grey[500],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      obs.value.isEmpty ? "Select Date" : obs.value,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: isDark ? Colors.white : const Color(0xFF1E293B),
                      ),
                    ),
                  ],
                ),
              ),
              if (isEditable)
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 14,
                  color: Colors.grey[400],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoTile({
    required String label,
    required String value,
    required IconData icon,
    required bool isDark,
    bool isHighlight = false,
  }) {
    final Color primaryColor = const Color(0xFF0D9488); // Your Primary Teal

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withOpacity(0.05) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isHighlight
              ? primaryColor.withOpacity(0.5)
              : (isDark ? Colors.white10 : Colors.grey[200]!),
          width: isHighlight ? 1.5 : 1,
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
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: primaryColor.withOpacity(0.1),
            child: Icon(icon, color: primaryColor, size: 16),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label.toUpperCase(),
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                    color: Colors.grey[500],
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value.isEmpty ? "—" : value,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : const Color(0xFF1E293B),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, left: 4),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.grey[400]),
          const SizedBox(width: 8),
          Text(
            title,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Colors.grey[400],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActions(BuildContext context, bool isDark) {
    return Obx(() {
      final String status = controller.Status.value;

      String btnText = "Save & Continue";
      Color btnColor = _primaryTeal;
      IconData btnIcon = Icons.check_circle_outline_rounded;

      if (status == "O") {
        btnText = "Accept Job";
        btnColor = const Color(0xFF3B82F6);
        btnIcon = Icons.assignment_turned_in_rounded;
      } else if (status == "A") {
        btnText = "Start Work";
        btnColor = const Color(0xFF8B5CF6);
        btnIcon = Icons.play_circle_fill_rounded;
      } else if (status == "I") {
        btnText = "Complete Job";
        btnColor = const Color(0xFF10B981);
        btnIcon = Icons.task_alt_rounded;
      }

      return Container(
        padding: const EdgeInsets.fromLTRB(25, 20, 25, 40),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : Colors.white,
          border: Border(
            top: BorderSide(color: isDark ? Colors.white10 : Colors.grey[100]!),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.4 : 0.05),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: TextButton(
                onPressed: () => Get.back(),
                child: Text(
                  "Discard",
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.grey[500],
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              flex: 2,
              child: ElevatedButton.icon(
                onPressed: () {
                  controller.SaveValidation();
                },
                icon: Icon(btnIcon, color: Colors.white, size: 20),
                label: Text(
                  btnText,
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    fontSize: 15,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: btnColor,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                  elevation: 8,
                  shadowColor: btnColor.withOpacity(0.4),
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
}
