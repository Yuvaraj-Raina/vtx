import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:vtx_new/GlobalWidget/GlobalWidget.dart';

import 'DismantlingDetailController.dart';

class DismantlingDetailDesing extends StatefulWidget {
  const DismantlingDetailDesing({super.key});

  @override
  State<DismantlingDetailDesing> createState() => _DismantlingDetailDesing();
}

class _DismantlingDetailDesing extends State<DismantlingDetailDesing> {
  final DismantlingDetailController controller = Get.put(
    DismantlingDetailController(),
  );

  static const Color _primaryTeal = Color(0xFF2AAEB3);
  static const Color _navyDark = Color(0xFF1E293B);

  @override
  Widget build(BuildContext context) {
    final isDark = Get.isDarkMode;

    // Theme-based background colors
    final bgColor = isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9);
    final cardColor = isDark ? const Color(0xFF1E293B) : Colors.white;

    return Scaffold(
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
                  GetBuilder<DismantlingDetailController>(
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
                          _buildDetailRow("RM", controller.rmName.text, isDark),
                        ],
                      );
                    },
                  ),

                  const SizedBox(height: 20),

                  GetBuilder<DismantlingDetailController>(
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

                  Obx(() {
                    if (controller.Status.value != 'I') {
                      return const SizedBox(); // hide UI
                    }

                    return _buildGlassSection(
                      context: context,
                      title: "Parts & Inventory",
                      icon: Icons.inventory_2_rounded,
                      isDark: isDark,
                      children: [
                        // Header Row with "Add Part" Button
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "Items Added",
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: isDark
                                    ? Colors.white70
                                    : _navyDark.withOpacity(0.7),
                              ),
                            ),
                            TextButton.icon(
                              onPressed: () =>
                                  controller.showAddPartDialog(context),
                              icon: const Icon(
                                Icons.add_circle_outline,
                                size: 20,
                              ),
                              label: const Text("Add Part"),
                              style: TextButton.styleFrom(
                                foregroundColor: _primaryTeal,
                                textStyle: GoogleFonts.plusJakartaSans(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 15),

                        Obx(() {
                          if (controller.partList.isEmpty) {
                            return Center(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 30,
                                ),
                                child: Text(
                                  "No parts added to this job yet",
                                  style: GoogleFonts.plusJakartaSans(
                                    color: Colors.grey[500],
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            );
                          }

                          return SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            physics: const BouncingScrollPhysics(),
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: isDark
                                      ? Colors.white10
                                      : Colors.grey[200]!,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // --- Table Header ---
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
                                        _buildHeaderCell("BARCODE", 130),
                                        _buildHeaderCell("PART NAME", 150),
                                        _buildHeaderCell("QTY", 60),
                                        _buildHeaderCell("DEPARTMENT", 120),
                                        _buildHeaderCell("REMARK", 150),
                                        _buildHeaderCell("ACTION", 80),
                                      ],
                                    ),
                                  ),
                                  // --- Table Rows ---
                                  ...controller.partList.asMap().entries.map((
                                    entry,
                                  ) {
                                    final index = entry.key;
                                    final part = entry.value;
                                    final isLast =
                                        index == controller.partList.length - 1;

                                    return Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 12,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isDark
                                            ? Colors.transparent
                                            : Colors.white,
                                        border: isLast
                                            ? null
                                            : Border(
                                                bottom: BorderSide(
                                                  color: isDark
                                                      ? Colors.white10
                                                      : Colors.grey[100]!,
                                                ),
                                              ),
                                      ),
                                      child: Row(
                                        children: [
                                          _buildTableCell(
                                            part.barcode,
                                            130,
                                            isDark,
                                            isBarcode: true,
                                          ),
                                          _buildTableCell(
                                            part.partName,
                                            150,
                                            isDark,
                                            isBold: true,
                                          ),
                                          _buildTableCell(
                                            "x${part.partsCount}",
                                            60,
                                            isDark,
                                            isQty: true,
                                          ),
                                          _buildTableCell(
                                            part.department,
                                            120,
                                            isDark,
                                          ),
                                          _buildTableCell(
                                            part.remark.isEmpty
                                                ? "-"
                                                : part.remark,
                                            150,
                                            isDark,
                                            isItalic: true,
                                          ),
                                          SizedBox(
                                            width: 80,
                                            child: IconButton(
                                              onPressed: () =>
                                                  controller.deletePart(index),
                                              icon: Container(
                                                padding: const EdgeInsets.all(
                                                  6,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: Colors.red.withOpacity(
                                                    0.1,
                                                  ),
                                                  shape: BoxShape.circle,
                                                ),
                                                child: const Icon(
                                                  Icons.delete_outline_rounded,
                                                  color: Colors.red,
                                                  size: 18,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }).toList(),
                                ],
                              ),
                            ),
                          );
                        }),
                      ],
                    );
                  }),
                  const SizedBox(height: 20),
                  Obx(() {
                    if (controller.Status.value == 'I') {
                      return Column(
                        children: [
                          GlobalWidget.buildEditableInfoTile(
                            label: "Trolly *",
                            controller: controller.trolleyContoller,
                            icon: Icons.trolley,
                            isDark: isDark,
                            keyboardType: TextInputType.multiline,
                            textInputAction: TextInputAction.newline,
                          ),
                        ],
                      );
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
      bottomSheet: _buildBottomActions(context, isDark),
    );
  }

  Widget _buildHeaderCell(String text, double width) {
    return SizedBox(
      width: width,
      child: Text(
        text,
        style: GoogleFonts.plusJakartaSans(
          color: Colors.grey[500],
          fontWeight: FontWeight.w800,
          fontSize: 11,
          letterSpacing: 1.1,
        ),
      ),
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
  }) {
    return SizedBox(
      width: width,
      child: Text(
        text,
        style: isBarcode
            ? GoogleFonts.jetBrainsMono(
                fontSize: 12,
                color: _primaryTeal,
                fontWeight: FontWeight.bold,
              )
            : GoogleFonts.plusJakartaSans(
                fontSize: 13,
                fontWeight: isBold || isQty ? FontWeight.w700 : FontWeight.w500,
                fontStyle: isItalic ? FontStyle.italic : FontStyle.normal,
                color: isDark ? Colors.white.withOpacity(0.9) : _navyDark,
              ),
        overflow: TextOverflow.ellipsis,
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

  Widget _buildEditableInfoTile({
    required String label,
    required TextEditingController
    controller, // Pass a controller instead of a String value
    required IconData icon,
    required bool isDark,
    bool isHighlight = false,
    TextInputType keyboardType = TextInputType.text,
  }) {
    final Color primaryColor = const Color(0xFF0D9488);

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
        crossAxisAlignment:
            CrossAxisAlignment.start, // Align to top for multi-line support
        children: [
          Padding(
            padding: const EdgeInsets.only(
              top: 4,
            ), // Aligns icon with the first line of text
            child: CircleAvatar(
              radius: 16,
              backgroundColor: primaryColor.withOpacity(0.1),
              child: Icon(icon, color: primaryColor, size: 16),
            ),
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
                TextField(
                  controller: controller,
                  keyboardType: keyboardType,
                  maxLines:
                      null, // 🔥 This enables auto-wrap/vertical expansion
                  minLines: 1,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : const Color(0xFF1E293B),
                  ),
                  decoration: InputDecoration(
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 4),
                    border: InputBorder.none, // Removes the default line
                    hintText: "Enter $label...",
                    hintStyle: TextStyle(
                      color: Colors.grey[400],
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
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

  Widget _buildModernField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    required bool isDark,
  }) {
    return TextField(
      controller: controller,
      readOnly: true, // ✅ MAKES FIELD NON-EDITABLE
      style: GoogleFonts.plusJakartaSans(
        color: isDark ? Colors.white : _navyDark,
        fontWeight: FontWeight.w600,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.plusJakartaSans(
          fontSize: 13,
          color: Colors.grey[500],
          fontWeight: FontWeight.w600,
        ),
        prefixIcon: Icon(icon, color: _primaryTeal, size: 20),
        filled: true,
        fillColor: isDark ? Colors.white.withOpacity(0.03) : Colors.grey[50],
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(
            color: isDark ? Colors.white10 : Colors.grey[200]!,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: _primaryTeal, width: 2),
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
