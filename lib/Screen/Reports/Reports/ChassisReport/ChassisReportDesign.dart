import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:google_fonts/google_fonts.dart';

import 'ChassisReportController.dart';

class ChassisReportDesign extends StatefulWidget {
  const ChassisReportDesign({super.key});

  @override
  State<ChassisReportDesign> createState() => _ChassisReportDesignState();
}

class _ChassisReportDesignState extends State<ChassisReportDesign> {
  final ChassisReportController controller = Get.put(ChassisReportController());

  static const Color _primaryTeal = Color(0xFF2AAEB3);
  static const Color _navyDark = Color(0xFF1E293B);

  @override
  Widget build(BuildContext context) {
    final isDark = Get.isDarkMode;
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
                  // --- Chassis Number Search Section ---
                  _buildSearchSection(isDark),

                  const SizedBox(height: 20),

                  // --- Report Content ---
                  Obx(() {
                    if (controller.isLoading.value) {
                      return _buildLoadingState(isDark);
                    }

                    if (!controller.hasSearched.value) {
                      return _buildEmptyState(isDark);
                    }

                    if (controller.searchError.isNotEmpty && controller.reportData.isEmpty) {
                      return _buildErrorState(isDark);
                    }

                    if (controller.reportData.isEmpty) {
                      return _buildEmptyDataState(isDark);
                    }

                    return Column(
                      children: [
                        // --- Overall Progress Card ---
                        _buildOverallProgressCard(isDark),
                        const SizedBox(height: 20),

                        // --- Custom Modern Tab Selector ---
                        _buildTabSelector(isDark),
                        const SizedBox(height: 20),

                        // --- Dynamic Content Based on Selected Tab ---
                        if (controller.selectedTab.value == 0)
                          _buildStageProgressReportSection(
                            reportData: controller.reportData,
                            isDark: isDark,
                          )
                        else if (controller.selectedTab.value == 1)
                          _buildBarChartSection(
                            reportData: controller.reportData,
                            isDark: isDark,
                          )
                        else
                          _buildStockTrendLineCard(
                            reportData: controller.reportData,
                            isDark: isDark,
                          ),
                      ],
                    );
                  }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- Sliver App Bar ---
  Widget _buildSliverAppBar(bool isDark) {
    return SliverAppBar(
      expandedHeight: 140.0,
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
          "CHASSIS REPORT",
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
          ],
        ),
      ),
    );
  }

  // --- Search Section Widget ---
  Widget _buildSearchSection(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark ? Colors.white.withOpacity(0.08) : Colors.grey[200]!,
        ),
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
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: _primaryTeal.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.search_rounded, color: _primaryTeal, size: 20),
              ),
              const SizedBox(width: 12),
              Text(
                "Search Chassis Report",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: isDark ? Colors.white : _navyDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Chassis Number Input
          _buildInfoTile(
            label: "Chassis Number",
            controller: controller.chassisController,
            icon: Icons.fingerprint_rounded,
            isDark: isDark,
            isHighlight: true,
            maxLength: 18,
            keyboardType: TextInputType.text,
            onChanged: (val) {
              controller.searchError.value = "";
            },
          ),

          // Error Message
          Obx(() {
            if (controller.searchError.isEmpty) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(top: 10, left: 4),
              child: Row(
                children: [
                  const Icon(Icons.error_outline, color: Colors.redAccent, size: 16),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      controller.searchError.value,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        color: Colors.redAccent,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),

          const SizedBox(height: 16),

          // Search Button
          SizedBox(
            width: double.infinity,
            height: 50,
            child: Obx(() {
              // Check if the length is exactly 18
              final bool isLengthValid = controller.chassisController.text.length == 18;
              final bool isLoading = controller.isLoading.value;

              return ElevatedButton(
                onPressed: (isLoading || !isLengthValid)
                    ? null
                    : () => controller.searchByChassisNumber(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryTeal,
                  disabledBackgroundColor: _primaryTeal.withOpacity(0.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                ),
                child: isLoading
                    ? const SizedBox(
                  height: 22,
                  width: 22,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
                    : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.search, color: Colors.white, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      "SEARCH REPORT",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),

          // Clear Button
          Obx(() {
            if (!controller.hasSearched.value) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(top: 12),
              child: SizedBox(
                width: double.infinity,
                height: 42,
                child: OutlinedButton.icon(
                  onPressed: () => controller.clearSearch(),
                  icon: const Icon(Icons.refresh, size: 16),
                  label: Text(
                    "CLEAR & SEARCH NEW",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.grey,
                    side: BorderSide(color: Colors.grey.withOpacity(0.3)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  // --- Info Tile Widget ---
  Widget _buildInfoTile({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    required bool isDark,
    bool isHighlight = false,
    bool isEnabled = true,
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
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: isInvalid
                              ? Colors.red.withOpacity(0.1)
                              : primaryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          "${controller.text.length}/$maxLength",
                          style: GoogleFonts.jetBrainsMono(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: isInvalid
                                ? Colors.redAccent
                                : primaryColor,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                TextField(
                  controller: controller,
                  enabled: isEnabled,
                  keyboardType: keyboardType,
                  textCapitalization: TextCapitalization.characters,
                  inputFormatters: [
                    if (maxLength != null)
                      LengthLimitingTextInputFormatter(maxLength),
                    FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9]')),
                    TextInputFormatter.withFunction((oldValue, newValue) {
                      return TextEditingValue(
                        text: newValue.text.toUpperCase(),
                        selection: newValue.selection,
                      );
                    }),
                  ],
                  onChanged: (val) {
                    // ✅ This triggers the screen to rebuild and recalculate length instantly
                    setState(() {});

                    if (onChanged != null) onChanged(val);
                  },
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                    color: isEnabled
                        ? (isDark ? Colors.white : const Color(0xFF1E293B))
                        : Colors.grey,
                  ),
                  decoration: InputDecoration(
                    hintText: "Enter 18 character chassis number",
                    hintStyle: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      color: Colors.grey[400],
                    ),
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

  // --- Loading State ---
  Widget _buildLoadingState(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(60),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          const CircularProgressIndicator(color: _primaryTeal),
          const SizedBox(height: 20),
          Text(
            "Loading Report...",
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white70 : _navyDark,
            ),
          ),
        ],
      ),
    );
  }

  // --- Empty State (Initial) ---
  Widget _buildEmptyState(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(50),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark ? Colors.white.withOpacity(0.08) : Colors.grey[200]!,
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _primaryTeal.withOpacity(0.1),
            ),
            child: Icon(
              Icons.precision_manufacturing_outlined,
              size: 60,
              color: _primaryTeal.withOpacity(0.5),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            "Enter Chassis Number",
            style: GoogleFonts.plusJakartaSans(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white70 : _navyDark,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Search for a chassis to view its\nstage progress report",
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              color: Colors.grey,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  // --- Empty Data State (After search, no data) ---
  Widget _buildEmptyDataState(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          Icon(
            Icons.inbox_outlined,
            size: 50,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            "No Stage Report Data Available",
            style: GoogleFonts.plusJakartaSans(
              color: isDark ? Colors.white54 : Colors.black54,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  // --- Error State ---
  Widget _buildErrorState(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(50),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: Colors.red.withOpacity(0.2),
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.red.withOpacity(0.1),
            ),
            child: Icon(
              Icons.error_outline_rounded,
              size: 50,
              color: Colors.red.withOpacity(0.5),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            "No Data Found",
            style: GoogleFonts.plusJakartaSans(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Colors.red,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            controller.searchError.value,
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              color: Colors.grey,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  // --- Overall Progress Card ---
  Widget _buildOverallProgressCard(bool isDark) {
    final overallPct = double.tryParse(
        controller.reportData["OverallCompletion"]?.toString() ?? "0"
    ) ?? 0.0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [_primaryTeal.withOpacity(0.2), _primaryTeal.withOpacity(0.05)]
              : [_primaryTeal.withOpacity(0.1), _primaryTeal.withOpacity(0.02)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: _primaryTeal.withOpacity(0.3),
        ),
      ),
      child: Row(
        children: [
          // Progress Circle
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 70,
                height: 70,
                child: CircularProgressIndicator(
                  value: (overallPct / 100).clamp(0.0, 1.0),
                  strokeWidth: 8,
                  backgroundColor: _primaryTeal.withOpacity(0.1),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    controller.getStatusColor(overallPct),
                  ),
                ),
              ),
              Text(
                "${overallPct.toStringAsFixed(0)}%",
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: controller.getStatusColor(overallPct),
                ),
              ),
            ],
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Overall Completion",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: isDark ? Colors.white : _navyDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "Chassis: ${controller.chassisController.text}",
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 11,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "Tap tabs below to view details",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 10,
                    color: Colors.grey[500],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- Tab Selector ---
  Widget _buildTabSelector(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? Colors.white.withOpacity(0.08) : Colors.grey[200]!,
        ),
      ),
      child: Row(
        children: [
          Expanded(child: _buildTabButton("Stages", 0, isDark, Icons.list_alt_rounded)),
          Expanded(child: _buildTabButton("Bar Chart", 1, isDark, Icons.bar_chart_rounded)),
          Expanded(child: _buildTabButton("Trend Line", 2, isDark, Icons.show_chart_rounded)),
        ],
      ),
    );
  }

  Widget _buildTabButton(String title, int index, bool isDark, IconData icon) {
    return Obx(() {
      final isSelected = controller.selectedTab.value == index;
      return GestureDetector(
        onTap: () => controller.selectedTab.value = index,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? _primaryTeal : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          alignment: Alignment.center,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 14,
                color: isSelected
                    ? Colors.white
                    : (isDark ? Colors.white60 : Colors.grey[600]),
              ),
              const SizedBox(width: 6),
              Text(
                title,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: isSelected
                      ? Colors.white
                      : (isDark ? Colors.white60 : Colors.grey[600]),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  // --- Stage Progress Report Section ---
  Widget _buildStageProgressReportSection({
    required Map<String, dynamic> reportData,
    required bool isDark,
  }) {
    // Parse percentages from API response
    final double fmPct = double.tryParse(reportData["FactoryManager_Pct"]?.toString() ?? "0") ?? 0.0;
    final double disPct = double.tryParse(reportData["Dismantling_Pct"]?.toString() ?? "0") ?? 0.0;
    final double pntPct = double.tryParse(reportData["Painting_Pct"]?.toString() ?? "0") ?? 0.0;
    final double lthPct = double.tryParse(reportData["Leather_Pct"]?.toString() ?? "0") ?? 0.0;
    final double hydPct = double.tryParse(reportData["Hydrodipping_Pct"]?.toString() ?? "0") ?? 0.0;
    final double refPct = double.tryParse(reportData["Refitting_Pct"]?.toString() ?? "0") ?? 0.0;
    final double qltPct = double.tryParse(reportData["Quality_Pct"]?.toString() ?? "0") ?? 0.0;
    final double delPct = double.tryParse(reportData["Delivery_Pct"]?.toString() ?? "0") ?? 0.0;

    // Get Factory Manager Status
    final fmStatus = reportData["FactoryManagerStatus"]?.toString() ?? "O";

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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.analytics_rounded, color: Color(0xFF2AAEB3), size: 20),
                  const SizedBox(width: 10),
                  Text(
                    "Stage Progress Report",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: isDark ? Colors.white : const Color(0xFF1E293B),
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF2AAEB3).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  "${reportData["OverallCompletion"]?.toString() ?? "0"}% Overall",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF2AAEB3),
                  ),
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Divider(height: 1, thickness: 0.5, color: Colors.grey),
          ),
          _buildProgressBarItem("Factory Manager", fmPct, isDark, fmStatus),
          const SizedBox(height: 14),
          _buildProgressBarItem("Dismantling", disPct, isDark, "C"),
          const SizedBox(height: 14),
          _buildProgressBarItem("Painting", pntPct, isDark, "O"),
          const SizedBox(height: 14),
          _buildProgressBarItem("Leather Section", lthPct, isDark, "O"),
          const SizedBox(height: 14),
          _buildProgressBarItem("Hydrodipping", hydPct, isDark, "O"),
          const SizedBox(height: 14),
          _buildProgressBarItem("Refitting", refPct, isDark, "O"),
          const SizedBox(height: 14),
          _buildProgressBarItem("Quality Control", qltPct, isDark, "O"),
          const SizedBox(height: 14),
          _buildProgressBarItem("Delivery", delPct, isDark, "O"),
        ],
      ),
    );
  }

  Widget _buildProgressBarItem(String title, double percentage, bool isDark, String status) {
    // Determine status text based on percentage
    String statusText;
    if (percentage >= 100) {
      statusText = "Complete";
    } else if (percentage > 0) {
      statusText = "In Progress";
    } else {
      statusText = "Open";
    }

    // Override for Factory Manager using actual status
    if (title == "Factory Manager" && status.isNotEmpty) {
      statusText = controller.getStatusText(status);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white70 : const Color(0xFF1E293B),
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: controller.getStatusColor(percentage).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                statusText,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: controller.getStatusColor(percentage),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              "${percentage.toStringAsFixed(0)}%",
              style: GoogleFonts.jetBrainsMono(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: controller.getStatusColor(percentage),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: (percentage / 100.0).clamp(0.0, 1.0),
            minHeight: 10,
            backgroundColor: isDark ? Colors.white.withOpacity(0.05) : Colors.grey[100],
            valueColor: AlwaysStoppedAnimation<Color>(
              controller.getStatusColor(percentage),
            ),
          ),
        ),
      ],
    );
  }

  // --- Bar Chart Section ---
  Widget _buildBarChartSection({
    required Map<String, dynamic> reportData,
    required bool isDark,
  }) {
    final List<Map<String, dynamic>> stages = [
      {"name": "FM", "val": double.tryParse(reportData["FactoryManager_Pct"]?.toString() ?? "0") ?? 0.0},
      {"name": "Dis", "val": double.tryParse(reportData["Dismantling_Pct"]?.toString() ?? "0") ?? 0.0},
      {"name": "Pnt", "val": double.tryParse(reportData["Painting_Pct"]?.toString() ?? "0") ?? 0.0},
      {"name": "Lth", "val": double.tryParse(reportData["Leather_Pct"]?.toString() ?? "0") ?? 0.0},
      {"name": "Hyd", "val": double.tryParse(reportData["Hydrodipping_Pct"]?.toString() ?? "0") ?? 0.0},
      {"name": "Ref", "val": double.tryParse(reportData["Refitting_Pct"]?.toString() ?? "0") ?? 0.0},
      {"name": "Qlt", "val": double.tryParse(reportData["Quality_Pct"]?.toString() ?? "0") ?? 0.0},
      {"name": "Del", "val": double.tryParse(reportData["Delivery_Pct"]?.toString() ?? "0") ?? 0.0},
    ];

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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Stage Analytics Chart",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: isDark ? Colors.white : const Color(0xFF1E293B),
                ),
              ),
              const Icon(Icons.bar_chart_rounded, color: Color(0xFF2AAEB3), size: 22),
            ],
          ),
          const SizedBox(height: 25),
          SizedBox(
            height: 180,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: stages.map((stage) {
                final double val = stage["val"];
                final double heightFactor = (val / 100.0).clamp(0.05, 1.0);

                return Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      "${val.toInt()}%",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[500],
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      width: 16,
                      height: 120 * heightFactor,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: val == 100
                              ? [Colors.greenAccent, Colors.green]
                              : val > 0
                              ? [const Color(0xFF2AAEB3), const Color(0xFF0D9488).withOpacity(0.4)]
                              : [Colors.grey[400]!, Colors.grey[300]!],
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      stage["name"],
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: isDark ? Colors.white70 : Colors.grey[700],
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  // --- Stock Trend Line Card ---
  Widget _buildStockTrendLineCard({
    required Map<String, dynamic> reportData,
    required bool isDark,
  }) {
    final List<Map<String, dynamic>> stages = [
      {"name": "FM", "val": double.tryParse(reportData["FactoryManager_Pct"]?.toString() ?? "0") ?? 0.0},
      {"name": "Dis", "val": double.tryParse(reportData["Dismantling_Pct"]?.toString() ?? "0") ?? 0.0},
      {"name": "Pnt", "val": double.tryParse(reportData["Painting_Pct"]?.toString() ?? "0") ?? 0.0},
      {"name": "Lth", "val": double.tryParse(reportData["Leather_Pct"]?.toString() ?? "0") ?? 0.0},
      {"name": "Hyd", "val": double.tryParse(reportData["Hydrodipping_Pct"]?.toString() ?? "0") ?? 0.0},
      {"name": "Ref", "val": double.tryParse(reportData["Refitting_Pct"]?.toString() ?? "0") ?? 0.0},
      {"name": "Qlt", "val": double.tryParse(reportData["Quality_Pct"]?.toString() ?? "0") ?? 0.0},
      {"name": "Del", "val": double.tryParse(reportData["Delivery_Pct"]?.toString() ?? "0") ?? 0.0},
    ];

    final double latestVal = stages.isNotEmpty ? stages.last["val"] : 0.0;
    final double firstVal = stages.isNotEmpty ? stages.first["val"] : 0.0;
    final double diff = latestVal - firstVal;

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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Lifecycle Trend",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: isDark ? Colors.white : const Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    "${latestVal.toStringAsFixed(0)}% Complete",
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF2AAEB3),
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: (diff >= 0 ? Colors.green : Colors.red).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      diff >= 0 ? Icons.trending_up_rounded : Icons.trending_down_rounded,
                      size: 16,
                      color: diff >= 0 ? Colors.green : Colors.red,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      "${diff >= 0 ? '+' : ''}${diff.toStringAsFixed(0)}%",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: diff >= 0 ? Colors.green : Colors.red,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 140,
            child: CustomPaint(
              size: const Size(double.infinity, 140),
              painter: StockLineChartPainter(
                points: stages.map((s) => s["val"] as double).toList(),
                lineColor: const Color(0xFF2AAEB3),
                isDark: isDark,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: stages.map((s) {
              return Text(
                s["name"],
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white54 : Colors.grey[500],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

// --- Custom Painter for Stock Market Style Smooth Trend Curve ---
class StockLineChartPainter extends CustomPainter {
  final List<double> points;
  final Color lineColor;
  final bool isDark;

  StockLineChartPainter({
    required this.points,
    required this.lineColor,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    final paintLine = Paint()
      ..color = lineColor
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final paintGradient = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          lineColor.withOpacity(0.35),
          lineColor.withOpacity(0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    final path = Path();
    final fillPath = Path();

    final double widthSegment = points.length > 1
        ? size.width / (points.length - 1)
        : size.width;

    List<Offset> offsets = [];
    for (int i = 0; i < points.length; i++) {
      double x = i * widthSegment;
      double normalizedY = 1.0 - (points[i] / 100.0).clamp(0.0, 1.0);
      double y = normalizedY * (size.height - 20) + 10;
      offsets.add(Offset(x, y));
    }

    if (offsets.isEmpty) return;

    path.moveTo(offsets[0].dx, offsets[0].dy);
    fillPath.moveTo(offsets[0].dx, size.height);
    fillPath.lineTo(offsets[0].dx, offsets[0].dy);

    for (int i = 0; i < offsets.length - 1; i++) {
      var p1 = offsets[i];
      var p2 = offsets[i + 1];
      var controlPoint1 = Offset(p1.dx + (p2.dx - p1.dx) / 2, p1.dy);
      var controlPoint2 = Offset(p1.dx + (p2.dx - p1.dx) / 2, p2.dy);
      path.cubicTo(controlPoint1.dx, controlPoint1.dy, controlPoint2.dx, controlPoint2.dy, p2.dx, p2.dy);
      fillPath.cubicTo(controlPoint1.dx, controlPoint1.dy, controlPoint2.dx, controlPoint2.dy, p2.dx, p2.dy);
    }

    fillPath.lineTo(offsets.last.dx, size.height);
    fillPath.close();

    canvas.drawPath(fillPath, paintGradient);
    canvas.drawPath(path, paintLine);

    final dotPaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.fill;

    final dotInnerPaint = Paint()
      ..color = isDark ? const Color(0xFF1E293B) : Colors.white
      ..style = PaintingStyle.fill;

    for (var offset in offsets) {
      canvas.drawCircle(offset, 5, dotPaint);
      canvas.drawCircle(offset, 2.5, dotInnerPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}