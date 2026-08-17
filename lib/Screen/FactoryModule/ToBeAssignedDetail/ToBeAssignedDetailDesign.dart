import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../Model/Model.dart';
import 'ToBeAssignedDetailController.dart';

class ToBeAssignedDetailDesign extends StatefulWidget {
  const ToBeAssignedDetailDesign({super.key});

  @override
  State<ToBeAssignedDetailDesign> createState() =>
      _ToBeAssignedDetailDesignState();
}

class _ToBeAssignedDetailDesignState extends State<ToBeAssignedDetailDesign> {
  final ToBeAssignedDetailController controller = Get.put(
    ToBeAssignedDetailController(),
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
                  GetBuilder<ToBeAssignedDetailController>(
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

                  GetBuilder<ToBeAssignedDetailController>(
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
                          const SizedBox(height: 15),

                          _buildInfoTile(
                            label: "Package Code",
                            value: controller.packCodeController.text,
                            icon: Icons.qr_code,
                            isDark: isDark,
                          ),
                          const SizedBox(height: 15),
                          _buildInfoTile(
                            label: "Package Name",
                            value: controller.packNameController.text,
                            icon: Icons.inventory_2_outlined,
                            isDark: isDark,
                          ),
                          const SizedBox(height: 15),
                          _buildInfoTile(
                            label: "Package Price",
                            value: controller.packPriceController.text,
                            icon: Icons.price_check_outlined,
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
                    title: "Assign Tasks",
                    icon: Icons.engineering_outlined,
                    isDark: isDark,
                    children: [
                      /// 🔹 Dismantling
                      Obx(
                        () => controller.isD.value == 'Y'
                            ? _buildTaskCard(
                                context: context,
                                label: "Dismantling",
                                icon: Icons.build_circle_outlined,
                                stateVariable: controller.isDismantlingSelected,
                                selectedValue:
                                    controller.selectedDismantlingUser,
                                listData: controller.dismantleList,
                                isDark: isDark,
                                onUserSelected: (user) {
                                  controller.dismantlingCode.value =
                                      user.code ?? '';
                                  controller.dismantlingName.value =
                                      user.name ?? '';
                                },
                              )
                            : const SizedBox(),
                      ),

                      /// 🔹 Painting
                      Obx(
                        () => controller.isP.value == 'Y'
                            ? _buildTaskCard(
                                context: context,
                                label: "Painting",
                                icon: Icons.format_paint_outlined,
                                stateVariable: controller.isPaintingSelected,
                                selectedValue: controller.selectedPaintingUser,
                                listData: controller.paintList,
                                isDark: isDark,
                                onUserSelected: (user) {
                                  controller.paintingCode.value =
                                      user.code ?? '';
                                  controller.paintingName.value =
                                      user.name ?? '';
                                },
                              )
                            : const SizedBox(),
                      ),

                      /// 🔹 Leather Work
                      Obx(
                        () => controller.isL.value == 'Y'
                            ? _buildTaskCard(
                                context: context,
                                label: "Leather Work",
                                icon: Icons.airline_seat_recline_extra_outlined,
                                stateVariable: controller.isLeatherSelected,
                                selectedValue: controller.selectedLeatherUser,
                                listData: controller.leatherList,
                                isDark: isDark,
                                onUserSelected: (user) {
                                  controller.leatherCode.value =
                                      user.code ?? '';
                                  controller.leatherName.value =
                                      user.name ?? '';
                                },
                              )
                            : const SizedBox(),
                      ),

                      /// 🔹 Hydrodipping
                      Obx(
                        () => controller.isH.value == 'Y'
                            ? _buildTaskCard(
                                context: context,
                                label: "Hydrodipping",
                                icon: Icons.water_drop_outlined,
                                stateVariable:
                                    controller.isHydrodippingSelected,
                                selectedValue: controller.selectedHydroUser,
                                listData: controller.hydroList,
                                isDark: isDark,
                                onUserSelected: (user) {
                                  controller.hydroCode.value = user.code ?? '';
                                  controller.hydroName.value = user.name ?? '';
                                },
                              )
                            : const SizedBox(),
                      ),

                      /// 🔹 Refitting
                      Obx(
                        () => controller.isR.value == 'Y'
                            ? _buildTaskCard(
                                context: context,
                                label: "Refitting",
                                icon: Icons.handyman_outlined,
                                stateVariable: controller.isRefittingSelected,
                                selectedValue: controller.selectedRefitUser,
                                listData: controller.refitList,
                                isDark: isDark,
                                onUserSelected: (user) {
                                  controller.refitCode.value = user.code ?? '';
                                  controller.refitName.value = user.name ?? '';
                                },
                              )
                            : const SizedBox(),
                      ),

                      /// 🔹 Quality Check
                      Obx(
                        () => controller.isQ.value == 'Y'
                            ? _buildTaskCard(
                                context: context,
                                label: "Quality Check",
                                icon: Icons.verified_user_outlined,
                                stateVariable: controller.isQualitySelected,
                                selectedValue: controller.selectedQualityUser,
                                listData: controller.qualityList,
                                isDark: isDark,
                                onUserSelected: (user) {
                                  controller.qualityCode.value =
                                      user.code ?? '';
                                  controller.qualityName.value =
                                      user.name ?? '';
                                },
                              )
                            : const SizedBox(),
                      ),

                      /// 🔹 Ready for Delivery
                      Obx(
                        () => controller.isDel.value == 'Y'
                            ? _buildTaskCard(
                                context: context,
                                label: "Ready for Delivery",
                                icon: Icons.local_shipping_outlined,
                                stateVariable: controller.isDeliverySelected,
                                selectedValue: controller.selectedDeliveryUser,
                                listData: controller.deliveryList,
                                isDark: isDark,
                                onUserSelected: (user) {
                                  controller.deliveryCode.value =
                                      user.code ?? '';
                                  controller.deliveryName.value =
                                      user.name ?? '';
                                },
                              )
                            : const SizedBox(),
                      ),
                    ],
                  ),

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
          "Assign",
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
        btnText = "Assign Job";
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

  Widget _buildTaskCard({
    required BuildContext context,
    required String label,
    required IconData icon,
    required RxBool stateVariable,
    required Rxn<UserModel> selectedValue,
    required List<UserModel> listData,
    required bool isDark,
    required Function(UserModel) onUserSelected,
  }) {
    const Color activeTeal = Color(0xFF2AAEB3);

    return Obx(() {
      final bool isChecked = stateVariable.value;

      return AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: isChecked
              ? (isDark
                    ? activeTeal.withOpacity(0.06)
                    : activeTeal.withOpacity(0.03))
              : (isDark
                    ? Colors.white.withOpacity(0.02)
                    : Colors.black.withOpacity(0.01)),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isChecked
                ? activeTeal.withOpacity(0.4)
                : (isDark
                      ? Colors.white.withOpacity(0.06)
                      : Colors.black.withOpacity(0.06)),
            width: isChecked ? 1.5 : 1,
          ),
        ),
        child: Column(
          children: [
            // Row Header with Switch & Title Text
            Theme(
              data: Theme.of(context).copyWith(
                splashColor: Colors.transparent,
                highlightColor: Colors.transparent,
              ),
              child: CheckboxListTile(
                title: Row(
                  children: [
                    Icon(
                      icon,
                      size: 20,
                      color: isChecked
                          ? activeTeal
                          : (isDark ? Colors.white38 : Colors.black38),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      label,
                      style: GoogleFonts.plusJakartaSans(
                        color: isChecked
                            ? (isDark ? Colors.white : const Color(0xFF1E293B))
                            : (isDark ? Colors.white38 : Colors.black45),
                        fontSize: 14,
                        fontWeight: isChecked
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                value: isChecked,
                onChanged: (bool? value) =>
                    stateVariable.value = value ?? false,
                controlAffinity: ListTileControlAffinity.trailing,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 2,
                ),
                activeColor: activeTeal,
                checkboxShape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            ),

            // Search Dropdown field area container block panel
            if (isChecked) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                child: InkWell(
                  onTap: () => _showSearchModal(context, listData, isDark, (
                    selectedUser,
                  ) {
                    selectedValue.value = selectedUser;
                    onUserSelected(selectedUser);
                  }),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF0F172A) : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isDark ? Colors.white10 : Colors.grey[200]!,
                      ),
                      boxShadow: [
                        if (!isDark)
                          BoxShadow(
                            color: Colors.black.withOpacity(0.02),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                      ],
                    ),
                    child: Row(
                      children: [
                        // Context Avatar Icon/Initial Dynamic Block
                        if (selectedValue.value != null)
                          CircleAvatar(
                            radius: 12,
                            backgroundColor: activeTeal.withOpacity(0.15),
                            child: Text(
                              (selectedValue.value!.name ?? 'U')[0]
                                  .toUpperCase(),
                              style: const TextStyle(
                                color: activeTeal,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          )
                        else
                          Icon(
                            Icons.account_circle_outlined,
                            size: 20,
                            color: isDark ? Colors.white38 : Colors.black38,
                          ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            selectedValue.value != null
                                ? "${selectedValue.value!.name}"
                                : "Tap to Assign Staff...",
                            style: GoogleFonts.plusJakartaSans(
                              color: selectedValue.value != null
                                  ? (isDark
                                        ? Colors.white
                                        : const Color(0xFF1E293B))
                                  : (isDark ? Colors.white38 : Colors.black45),
                              fontSize: 13,
                              fontWeight: selectedValue.value != null
                                  ? FontWeight.w600
                                  : FontWeight.normal,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.search_rounded,
                          size: 18,
                          color: isDark ? Colors.white38 : Colors.black45,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      );
    });
  }

  /// Enhanced Search Bottom Sheet Modal Drawer Layout
  void _showSearchModal(
    BuildContext context,
    List<UserModel> users,
    bool isDark,
    Function(UserModel) onPick,
  ) {
    final filteredUsers = <UserModel>[...users].obs;
    final textController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? const Color(0xFF0F172A) : Colors.white,
      elevation: 0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            16,
            20,
            MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white12 : Colors.black12,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              Row(
                children: [
                  Icon(
                    Icons.badge_outlined,
                    color: isDark
                        ? const Color(0xFF2AAEB3)
                        : const Color(0xFF1E293B),
                    size: 22,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    "Assign Personnel",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: isDark ? Colors.white : const Color(0xFF1E293B),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: textController,
                style: GoogleFonts.plusJakartaSans(
                  color: isDark ? Colors.white : Colors.black87,
                ),
                autofocus: true,
                decoration: InputDecoration(
                  hintText: "Search name or worker ID...",
                  hintStyle: GoogleFonts.plusJakartaSans(
                    color: isDark ? Colors.white38 : Colors.black38,
                    fontSize: 14,
                  ),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: isDark ? Colors.white60 : Colors.black54,
                    size: 20,
                  ),
                  filled: true,
                  fillColor: isDark
                      ? Colors.white.withOpacity(0.04)
                      : Colors.black.withOpacity(0.03),
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
                onChanged: (val) {
                  filteredUsers.value = users.where((user) {
                    final nameMatch = (user.name ?? '').toLowerCase().contains(
                      val.toLowerCase(),
                    );
                    final codeMatch = (user.code ?? '').toLowerCase().contains(
                      val.toLowerCase(),
                    );
                    return nameMatch || codeMatch;
                  }).toList();
                },
              ),
              const SizedBox(height: 16),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.4,
                ),
                child: Obx(
                  () => filteredUsers.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.symmetric(vertical: 40.0),
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.person_search_rounded,
                                  size: 40,
                                  color: isDark
                                      ? Colors.white10
                                      : Colors.black12,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  "No matching operators found",
                                  style: GoogleFonts.plusJakartaSans(
                                    color: isDark
                                        ? Colors.white38
                                        : Colors.black45,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : ListView.separated(
                          shrinkWrap: true,
                          itemCount: filteredUsers.length,
                          separatorBuilder: (context, index) => Divider(
                            height: 1,
                            color: isDark
                                ? Colors.white.withOpacity(0.05)
                                : Colors.black.withOpacity(0.05),
                          ),
                          itemBuilder: (context, index) {
                            final user = filteredUsers[index];
                            return ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 4,
                              ),
                              leading: CircleAvatar(
                                radius: 18,
                                backgroundColor: const Color(
                                  0xFF2AAEB3,
                                ).withOpacity(0.12),
                                child: Text(
                                  (user.name ?? 'U')[0].toUpperCase(),
                                  style: GoogleFonts.plusJakartaSans(
                                    color: const Color(0xFF2AAEB3),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                              title: Text(
                                user.name ?? 'No Name Provided',
                                style: GoogleFonts.plusJakartaSans(
                                  color: isDark
                                      ? Colors.white
                                      : const Color(0xFF1E293B),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: Text(
                                "Operator ID: ${user.code ?? '-'}",
                                style: GoogleFonts.plusJakartaSans(
                                  color: isDark
                                      ? Colors.white38
                                      : Colors.black45,
                                  fontSize: 12,
                                ),
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              onTap: () {
                                onPick(user);
                                Navigator.pop(context);
                              },
                            );
                          },
                        ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
