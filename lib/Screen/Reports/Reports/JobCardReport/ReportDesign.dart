import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:vtx_new/GlobalWidget/GlobalWidget.dart';
import 'ReportController.dart';

class ReportDesign extends StatefulWidget {
  const ReportDesign({super.key});

  @override
  State<ReportDesign> createState() => _ReportDesignState();
}

class _ReportDesignState extends State<ReportDesign> {

  final ReportController controller = Get.put(ReportController());

  @override
  Widget build(BuildContext context) {
    final ReportController controller = Get.put(
      ReportController(),
    );
    final isDark = Get.isDarkMode;
    final Color accent = const Color(0xFF2AAEB3);
    final Color bg = isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9);

    return Scaffold(
      backgroundColor: bg,
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          // 1. DYNAMIC MESH BACKGROUND
          _buildMeshBackground(accent, isDark),

          Column(
            children: [
              _buildPremiumHeader(context, isDark, accent),
              Expanded(
                child: RefreshIndicator(
                  backgroundColor: isDark
                      ? const Color(0xFF1E293B)
                      : Colors.white,
                  color: accent,
                  displacement: 80,
                  onRefresh: () async {
                    controller.jobReports.clear();
                    controller.filteredReports.clear();

                    String fromDate = controller.startDate.value != null
                        ? "${controller.startDate.value!.year}-${controller.startDate.value!.month.toString().padLeft(2, '0')}-${controller.startDate.value!.day.toString().padLeft(2, '0')}"
                        : "";

                    String toDate = controller.endDate.value != null
                        ? "${controller.endDate.value!.year}-${controller.endDate.value!.month.toString().padLeft(2, '0')}-${controller.endDate.value!.day.toString().padLeft(2, '0')}"
                        : "";

                    controller.loadDatas(fromDate, toDate);

                  },
                  child: Obx(
                        () => AnimationLimiter(
                      child: ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 120),
                        physics: const BouncingScrollPhysics(
                          parent: AlwaysScrollableScrollPhysics(),
                        ),
                        itemCount: controller.filteredReports.length,
                        itemBuilder: (context, index) {
                          final report = controller.filteredReports[index];
                          return AnimationConfiguration.staggeredList(
                            position: index,
                            duration: const Duration(milliseconds: 600),
                            child: SlideAnimation(
                              verticalOffset: 50.0,
                              child: FadeInAnimation(
                                child: _buildGlassJobCard(
                                  report,
                                  accent,
                                  isDark,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),

          // 2. SEARCH BAR
          Positioned(
            bottom: 30,
            left: 20,
            right: 20,
            child: FloatingSearchBar(
              accent: accent,
              isDark: isDark,
              controller: controller,
            ),
          ),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: _buildFloatingFilter(context),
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

                  String fromDate = controller.startDate.value != null
                      ? "${controller.startDate.value!.year}-${controller.startDate.value!.month.toString().padLeft(2, '0')}-${controller.startDate.value!.day.toString().padLeft(2, '0')}"
                      : "";

                  String toDate = controller.endDate.value != null
                      ? "${controller.endDate.value!.year}-${controller.endDate.value!.month.toString().padLeft(2, '0')}-${controller.endDate.value!.day.toString().padLeft(2, '0')}"
                      : "";

                  controller.loadDatas(fromDate, toDate);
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

  /// --- THE "WOW" BACKGROUND ---
  Widget _buildMeshBackground(Color accent, bool isDark) {
    return Stack(
      children: [
        Positioned(
          top: -100,
          left: -50,
          child: _BlurBlob(
            color: accent.withOpacity(isDark ? 0.15 : 0.1),
            size: 350,
          ),
        ),
        Positioned(
          bottom: 200,
          right: -100,
          child: _BlurBlob(
            color: Colors.purple.withOpacity(isDark ? 0.1 : 0.05),
            size: 400,
          ),
        ),
      ],
    );
  }

  Widget _buildGlassJobCard(
      JobCardReportModel report,
      Color accent,
      bool isDark,
      ) {
    // Logic for status remains the same
    String currentStatus = "O";
    if (report.stages.any((s) => s.isActive)) {
      currentStatus = "I";
    } else if (report.stages.every((s) => s.isDone)) {
      currentStatus = "C";
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 20, left: 16, right: 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: Container(
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.white.withOpacity(0.05)
                  : Colors.white.withOpacity(0.7),
              borderRadius: BorderRadius.circular(32),
              border: Border.all(
                color: isDark
                    ? Colors.white.withOpacity(0.1)
                    : Colors.white.withOpacity(0.4),
                width: 1.5,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildCompactHeader(report, accent, isDark, currentStatus),
                const Divider(
                  height: 1,
                  indent: 20,
                  endIndent: 20,
                  color: Colors.black12,
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 20, 22, 10),
                  child: Column(
                    children: report.stages.asMap().entries.map((entry) {
                      return _buildAnimatedStep(
                        stage: entry.value,
                        isLast: entry.key == report.stages.length - 1,
                        accent: accent,
                        isDark: isDark,
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCompactHeader(
      JobCardReportModel report,
      Color accent,
      bool isDark,
      String status,
      ) {
    final primaryTextColor = isDark ? Colors.white : const Color(0xFF1E293B);
    final secondaryTextColor = isDark ? Colors.white60 : Colors.black45;

    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. TOP UTILITY BAR
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildModernChip("SERVICE TRACKER", accent),
              _buildStatusBadge(status),
            ],
          ),
          const SizedBox(height: 24),

          // 2. HERO IDENTITY SECTION
          Row(
            children: [
              // Floating Glass Icon
              Container(
                height: 64,
                width: 64,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [accent, accent.withOpacity(0.7)],
                  ),
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                      color: accent.withOpacity(0.3),
                      blurRadius: 15,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.directions_car_filled_rounded,
                  color: Colors.white,
                  size: 32,
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      report.carMake.toUpperCase(),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        color: accent,
                        letterSpacing: 2,
                      ),
                    ),
                    Text(
                      report.carModel,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: primaryTextColor,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? Colors.white10
                            : Colors.black.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        "Plate No : ${report.plateNo}",
                        style: GoogleFonts.spaceMono(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: secondaryTextColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          Row(
            children: [
              _buildModernGridItem2(
                "BRANCH",
                report.branchName,
                Icons.location_on_outlined,
                isDark,
              ),
            ],
          ),

          const SizedBox(height: 10),

          Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: isDark ? Colors.white.withOpacity(0.03) : Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: isDark
                    ? Colors.white.withOpacity(0.08)
                    : Colors.black.withOpacity(0.05),
              ),
              boxShadow: isDark
                  ? []
                  : [
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Row(
              children: [
                _buildModernGridItem(
                  "CHASSIS",
                  report.chassisNo,
                  Icons.fingerprint_rounded,
                  isDark,
                ),
                _buildDivider(isDark),
                _buildModernGridItem(
                  "DOC ID",
                  "#${report.docNum}",
                  Icons.description_outlined,
                  isDark,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- SUPPORTING UI ATOMS ---

  Widget _buildModernGridItem2(
      String label,
      String value,
      IconData icon,
      bool isDark,
      ) {
    return Expanded(
      child: Container(
        // Ensuring equal padding for all three items
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 1. ICON SECTION
            Icon(
              icon,
              size: 18,
              color: isDark ? Colors.white30 : Colors.black26,
            ),
            const SizedBox(height: 8),

            // 2. LABEL SECTION
            Text(
              label,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 9,
                fontWeight: FontWeight.w800,
                color: isDark ? Colors.white38 : Colors.black38,
                letterSpacing: 0.8, // Slightly more tracking for a premium feel
              ),
            ),
            const SizedBox(height: 4),

            // 3. VALUE SECTION
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                value,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white : const Color(0xFF1E293B),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModernGridItem(
      String label,
      String value,
      IconData icon,
      bool isDark,
      ) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, size: 16, color: isDark ? Colors.white30 : Colors.black26),
          const SizedBox(height: 8),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 9,
              fontWeight: FontWeight.w800,
              color: isDark ? Colors.white38 : Colors.black38,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 2),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              value,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: isDark ? Colors.white : const Color(0xFF1E293B),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider(bool isDark) {
    return Container(
      height: 30,
      width: 1,
      color: isDark ? Colors.white10 : Colors.black.withOpacity(0.05),
    );
  }

  Widget _buildModernChip(String label, Color accent) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: accent.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: accent.withOpacity(0.2)),
      ),
      child: Text(
        label,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 10,
          fontWeight: FontWeight.w900,
          color: accent,
          letterSpacing: 1,
        ),
      ),
    );
  }

  Widget _buildVerticalDivider(bool isDark) => Container(
    height: 20,
    width: 1,
    color: isDark ? Colors.white10 : Colors.black12,
  );
  Widget _buildModernInfoItem(String label, String value, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 9,
            fontWeight: FontWeight.w900,
            color: Colors.grey[500],
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
      ],
    );
  }

  // Helper for the small info bits
  Widget _buildHeaderInfo(IconData icon, String label, bool isDark) {
    return Row(
      children: [
        Icon(icon, size: 14, color: Colors.grey[500]),
        const SizedBox(width: 4),
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white70 : Colors.black54,
          ),
        ),
      ],
    );
  }

  Widget _buildAnimatedStep({
    required JobStageModel stage,
    required bool isLast,
    required Color accent,
    required bool isDark,
  }) {
    final statusColor = _getStatusColor(stage.status, accent);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment:
        CrossAxisAlignment.stretch, // Ensures timeline line connects
        children: [
          _buildTimeline(stage, isLast, statusColor, isDark),
          const SizedBox(width: 12),
          Expanded(
            child: AnimatedScale(
              scale: stage.isActive ? 1.02 : 1.0,
              duration: const Duration(milliseconds: 400),
              child: Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: stage.isActive
                      ? statusColor.withOpacity(0.08)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: stage.isActive
                        ? statusColor.withOpacity(0.3)
                        : Colors.transparent,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      stage.icon,
                      size: 18,
                      color: statusColor.withOpacity(stage.isActive ? 1 : 0.5),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            stage.title,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: stage.isActive
                                  ? FontWeight.w800
                                  : FontWeight.w600,
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                          ),
                          if (stage.status.isNotEmpty)
                            Text(
                              stage.status.toUpperCase(),
                              style: GoogleFonts.inter(
                                fontSize: 9,
                                color: statusColor,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.5,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeline(
      JobStageModel stage,
      bool isLast,
      Color color,
      bool isDark,
      ) {
    return Column(
      children: [
        Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            color: stage.isDone
                ? color
                : (stage.isActive ? Colors.white : Colors.transparent),
            shape: BoxShape.circle,
            border: Border.all(
              color: stage.isDone || stage.isActive ? color : Colors.grey[400]!,
              width: 2,
            ),
            boxShadow: stage.isActive
                ? [BoxShadow(color: color.withOpacity(0.3), blurRadius: 8)]
                : [],
          ),
          child: stage.isDone
              ? const Icon(Icons.check, size: 12, color: Colors.white)
              : null,
        ),
        if (!isLast)
          Expanded(
            child: Container(
              width: 2,
              color: stage.isDone ? color : Colors.grey[300],
            ),
          ),
      ],
    );
  }

  Color _getStatusColor(String status, Color defaultAccent) {
    if (status.isEmpty) return defaultAccent;
    switch (status[0].toUpperCase()) {
      case 'C':
        return Colors.green;
      case 'R':
        return Colors.red;
      case 'I':
        return Colors.orange;
      case 'I':
        return Colors.deepPurpleAccent;
      case 'A':
        return const Color(0xFF2AAEB3);
      default:
        return defaultAccent;
    }
  }

  Widget _buildPremiumHeader(BuildContext context, bool isDark, Color accent) {
    return Container(
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 10,
        bottom: 20,
        left: 25,
        right: 25,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "VEHICLE TRACKER",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  color: accent,
                  letterSpacing: 2,
                ),
              ),
              Text(
                "Service Center",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
            ],
          ),
          _buildLivePulse(accent),
        ],
      ),
    );
  }

  Widget _buildLivePulse(Color accent) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: accent.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          _PulseDot(color: accent),
          const SizedBox(width: 8),
          Text(
            "LIVE",
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11,
              fontWeight: FontWeight.w900,
              color: accent,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    final Color statusColor = status == "I"
        ? Colors.orange
        : (status == "C" ? Colors.green : Colors.blue);
    final String label = status == "I"
        ? "In Progress"
        : (status == "C" ? "Completed" : "Open");

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 6,
            width: 6,
            decoration: BoxDecoration(
              color: statusColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            label.toUpperCase(),
            style: GoogleFonts.plusJakartaSans(
              fontSize: 10,
              fontWeight: FontWeight.w900,
              color: statusColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _BlurBlob extends StatelessWidget {
  final Color color;
  final double size;
  const _BlurBlob({required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 80, sigmaY: 80),
        child: const SizedBox.shrink(),
      ),
    );
  }
}

class _PulseDot extends StatefulWidget {
  final Color color;
  const _PulseDot({required this.color});

  @override
  _PulseDotState createState() => _PulseDotState();
}

class _PulseDotState extends State<_PulseDot>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);
    super.initState();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: Tween(begin: 0.8, end: 1.2).animate(_controller),
      child: Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(
          color: widget.color,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(color: widget.color.withOpacity(0.5), blurRadius: 10),
          ],
        ),
      ),
    );
  }
}

class FloatingSearchBar extends StatefulWidget {
  final Color accent;
  final bool isDark;
  final ReportController controller;

  const FloatingSearchBar({
    super.key,
    required this.accent,
    required this.isDark,
    required this.controller,
  });

  @override
  State<FloatingSearchBar> createState() => _FloatingSearchBarState();
}

class _FloatingSearchBarState extends State<FloatingSearchBar> {
  bool isExpanded = false;
  final TextEditingController searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment
          .bottomRight, // Keeps it pinned to the right before expanding
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 500),
        curve: Curves.fastOutSlowIn,
        height: 56,
        // Expands from a circle to a full-width pill
        width: isExpanded ? MediaQuery.of(context).size.width - 40 : 56,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: widget.accent.withOpacity(widget.isDark ? 0.15 : 0.1),
              blurRadius: 25,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12), // Glass effect
            child: Container(
              decoration: BoxDecoration(
                color: widget.isDark
                    ? const Color(0xFF1E293B).withOpacity(0.8)
                    : Colors.white.withOpacity(0.85),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: isExpanded
                      ? widget.accent.withOpacity(0.4)
                      : Colors.white.withOpacity(0.1),
                  width: 1.2,
                ),
              ),
              child: Row(
                children: [
                  // Search Icon / Close Button
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        isExpanded = !isExpanded;
                        if (!isExpanded) {
                          searchController.clear();
                          widget.controller.filterSearch("");
                        }
                      });
                    },
                    child: Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        // Only shows the teal background when it's a closed button
                        color: isExpanded ? Colors.transparent : widget.accent,
                        shape: BoxShape.circle,
                        // Subtle inner glow for the button
                        boxShadow: isExpanded
                            ? []
                            : [
                                BoxShadow(
                                  color: Colors.white.withOpacity(0.2),
                                  blurRadius: 4,
                                  spreadRadius: -2,
                                ),
                              ],
                      ),
                      child: Icon(
                        isExpanded
                            ? Icons.keyboard_arrow_right_rounded
                            : Icons.search_rounded,
                        color: isExpanded
                            ? (widget.isDark ? Colors.white54 : Colors.grey)
                            : Colors.white,
                        size: 22,
                      ),
                    ),
                  ),

                  // The Text Field (Animated Opacity for smoothness)
                  Expanded(
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 300),
                      opacity: isExpanded ? 1.0 : 0.0,
                      child: isExpanded
                          ? Padding(
                              padding: const EdgeInsets.only(
                                left: 5,
                                right: 15,
                              ),
                              child: TextField(
                                controller: searchController,
                                autofocus: true,
                                onChanged: (val) =>
                                    widget.controller.filterSearch(val),
                                cursorColor: widget.accent,
                                style: GoogleFonts.plusJakartaSans(
                                  color: widget.isDark
                                      ? Colors.white
                                      : const Color(0xFF1E293B),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                                decoration: InputDecoration(
                                  hintText: "Search job or plate...",
                                  hintStyle: GoogleFonts.plusJakartaSans(
                                    color: widget.isDark
                                        ? Colors.white30
                                        : Colors.black26,
                                    fontSize: 14,
                                  ),
                                  border: InputBorder.none,
                                  isDense: true,
                                ),
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ),

                  // Optional: Clear button inside the expanded bar
                  if (isExpanded && searchController.text.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(right: 15),
                      child: GestureDetector(
                        onTap: () {
                          searchController.clear();
                          widget.controller.filterSearch("");
                          setState(() {});
                        },
                        child: Icon(
                          Icons.cancel_rounded,
                          size: 18,
                          color: widget.isDark
                              ? Colors.white24
                              : Colors.grey[300],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
