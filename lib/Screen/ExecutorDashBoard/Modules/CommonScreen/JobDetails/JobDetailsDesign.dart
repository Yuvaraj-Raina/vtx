import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:vtx_new/GlobalWidget/GlobalWidget.dart';

import 'JobDetailsController.dart';

class JobDetailsDesign extends StatefulWidget {
  const JobDetailsDesign({super.key});

  @override
  State<JobDetailsDesign> createState() => _JobDetailsDesignState();
}

class _JobDetailsDesignState extends State<JobDetailsDesign> {

  final JobDetailsController controller = Get.put(
    JobDetailsController(),
  );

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
                  // Job Context Section
                  // Update the Job Context Section
                  GetBuilder<JobDetailsController>(
                    builder: (controller) {
                      return _buildGlassSection(
                        context: context,
                        title: "Job Context",
                        icon: Icons.assignment_outlined,
                        isDark: isDark,
                        children: [
                          _buildDetailRow("Type", controller.jobType.text, isDark),
                          const SizedBox(height: 20),
                          _buildDetailRow("Dealer", controller.dealerName.text, isDark),
                          const SizedBox(height: 20),
                          _buildDetailRow("Manager", controller.branchManagerName.text, isDark),
                          const SizedBox(height: 20),
                          _buildDetailRow("Branch", controller.branchName.text, isDark),
                          const SizedBox(height: 20),
                          _buildDetailRow("Factory Manager", controller.factoryManName.text, isDark),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 30),

// Update the Vehicle & Customer Section
                  GetBuilder<JobDetailsController>(
                    builder: (controller) {
                      return _buildGlassSection(
                        context: context,
                        title: "Vehicle & Customer",
                        icon: Icons.directions_car_filled_outlined,
                        isDark: isDark,
                        children: [
                          // Customer Information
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

                          // Vehicle Details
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
                            isHighlight: true,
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
                  const SizedBox(height: 30),

// Update the Selected Works Section
                  GetBuilder<JobDetailsController>(
                    builder: (controller) {
                      return _buildGlassSection(
                        context: context,
                        title: "Selected Works",
                        icon: Icons.engineering_outlined,
                        isDark: isDark,
                        children: [
                          _buildDetailRow(
                            "Package",
                            controller.packageName.text,
                            isDark,
                          ),
                          const SizedBox(height: 15),
                          _buildDetailRow(
                            "BOM",
                            controller.bomName.value,
                            isDark,
                          ),
                          const SizedBox(height: 15),
                          _buildDetailRow(
                            "Dismantling",
                            controller.isDismantlingSelected.value ? "Yes" : "No",
                            isDark,
                          ),
                          const SizedBox(height: 15),
                          _buildDetailRow(
                            "Painting",
                            controller.isPaintingSelected.value ? "Yes" : "No",
                            isDark,
                          ),
                          const SizedBox(height: 15),
                          _buildDetailRow(
                            "Leather",
                            controller.isLeatherSelected.value ? "Yes" : "No",
                            isDark,
                          ),
                          const SizedBox(height: 15),
                          _buildDetailRow(
                            "Hydro Dipping",
                            controller.isHydrodippingSelected.value ? "Yes" : "No",
                            isDark,
                          ),
                          const SizedBox(height: 15),
                          _buildDetailRow(
                            "ReFitting",
                            controller.isRefittingSelected.value ? "Yes" : "No",
                            isDark,
                          ),
                          const SizedBox(height: 15),
                          _buildDetailRow(
                            "Quality",
                            controller.isQualitySelected.value ? "Yes" : "No",
                            isDark,
                          ),
                        ],
                      );
                    },
                  ),

                  const SizedBox(height: 30),

                  GetBuilder<JobDetailsController>(
                    builder: (controller) {
                      return _buildGlassSection(
                        context: context,
                        title: "Price Details",
                        icon: Icons.attach_money_outlined,
                        isDark: isDark,
                        children: [
                          _buildDetailRow(
                            "Price Type",
                            controller.priceType.text,
                            isDark,
                          ),
                          const SizedBox(height: 15),
                          _buildDetailRow(
                            "Price",
                            controller.priceController.text,
                            isDark,
                          ),
                          const SizedBox(height: 15),
                          _buildDetailRow(
                            "Dealer Commission",
                            controller.DCController.text,
                            isDark,
                          ),
                          const SizedBox(height: 15),
                          _buildDetailRow(
                            "Branch Manager Commission",
                            controller.BMCController.text,
                            isDark,
                          ),
                          const SizedBox(height: 15),
                          _buildDetailRow(
                            "Senior Manager Commission",
                            controller.SMCController.text,
                            isDark,
                          ),
                          const SizedBox(height: 15),
                          _buildDetailRow(
                            "RM Commission",
                            controller.RMCController.text,
                            isDark,
                          ),
                          const SizedBox(height: 15),
                          _buildDetailRow(
                            "Manager Commission",
                            controller.MCController.text,
                            isDark,
                          ),
                          const SizedBox(height: 15),
                          _buildDetailRow(
                            "Other Commission",
                            controller.OCController.text,
                            isDark,
                          ),
                          const SizedBox(height: 15),
                          _buildDetailRow(
                            "Net Amount",
                            controller.netAmount.text,
                            isDark,
                          ),
                        ],
                      );
                    },
                  ),

                  const SizedBox(height: 30),
                  GetBuilder<JobDetailsController>(
                    builder: (controller) {
                      final grouped = controller.groupedAttachments;

                      return _buildGlassSection(
                        context: context,
                        title: "Attachments",
                        icon: Icons.attachment_rounded,
                        isDark: isDark,
                        children: [
                          if (controller.attachmentList.isEmpty)
                            Center(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 24),
                                child: Text(
                                  "No attachments available",
                                  style: GoogleFonts.plusJakartaSans(
                                    color: Colors.grey[500],
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            )
                          else
                            ...grouped.entries.map((entry) {
                              final stageName = entry.key;
                              final attachmentsInStage = entry.value;

                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Modern Stage Header with a subtle pill/accent
                                  Padding(
                                    padding: const EdgeInsets.fromLTRB(4, 12, 4, 8),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 8,
                                          height: 8,
                                          decoration: BoxDecoration(
                                            color: _primaryTeal,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          stageName.isEmpty ? "General" : stageName,
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 13,
                                            fontWeight: FontWeight.bold,
                                            color: _primaryTeal,
                                            letterSpacing: 0.5,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  // Attachments List for this stage
                                  ...attachmentsInStage.map((attachment) {
                                    return Container(
                                      margin: const EdgeInsets.only(bottom: 10),
                                      decoration: BoxDecoration(
                                        color: isDark ? Colors.white.withOpacity(0.04) : Colors.white,
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(
                                          color: isDark ? Colors.white10 : Colors.grey[200]!,
                                        ),
                                        boxShadow: isDark
                                            ? []
                                            : [
                                          BoxShadow(
                                            color: Colors.black.withOpacity(0.02),
                                            blurRadius: 8,
                                            offset: const Offset(0, 2),
                                          ),
                                        ],
                                      ),
                                      child: Material(
                                        color: Colors.transparent,
                                        borderRadius: BorderRadius.circular(16),
                                        child: InkWell(
                                          borderRadius: BorderRadius.circular(16),
                                          onTap: () => controller.viewImage(attachment.attachUrl),
                                          child: Padding(
                                            padding: const EdgeInsets.all(10),
                                            child: Row(
                                              children: [
                                                // Image Preview Thumbnail
                                                ClipRRect(
                                                  borderRadius: BorderRadius.circular(12),
                                                  child: SizedBox(
                                                    width: 56,
                                                    height: 56,
                                                    child: Image.network(
                                                      attachment.attachUrl,
                                                      fit: BoxFit.cover,
                                                      loadingBuilder: (context, child, loadingProgress) {
                                                        if (loadingProgress == null) return child;
                                                        return Container(
                                                          color: _primaryTeal.withOpacity(0.08),
                                                          child: Center(
                                                            child: SizedBox(
                                                              width: 16,
                                                              height: 16,
                                                              child: CircularProgressIndicator(
                                                                strokeWidth: 2,
                                                                valueColor: AlwaysStoppedAnimation<Color>(_primaryTeal),
                                                              ),
                                                            ),
                                                          ),
                                                        );
                                                      },
                                                      errorBuilder: (context, error, stackTrace) {
                                                        return Container(
                                                          color: _primaryTeal.withOpacity(0.08),
                                                          child: Icon(
                                                            Icons.broken_image_rounded,
                                                            color: _primaryTeal,
                                                            size: 20,
                                                          ),
                                                        );
                                                      },
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(width: 12),
                                                // Details section
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                    children: [
                                                      Text(
                                                        "Doc Entry: ${attachment.docEntry}",
                                                        style: GoogleFonts.plusJakartaSans(
                                                          fontSize: 13,
                                                          fontWeight: FontWeight.w700,
                                                          color: isDark ? Colors.white : _navyDark,
                                                        ),
                                                      ),
                                                      const SizedBox(height: 4),
                                                      Row(
                                                        children: [
                                                          Icon(
                                                            Icons.person_outline_rounded,
                                                            size: 12,
                                                            color: Colors.grey[500],
                                                          ),
                                                          const SizedBox(width: 4),
                                                          Text(
                                                            attachment.user,
                                                            style: GoogleFonts.plusJakartaSans(
                                                              fontSize: 12,
                                                              color: Colors.grey[500],
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                // Action Button Indicator
                                                Container(
                                                  padding: const EdgeInsets.all(8),
                                                  decoration: BoxDecoration(
                                                    color: _primaryTeal.withOpacity(0.08),
                                                    shape: BoxShape.circle,
                                                  ),
                                                  child: Icon(
                                                    Icons.fullscreen_rounded,
                                                    size: 18,
                                                    color: _primaryTeal,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  }),
                                  const SizedBox(height: 4),
                                ],
                              );
                            }).toList(),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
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
          "Job Detail",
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
                      "Job Card Entry : ${controller.DocEntry.value}",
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
            value.isEmpty ? "—" : value,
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

  Widget _buildInfoTile({
    required String label,
    required String value,
    required IconData icon,
    required bool isDark,
    bool isHighlight = false,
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
}