import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:vtx_new/GlobalWidget/GlobalWidget.dart';

import '../../../Model/Model.dart';
import 'CreateJobController.dart';

class CreateJobDesign extends StatefulWidget {
  const CreateJobDesign({super.key});

  @override
  State<CreateJobDesign> createState() => _CreateJobDesignState();
}

class _CreateJobDesignState extends State<CreateJobDesign> {
  final CreateJobController controller = Get.put(CreateJobController());

  static const Color _primaryTeal = Color(0xFF2AAEB3);
  static const Color _navyDark = Color(0xFF1E293B);

  @override
  Widget build(BuildContext context) {
    final isDark = Get.isDarkMode;

    // Theme-based background colors
    final bgColor = isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9);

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
                  // --- SECTION 1: JOB CONTEXT ---
                  GetBuilder<CreateJobController>(
                    builder: (controller) {
                      return _buildGlassSection(
                        context: context,
                        title: "Job Context",
                        icon: Icons.assignment_outlined,
                        isDark: isDark,
                        children: [
                          _buildSearchSelectTile(
                            label: "Type",
                            currentValue: controller.jobType.text,
                            icon: Icons
                                .category_rounded, // 🌟 Category identifier
                            isDark: isDark,
                            onTap: () => _showSearchModal(
                              context,
                              controller.typeList,
                              isDark,
                              (selectedUser) {
                                Navigator.pop(context);
                                controller.updateType(selectedUser);
                              },
                            ),
                          ),
                          const SizedBox(height: 16),

                          _buildSearchSelectTile(
                            label: "Dealer",
                            currentValue: controller.dealerName.text,
                            icon: Icons
                                .business_center_rounded, // 🌟 Professional business anchor
                            isDark: isDark,
                            onTap: () => _showSearchModal(
                              context,
                              controller.dealersList,
                              isDark,
                              (selectedUser) {
                                Navigator.pop(context);
                                controller.updateDealer(selectedUser);
                              },
                            ),
                          ),
                          const SizedBox(height: 16),

                          _buildSearchSelectTile(
                            label: "Branch",
                            currentValue: controller.branchName.text,
                            icon: Icons
                                .domain_rounded, // 🌟 Operational hub building icon
                            isDark: isDark,
                            onTap: () => _showSearchModal(
                              context,
                              controller.branchesList,
                              isDark,
                              (selectedUser) {
                                Navigator.pop(context);
                                controller.updateBranch(selectedUser);
                              },
                            ),
                          ),
                          const SizedBox(height: 16),

                          _buildSearchSelectTile(
                            label: "Factory Manager",
                            currentValue: controller.factoryManName.text,
                            icon: Icons
                                .manage_accounts_rounded, // 🌟 Distinct executive oversight icon
                            isDark: isDark,
                            onTap: () => _showSearchModal(
                              context,
                              controller.fmList,
                              isDark,
                              (selectedUser) {
                                Navigator.pop(context);
                                controller.updateFM(selectedUser);
                              },
                            ),
                          ),
                        ],
                      );
                    },
                  ),

                  const SizedBox(height: 20),

