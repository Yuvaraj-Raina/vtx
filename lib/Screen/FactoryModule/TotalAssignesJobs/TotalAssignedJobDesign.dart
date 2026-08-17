import 'package:flutter/cupertino.dart';
import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:vtx_new/AppData/Routes.dart';
import 'package:vtx_new/GlobalWidget/GlobalWidget.dart';
import 'package:vtx_new/Model/Model.dart';
import 'package:vtx_new/Screen/FactoryModule/TotalAssignesJobs/TotalAssignedJobController.dart';

class TotalAssignedJobDesign extends StatefulWidget {
  const TotalAssignedJobDesign({super.key});

  @override
  State<TotalAssignedJobDesign> createState() => _TotalAssignedJobDesignState();
}

class _TotalAssignedJobDesignState extends State<TotalAssignedJobDesign> {
  final TotalAssignedJobController controller = Get.put(TotalAssignedJobController());
  @override
  Widget build(BuildContext context) {
    final isDark = Get.isDarkMode;

    return Scaffold(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      body: Stack(
        children: [
          Obx(
            () => RefreshIndicator(
              onRefresh: controller.refreshJobs,
              child: controller.jobs.isEmpty
                  ? ListView(
                      padding: const EdgeInsets.fromLTRB(20, 180, 20, 100),
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [GlobalWidget.buildEmptyState(context, isDark)],
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 180, 20, 100),
                      physics:
                          const AlwaysScrollableScrollPhysics(), // 👈 IMPORTANT
                      itemCount: controller.jobs.length,
                      itemBuilder: (context, index) =>
                          _buildJobCard(controller.jobs[index], isDark),
                    ),
            ),
          ),

          _buildPremiumHeader(context, isDark),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: _buildFloatingFilter(context),
    );
  }

  Widget _buildPremiumHeader(BuildContext context, bool isDark) {
    return ClipRRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: EdgeInsets.only(
            top: MediaQuery.of(context).padding.top + 10,
            bottom: 20,
          ),
          decoration: BoxDecoration(
            color: context.theme.scaffoldBackgroundColor.withOpacity(0.7),
            border: Border(
              bottom: BorderSide(
                color: isDark ? Colors.white10 : Colors.grey[200]!,
              ),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Active Jobs",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    _notificationIcon(isDark),
                  ],
                ),
              ),
              const SizedBox(height: 15),
              _buildTopSearchBar(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildJobCard(JobCardModel job, bool isDark) {
    return GestureDetector(
      onTap: () => _showActionDialog(job, isDark),
      child: Container(
        margin: const EdgeInsets.only(bottom: 25),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: isDark ? Colors.black45 : Colors.black.withOpacity(0.06),
              blurRadius: 24,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: Stack(
            children: [
              Container(
                color: isDark ? const Color(0xFF1E293B) : Colors.white,
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _statusChip(job.status),
                        const Spacer(),
                        Text(
                          "DocNum : ${job.docNum}",
                          style: GoogleFonts.jetBrainsMono(
                            color: Colors.grey[500],
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text(
                      "CARMODEL : " + job.carMake.toUpperCase(),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        color: const Color(0xFF2AAEB3),
                        fontWeight: FontWeight.w800,
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 15),
                    _buildInfoTile(
                      icon: Icons.calendar_month,
                      label: "JOB DATE",
                      value: job.date,
                      isDark: isDark,
                    ),
                    const SizedBox(height: 15),

                    // Primary Info Row: Chassis Number
                    _buildInfoTile(
                      icon: Icons.qr_code_scanner_rounded,
                      label: "CHASSIS",
                      value: job.chasisNo,
                      isDark: isDark,
                    ),

                    const SizedBox(height: 15),

                    // Secondary Info Row: Plate & Emirate ID
                    Row(
                      children: [
                        Expanded(
                          child: _buildInfoTile(
                            icon: Icons.directions_car_filled_rounded,
                            label: "PLATE",
                            value: job.carPlateNo,
                            isDark: isDark,
                          ),
                        ),
                        // const SizedBox(width: 10),
                        // Expanded(
                        //   child: _buildInfoTile(
                        //     icon: Icons.badge_rounded,
                        //     label: "EMIRATE ID",
                        //     value: job.emirateId,
                        //     isDark: isDark,
                        //   ),
                        // ),
                      ],
                    ),

                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 20),
                      child: Divider(height: 1, thickness: 0.5),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [_userAvatarGroup(job.dealerName, isDark)],
                    ),
                  ],
                ),
              ),
              Positioned(
                top: 0,
                left: 0,
                bottom: 0,
                child: Container(width: 5, color: const Color(0xFF2AAEB3)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoTile({
    required IconData icon,
    required String label,
    required String value,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withOpacity(0.03) : Colors.grey[50],
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: isDark ? Colors.white.withOpacity(0.05) : Colors.transparent,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: const Color(0xFF2AAEB3).withOpacity(0.7)),
          const SizedBox(width: 8),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 8,
                    fontWeight: FontWeight.w800,
                    color: Colors.grey[500],
                    letterSpacing: 0.5,
                  ),
                ),
                Text(
                  value,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white70 : Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showActionDialog(dynamic job, bool isDark) {
    Get.dialog(
      BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Center(
          // Wrap the content in Material so InkWell works
          child: Material(
            color: Colors.transparent,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 30),
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF1E293B).withOpacity(0.95)
                    : Colors.white.withOpacity(0.9),
                borderRadius: BorderRadius.circular(35),
                border: Border.all(
                  color: isDark
                      ? Colors.white.withOpacity(0.1)
                      : Colors.black.withOpacity(0.05),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(isDark ? 0.5 : 0.1),
                    blurRadius: 30,
                    offset: const Offset(0, 15),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(28.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 20),
                      decoration: BoxDecoration(
                        color: Colors.grey.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: const Color(0xFF2AAEB3).withOpacity(0.15),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const Icon(
                          Icons.auto_awesome_motion_rounded,
                          color: Color(0xFF2AAEB3),
                          size: 40,
                        ),
                      ],
                    ),
                    const SizedBox(height: 25),
                    Text(
                      "Job Actions",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                        color: isDark ? Colors.white : const Color(0xFF1E293B),
                      ),
                    ),
                    const SizedBox(height: 8),
                    RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        style: GoogleFonts.plusJakartaSans(
                          color: Colors.grey[500],
                          fontSize: 14,
                        ),
                        children: [
                          const TextSpan(text: "Manage details for "),
                          TextSpan(
                            text: "DocNum ${job.docNum}",
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF2AAEB3),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 35),
                    Row(
                      children: [
                        Expanded(
                          child: _dialogButton(
                            label: "View",
                            icon: Icons.visibility_outlined,
                            isPrimary: false,
                            isDark: isDark,
                            onTap: () {
                              Get.back();
                              Get.toNamed(
                                AppRoutes.viewjob,
                                arguments: {
                                  "status": controller.jobType.value,
                                  "docEntry": job.docEntry,
                                  "docNum": job.docNum,
                                },
                              );
                            },
                          ),
                        ),

                        Obx(() {
                          if (controller.jobType.value == 'C') {
                            return const SizedBox();
                          }

                          return Expanded(
                            child: _dialogButton(
                              label: "Open",
                              icon: Icons.rocket_launch_rounded,
                              isPrimary: true,
                              isDark: isDark,
                              onTap: () {
                                Get.back();
                                Get.toNamed(
                                  AppRoutes.dismantlingdetails,
                                  arguments: {
                                    "status": controller.jobType.value,
                                    "docEntry": job.docEntry,
                                  },
                                );
                              },
                            ),
                          );
                        }),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      transitionCurve: Curves.easeInOutBack,
      transitionDuration: const Duration(milliseconds: 500),
    );
  }

  Widget _dialogButton({
    required String label,
    required IconData icon,
    required bool isPrimary,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: isPrimary
              ? const LinearGradient(
                  colors: [Color(0xFF2AAEB3), Color(0xFF1E9B9F)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: !isPrimary
              ? (isDark ? Colors.white.withOpacity(0.05) : Colors.grey[100])
              : null,
          boxShadow: isPrimary
              ? [
                  BoxShadow(
                    color: const Color(0xFF2AAEB3).withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ]
              : [],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: isPrimary
                  ? Colors.white
                  : (isDark ? Colors.white70 : Colors.black87),
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w700,
                fontSize: 15,
                color: isPrimary
                    ? Colors.white
                    : (isDark ? Colors.white70 : Colors.black87),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _userAvatarGroup(String name, bool isDark) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [Color(0xFF2AAEB3), Color(0xFF1E293B)],
            ),
          ),
          child: const Icon(
            Icons.person_rounded,
            size: 16,
            color: Colors.white,
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(
          width: 250,
          child: Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }

  Widget _notificationIcon(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: isDark ? Colors.white10 : Colors.grey[200]!),
      ),
      child: const Icon(Icons.notifications_none_rounded, size: 20),
    );
  }

  Widget _statusChip(String status) {
    Color baseColor;
    String displayText = status.toUpperCase();

    switch (status) {
      case "Open":
        baseColor = const Color(0xFFFF9F43); // Orange
        break;

      case "Accepted":
        baseColor = const Color(0xFF00CFE8); // Blue
        break;

      case "Started":
        baseColor = const Color(0xFF7367F0); // Purple
        break;

      case "Completed":
        baseColor = const Color(0xFF28C76F); // Green
        break;

      case "Delivered":
        baseColor = const Color(0xFF1B5E20); // Dark Green
        break;

      default:
        baseColor = const Color(0xFF6C757D); // Grey
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: baseColor.withOpacity(0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        displayText,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: baseColor,
        ),
      ),
    );
  }

  Widget _buildTopSearchBar() {
    final isDark = Get.isDarkMode;
    // REMOVE the Positioned widget here
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
      ), // Use Padding instead of Positioned offsets
      child: Container(
        height: 55,
        decoration: BoxDecoration(
          color: isDark
              ? const Color(0xFF1E293B).withOpacity(0.9)
              : Colors.white.withOpacity(0.9),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark ? Colors.white10 : Colors.grey[200]!,
          ),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20),
          ],
        ),
        child: TextField(
          // onChanged: (val) => controller.searchQuery.value = val,
          onChanged: (val) => controller.filterJobs(val),
          decoration: InputDecoration(
            hintText: "Search by Car, Model, or ID...",
            hintStyle: GoogleFonts.plusJakartaSans(
              fontSize: 14,
              color: Colors.grey,
            ),
            prefixIcon: const Icon(
              Icons.search_rounded,
              color: Color(0xFF2AAEB3),
            ),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(vertical: 15),
          ),
        ),
      ),
    );
  }

  Widget _buildFloatingFilter(BuildContext context) {
    return FloatingActionButton.extended(
      onPressed: () => _showFilterSheet(context),
      backgroundColor: const Color(0xFF1E293B),
      icon: const Icon(
        Icons.calendar_month_rounded,
        color: Colors.white,
        size: 20,
      ),
      label: Text(
        "Filter Date",
        style: GoogleFonts.plusJakartaSans(
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }

  void _showFilterSheet(BuildContext context) {
    final isDark = Get.isDarkMode;

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF0F172A) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Select Date Range",
              style: GoogleFonts.plusJakartaSans(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: isDark ? Colors.white : const Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                // FROM DATE TILE
                Expanded(
                  child: _dateTile(
                    context,
                    "From Date",
                    controller.startDate,
                    Icons.login_rounded,
                    const Color(0xFF2AAEB3),
                    () async {
                      DateTime? picked = await _showCustomDatePicker(context);
                      if (picked != null) {
                        controller.startDate.value = picked;
                        // Validation: If 'To Date' is now before 'From Date', reset it
                        if (controller.endDate.value != null &&
                            controller.endDate.value!.isBefore(picked)) {
                          controller.endDate.value = null;
                        }
                      }
                    },
                  ),
                ),
                const SizedBox(width: 15),
                // TO DATE TILE
                Expanded(
                  child: _dateTile(
                    context,
                    "To Date",
                    controller.endDate,
                    Icons.logout_rounded,
                    const Color(0xFF1E293B),
                    () async {
                      if (controller.startDate.value == null) {
                        GlobalWidget.showWarning(
                          title: "Notice",
                          message: "Please select a 'From Date' first",
                        );

                        return;
                      }
                      DateTime? picked = await _showCustomDatePicker(
                        context,
                        firstDateOverride:
                            controller.startDate.value, // Constraint
                        initialDateOverride: controller.startDate.value,
                      );
                      if (picked != null) controller.endDate.value = picked;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 30),
            // APPLY BUTTON
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2AAEB3),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: () {
                  Get.back();
                  controller.loadJobs(controller.jobType.value);
                },
                child: Text(
                  "Apply Filters",
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<DateTime?> _showCustomDatePicker(
    BuildContext context, {
    DateTime? firstDateOverride,
    DateTime? initialDateOverride,
  }) async {
    final isDark = Get.isDarkMode;
    DateTime first = firstDateOverride ?? DateTime(2020);
    DateTime initial = initialDateOverride ?? DateTime.now();

    if (initial.isBefore(first)) initial = first;

    return await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: first,
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            brightness: isDark ? Brightness.dark : Brightness.light,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF2AAEB3),
              brightness: isDark ? Brightness.dark : Brightness.light,
              primary: const Color(0xFF2AAEB3),
              onPrimary: Colors.white,
              surface: isDark ? const Color(0xFF1E293B) : Colors.white,
              onSurface: isDark ? Colors.white : const Color(0xFF1E293B),
            ),
            dialogBackgroundColor: isDark
                ? const Color(0xFF1E293B)
                : Colors.white,
          ),
          child: child!,
        );
      },
    );
  }

  Widget _dateTile(
    BuildContext context,
    String label,
    Rxn<DateTime> dateObs,
    IconData icon,
    Color accentColor,
    VoidCallback onTap,
  ) {
    final isDark = Get.isDarkMode;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Obx(() {
        bool hasDate = dateObs.value != null;
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey[50],
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: hasDate
                  ? accentColor.withOpacity(0.5)
                  : (isDark ? Colors.white10 : Colors.grey[200]!),
              width: 1.5,
            ),
          ),
          child: Row(
            children: [
              Icon(icon, size: 18, color: hasDate ? accentColor : Colors.grey),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Colors.grey[500],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      hasDate
                          ? "${dateObs.value!.day}/${dateObs.value!.month}/${dateObs.value!.year}"
                          : "Select Date",
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                        color: isDark ? Colors.white : const Color(0xFF1E293B),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}
