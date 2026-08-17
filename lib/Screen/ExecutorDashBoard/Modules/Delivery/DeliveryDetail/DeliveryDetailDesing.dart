import 'dart:io';
import 'dart:typed_data'; // Add this import
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:signature/signature.dart';
import 'package:vtx_new/GlobalWidget/GlobalWidget.dart';
import 'package:vtx_new/Model/Model.dart';

import 'DeliveryDetailController.dart';

class DeliveryDetailDesing extends StatefulWidget {
  const DeliveryDetailDesing({super.key});

  @override
  State<DeliveryDetailDesing> createState() => _DeliveryDetailDesing();
}

class _DeliveryDetailDesing extends State<DeliveryDetailDesing> {
  final DeliveryDetailController controller = Get.put(
    DeliveryDetailController(),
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
                    GetBuilder<DeliveryDetailController>(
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

                    GetBuilder<DeliveryDetailController>(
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

                    buildToggleAndTable(context),
                    const SizedBox(height: 20),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),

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
                  "Signatures",
                  controller.selectedTabIndex.value == 0,
                  () => controller.selectedTabIndex.value = 0,
                  isDark,
                  Icons.sign_language,
                ),

                _buildTabButton(
                  "Images",
                  controller.selectedTabIndex.value == 1,
                  () => controller.selectedTabIndex.value = 1,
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
            case 0: // IMAGES TAB
              return _buildDualSignature(isDark);
            case 1: // IMAGES TAB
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
    DeliveryDetailController controller,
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



  Widget _buildDualSignature(bool isDark) {
    return Obx(() {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
            child: Row(
              children: [
                Container(
                  width: 4,
                  height: 18,
                  decoration: BoxDecoration(
                    color: Colors.blueAccent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  "SIGNATURES REQUIRED",
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                    fontSize: 12,
                    color: isDark ? Colors.white54 : Colors.black54,
                  ),
                ),
              ],
            ),
          ),


          const SizedBox(height: 16),

          _buildSingleSignatureCard(
            title: "Customer",
            subtitle: "Recipient confirmation signature",
            icon: Icons.person_pin_rounded,
            controllerSig: controller.customerSignatureController,
            file: controller.customerSignatureFile.value,
            onClear: controller.clearCustomerSignature,
            onSave: controller.saveCustomerSignature,
            isDark: isDark,
          ),

          const SizedBox(height: 40),
        ],
      );
    });
  }

  Widget _buildSingleSignatureCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required SignatureController controllerSig,
    required File? file,
    required VoidCallback onClear,
    required Future<void> Function() onSave,
    required bool isDark,
  }) {
    final bool hasSignature = file != null;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF12141C) : Colors.white,
          borderRadius: BorderRadius.circular(35),
          border: Border.all(
            color: isDark ? Colors.white.withOpacity(0.08) : Colors.black.withOpacity(0.05),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.5 : 0.07),
              blurRadius: 40,
              offset: const Offset(0, 20),
            ),
          ],
        ),
        child: Column(
          children: [
            /// 1. PREMIUM HEADER
            Container(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
              child: Row(
                children: [
                  // Inner Glowing Icon
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: hasSignature
                          ? Colors.green.withOpacity(0.1)
                          : Colors.blueAccent.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Icon(
                      hasSignature ? Icons.verified_user_rounded : icon,
                      color: hasSignature ? Colors.greenAccent[400] : Colors.blueAccent,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title.toUpperCase(),
                          style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.w900,
                            fontSize: 13,
                            letterSpacing: 1.5,
                            color: isDark ? Colors.white60 : Colors.black45,
                          ),
                        ),
                        Text(
                          subtitle,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            /// 2. THE GLASS-PAD (Signature Area)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                height: 200,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: isDark ? Colors.white.withOpacity(0.03) : Colors.grey.withOpacity(0.03),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                    color: isDark ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.03),
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(30),
                  child: file == null
                      ? Stack(
                    children: [
                      // Abstract Background Decoration
                      Positioned(
                        right: -20,
                        bottom: -20,
                        child: Icon(
                          Icons.gesture,
                          size: 150,
                          color: isDark ? Colors.white.withOpacity(0.02) : Colors.black.withOpacity(0.02),
                        ),
                      ),

                      Signature(
                        controller: controllerSig,
                        backgroundColor: Colors.transparent,
                      ),

                      // Subtle "X" Marker
                      Positioned(
                        left: 25,
                        bottom: 50,
                        child: Text(
                          "X",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 24,
                            fontWeight: FontWeight.w200,
                            color: isDark ? Colors.white12 : Colors.black12,
                          ),
                        ),
                      ),
                    ],
                  )
                      : TweenAnimationBuilder<double>(
                    duration: const Duration(milliseconds: 600),
                    tween: Tween(begin: 0.0, end: 1.0),
                    builder: (context, value, child) {
                      return Opacity(
                        opacity: value,
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Image.file(file, fit: BoxFit.contain),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),

            /// 3. MODERN FLOATING ACTIONS
            Padding(
              padding: const EdgeInsets.all(24),
              child: Row(
                children: [
                  // Minimalist Reset Icon Button
                  Container(
                    decoration: BoxDecoration(
                      color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: IconButton(
                      onPressed: onClear,
                      icon: Icon(Icons.refresh_rounded,
                          color: isDark ? Colors.white70 : Colors.black54),
                      tooltip: "Reset",
                    ),
                  ),
                  const SizedBox(width: 12),

                  // Bold Gradient Action
                  Expanded(
                    child: Container(
                      height: 56,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(22),
                        gradient: LinearGradient(
                          colors: hasSignature
                              ? [const Color(0xFF00B09B), const Color(0xFF96C93D)] // Green Gradient
                              : [const Color(0xFF6A11CB), const Color(0xFF2575FC)], // Blue/Purple Gradient
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: (hasSignature ? Colors.green : Colors.blue).withOpacity(0.3),
                            blurRadius: 15,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: ElevatedButton(
                        onPressed: onSave,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(hasSignature ? Icons.check_circle_outline : Icons.draw_rounded, color: Colors.white),
                            const SizedBox(width: 10),
                            Text(
                              hasSignature ? "UPDATE RECORD" : "CONFIRM SIGNATURE",
                              style: GoogleFonts.plusJakartaSans(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
                                letterSpacing: 1,
                              ),
                            ),
                          ],
                        ),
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