                  // --- SECTION 2: VEHICLE & CUSTOMER DETAILS ---
                  GetBuilder<CreateJobController>(
                    builder: (controller) {
                      return _buildGlassSection(
                        context: context,
                        title: "Vehicle & Customer",
                        icon: Icons.directions_car_filled_outlined,
                        isDark: isDark,
                        children: [
                          // --- Sub Section 1: Customer Profile ---
                          _buildSectionHeader(
                            "Customer Information",
                            Icons.person_outline_rounded,
                            isDark,
                          ),
                          _buildInfoTile(
                            label: "Customer Name",
                            controller: controller.cusNameController,
                            icon: Icons
                                .badge_outlined, // 🌟 Identity/Profile badge
                            isDark: isDark,
                          ),
                          const SizedBox(height: 15),
                          _buildInfoTile(
                            label: "Contact",
                            controller: controller.cusNoController,
                            icon: Icons
                                .contact_phone_rounded, // 🌟 Distinctive communication context
                            isDark: isDark,
                            keyboardType: TextInputType.number,
                          ),
                          const SizedBox(height: 15),
                          _buildInfoTile(
                            label: "Reference Number",
                            controller: controller.cusRefNoController,
                            icon: Icons
                                .receipt_long_rounded, // 🌟 Clear financial ledger artifact
                            isDark: isDark,
                          ),

                          const SizedBox(height: 24),

                          // --- Sub Section 2: Vehicle Specs ---
                          _buildSectionHeader(
                            "Vehicle Details",
                            Icons.minor_crash_rounded,
                            isDark,
                          ),
                          const SizedBox(height: 15),
                          _buildSearchSelectTile(
                            label: "Car Make",
                            currentValue: controller.carMake.text,
                            icon: Icons
                                .branding_watermark_rounded, // 🌟 Automotive OEM identifier
                            isDark: isDark,
                            onTap: () => _showSearchModal(
                              context,
                              controller.carMakeList,
                              isDark,
                              (selectedUser) {
                                Navigator.pop(context);
                                controller.updateCarMake(selectedUser);
                              },
                            ),
                          ),
                          const SizedBox(height: 15),
                          _buildSearchSelectTile(
                            label: "Car Model",
                            currentValue: controller.carModel.text,
                            icon: Icons
                                .car_repair_rounded, // 🌟 Physical profile silhouette
                            isDark: isDark,
                            onTap: () => _showSearchModal(
                              context,
                              controller.carModelList,
                              isDark,
                              (selectedUser) {
                                controller.updateCarModel(selectedUser);
                              },
                            ),
                          ),
                          const SizedBox(height: 15),
                          _buildInfoTile(
                            label: "Plate Code",
                            controller: controller.plateCodeController,
                            icon: Icons
                                .pin_rounded, // 🌟 Clean region marker identifier
                            isDark: isDark,
                          ),
                          const SizedBox(height: 15),
                          _buildInfoTile(
                            label: "Plate Num",
                            controller: controller.plateNumController,
                            icon: Icons
                                .g_translate_rounded, // 🌟 Visual representation for alphanumeric plates
                            isDark: isDark,
                          ),
                          const SizedBox(height: 15),
                          _buildInfoTile(
                            label: "Chassis Number",
                            controller: controller.chassisController,
                            icon: Icons
                                .fingerprint_rounded, // 🌟 Retained premium unique identifier signature
                            isDark: isDark,
                            isHighlight: true,
                            maxLength: 18,
                            onChanged: (val) {
                              controller.update();
                            },
                          ),
                          const SizedBox(height: 15),
                          _buildInfoTile(
                            label: "Mileage (KM)",
                            controller: controller.mileageController,
                            icon: Icons
                                .speed, // 🌟 Standard cluster telemetry icon
                            isDark: isDark,
                            keyboardType: TextInputType.number,
                          ),
                          const SizedBox(height: 15),
                          _buildInfoTile(
                            label: "VSB",
                            controller: controller.vsbController,
                            icon: Icons.verified_user_outlined,
                            isDark: isDark,
                          ),
                        ],
                      );
                    },
                  ),

                  const SizedBox(height: 20),

                  // --- SECTION 3: WORK TYPE CHECKLIST ---
                  _buildGlassSection(
                    context: context,
                    title: "Select Works",
                    icon: Icons.engineering_outlined,
                    isDark: isDark,
                    children: [
                      Obx(() {
                        final _ = controller.packageCode.value;

                        return _buildSearchSelectTile(
                          label: "Package",
                          currentValue: controller.packageName.text,
                          icon: Icons.shopping_bag_rounded,
                          isDark: isDark,
                          onTap: () => _showSearchModalPack(
                            context,
                            controller.jobDetailsList,
                            isDark,
                            (selectedUser) {
                              Navigator.pop(context);
                              controller.updatePack(selectedUser);
                            },
                          ),
                        );
                      }),
                      const SizedBox(height: 16),

                      _buildTaskCard(
                        context: context,
                        label: "Dismantling",
                        icon: Icons.hardware_rounded,
                        stateVariable: controller.isDismantlingSelected,
                        isDark: isDark,
                      ),
                      _buildTaskCard(
                        context: context,
                        label: "Painting",
                        icon: Icons.imagesearch_roller_rounded,
                        stateVariable: controller.isPaintingSelected,
                        isDark: isDark,
                      ),
                      _buildTaskCard(
                        context: context,
                        label: "Leather",
                        icon: Icons.airline_seat_recline_extra_rounded,
                        stateVariable: controller.isLeatherSelected,
                        isDark: isDark,
                      ),
                      _buildTaskCard(
                        context: context,
                        label: "Hydro Dipping",
                        icon: Icons.opacity_rounded,
                        stateVariable: controller.isHydrodippingSelected,
                        isDark: isDark,
                      ),
                      _buildTaskCard(
                        context: context,
                        label: "ReFitting",
                        icon: Icons.handyman_rounded,
                        stateVariable: controller.isRefittingSelected,
                        isDark: isDark,
                      ),
                      _buildTaskCard(
                        context: context,
                        label: "Quality",
                        icon: Icons.fact_check_rounded,
                        stateVariable: controller.isQualitySelected,
                        isDark: isDark,
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  GetBuilder<CreateJobController>(
                    builder: (controller) {
                      return _buildGlassSection(
                        context: context,
                        title: "Job Context",
                        icon: Icons.assignment_outlined,
                        isDark: isDark,
                        children: [
                          _buildSearchSelectTile(
                            label: "Price Type",
                            currentValue: controller.priceType.text,
                            icon: Icons.attach_money_outlined,
                            isDark: isDark,
                            onTap: () => _showSearchModal(
                              context,
                              controller.priceList,
                              isDark,
                              (selectedUser) {
                                controller.priceListType(selectedUser);
                              },
                            ),
                          ),
                          const SizedBox(height: 15),

                          Obx(() {
                            return controller.priceCode == "P"
                                ? Column(
                                    children: [
                                      _buildInfoTile(
                                        label: "Price",
                                        controller: controller.priceController,
                                        icon: Icons.pin_rounded,
                                        isDark: isDark,
                                        isEnabled: false,
                                      ),
                                      const SizedBox(height: 15),
                                      _PriceCard(context, isDark: isDark),
                                    ],
                                  )
                                : Column(
                                    children: [
                                      _buildInfoTile(
                                        label: "Price",
                                        controller: controller.priceController,
                                        icon: Icons.pin_rounded,
                                        isDark: isDark,
                                        keyboardType: TextInputType.number,
                                      ),
                                      const SizedBox(height: 15),
                                    ],
                                  );
                          }),
                        ],
                      );
                    },
                  ),

                  const SizedBox(height: 20),
                  _buildGlassSection(
                    context: context,
                    title: "Others",
                    icon: Icons.textsms_rounded,
                    isDark: isDark,
                    children: [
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
                ],
              ),
            ),
          ),
        ],
      ),
      bottomSheet: _buildBottomActions(context, isDark),
    );
  }

  Widget _PriceCard(BuildContext context, {required bool isDark}) {
    return Container(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoTile(
            label: "Dealer Commission",
            controller: controller.DCController,
            icon: Icons.pin_rounded,
            isDark: isDark,
            isEnabled: false,
          ),
          const SizedBox(height: 15),
          _buildInfoTile(
            label: "Branch Manager Commission",
            controller: controller.BMCController,
            icon: Icons.pin_rounded,
            isDark: isDark,
            isEnabled: false,
          ),
          const SizedBox(height: 15),
          _buildInfoTile(
            label: "Senior Manager Commission",
            controller: controller.SMCController,
            icon: Icons.pin_rounded,
            isDark: isDark,
            isEnabled: false,
          ),
          const SizedBox(height: 15),
          _buildInfoTile(
            label: "RM Commission",
            controller: controller
                .RMCController, // TODO: Update to RMController if available
            icon: Icons.pin_rounded,
            isDark: isDark,
            isEnabled: false,
          ),
          const SizedBox(height: 15),
          _buildInfoTile(
            label: "Manager Commission",
            controller: controller
                .MCController, // TODO: Update to ManagerController if available
            icon: Icons.pin_rounded,
            isDark: isDark,
            isEnabled: false,
          ),
          const SizedBox(height: 15),
          _buildInfoTile(
            label: "Other Commission",
            controller: controller
                .OCController, // TODO: Update to OtherController if available
            icon: Icons.pin_rounded,
            isDark: isDark,
            isEnabled: false,
          ),
        ],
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
          "Create Job",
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

  Widget _buildInfoTile({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    required bool isDark,
    bool isHighlight = false,
    bool isEnabled = true, // 🔹 Added parameter (Default is true / editable)
    TextInputType keyboardType = TextInputType.text,
    Function(String)? onChanged,
    int? maxLength,
  }) {
    final Color primaryColor = const Color(0xFF0D9488);

    final bool isInvalid =
        maxLength != null &&
        controller.text.isNotEmpty &&
        controller.text.length != maxLength;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withOpacity(0.05) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isInvalid
              ? Colors.redAccent
              : (isHighlight
                    ? primaryColor.withOpacity(0.5)
                    : (isDark ? Colors.white10 : Colors.grey[200]!)),
          width: (isHighlight || isInvalid) ? 1.5 : 1,
        ),
        boxShadow: [
          if (!isDark)
            BoxShadow(
              color: isInvalid
                  ? Colors.red.withOpacity(0.01)
                  : Colors.black.withOpacity(0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: isInvalid
                ? Colors.red.withOpacity(0.1)
                : primaryColor.withOpacity(0.1),
            child: Icon(
              icon,
              color: isInvalid ? Colors.redAccent : primaryColor,
              size: 16,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      label.toUpperCase(),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                        color: isInvalid ? Colors.redAccent : Colors.grey[500],
                      ),
                    ),
                    if (maxLength != null)
                      Text(
                        "${controller.text.length}/$maxLength",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: isInvalid
                              ? Colors.redAccent
                              : Colors.grey[400],
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                TextField(
                  controller: controller,
                  enabled: isEnabled, // 🔹 Controls editability here
                  keyboardType: keyboardType,
                  inputFormatters: [
                    if (maxLength != null)
                      LengthLimitingTextInputFormatter(maxLength),
                  ],
                  onChanged: (val) {
                    if (onChanged != null) onChanged(val);
                  },
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    // Dim the text slightly if disabled
                    color: isEnabled
                        ? (isDark ? Colors.white : const Color(0xFF1E293B))
                        : Colors.grey,
                  ),
                  decoration: InputDecoration(
                    hintText: "Enter $label",
                    hintStyle: TextStyle(color: Colors.grey[400]),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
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
        btnText = "Create Job";
        btnColor = const Color(0xFF3B82F6);
        btnIcon = Icons.assignment_turned_in_rounded;
      } else if (status == "A") {
        btnText = "Update Work";
        btnColor = const Color(0xFF8B5CF6);
        btnIcon = Icons.play_circle_fill_rounded;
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
    required bool isDark,
  }) {
    const Color activeTeal = Color(0xFF2AAEB3);

    return Obx(() {
      final bool isChecked = stateVariable.value;

      return AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 20),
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
        child: Theme(
          data: Theme.of(context).copyWith(
            splashColor: Colors.transparent,
            highlightColor: Colors.transparent,
          ),
          child: CheckboxListTile(
            value: isChecked,
            onChanged: (bool? value) {
              stateVariable.value = value ?? false;
            },
            controlAffinity: ListTileControlAffinity.trailing,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 2,
            ),
            activeColor: activeTeal,
            checkboxShape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),

            /// 🔹 UI Content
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
                    fontWeight: isChecked ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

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
                                  "No matching found",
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
                                "Code : ${user.code ?? '-'}",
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

  void _showSearchModalPack(
    BuildContext context,
    List<JobDetailsModel> users,
    bool isDark,
    Function(JobDetailsModel) onPick,
  ) {
    final filteredUsers = <JobDetailsModel>[...users].obs;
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
                                  "No matching found",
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
                                "Code : ${user.code ?? '-'}",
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
                                // Navigator.pop(context);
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

  Widget _buildSearchSelectTile({
    required String label,
    required String currentValue,
    required IconData icon,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    final Color primaryColor = const Color(0xFF0D9488);
    final bool hasValue = currentValue.isNotEmpty;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isDark ? Colors.white.withOpacity(0.05) : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isDark ? Colors.white10 : Colors.grey[200]!,
          ),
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
                    hasValue ? currentValue : "Tap to search $label...",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: hasValue ? FontWeight.w700 : FontWeight.w500,
                      color: hasValue
                          ? (isDark ? Colors.white : const Color(0xFF1E293B))
                          : Colors.grey[400],
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.search_rounded,
              size: 18,
              color: isDark ? Colors.white38 : Colors.grey[400],
            ),
          ],
        ),
      ),
    );
  }
}
