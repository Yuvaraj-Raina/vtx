import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'ReportController.dart';

class ReportDesign extends StatelessWidget {
  const ReportDesign({super.key});

  @override
  Widget build(BuildContext context) {
    final ReportController controller = Get.put(ReportController());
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
                  backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
                  color: accent,
                  displacement: 80,
                  onRefresh: () async {
                    controller.jobReports.clear();
                    controller.filteredReports.clear();
                    await controller.loadDatas();
                  },
                  child: Obx(() => AnimationLimiter(
                    child: ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 120),
                      physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
                      itemCount: controller.filteredReports.length,
                      itemBuilder: (context, index) {
                        final report = controller.filteredReports[index];
                        return AnimationConfiguration.staggeredList(
                          position: index,
                          duration: const Duration(milliseconds: 600),
                          child: SlideAnimation(
                            verticalOffset: 50.0,
                            child: FadeInAnimation(
                              child: _buildGlassJobCard(report, accent, isDark),
                            ),
                          ),
                        );
                      },
                    ),
                  )),
                ),
              ),
            ],
          ),

          // 2. SEARCH BAR
          Positioned(
            bottom: 30,
            left: 20,
            right: 20,
            child: FloatingSearchBar(accent: accent, isDark: isDark, controller: controller),
          ),
        ],
      ),
    );
  }

  /// --- THE "WOW" BACKGROUND ---
  Widget _buildMeshBackground(Color accent, bool isDark) {
    return Stack(
      children: [
        Positioned(
          top: -100,
          left: -50,
          child: _BlurBlob(color: accent.withOpacity(isDark ? 0.15 : 0.1), size: 350),
        ),
        Positioned(
          bottom: 200,
          right: -100,
          child: _BlurBlob(color: Colors.purple.withOpacity(isDark ? 0.1 : 0.05), size: 400),
        ),
      ],
    );
  }

  /// --- FROSTED GLASS CARD ---
  Widget _buildGlassJobCard(JobCardReportModel report, Color accent, bool isDark) {
    String currentStatus = "O";
    if (report.stages.any((s) => s.isActive)) currentStatus = "I";
    else if (report.stages.every((s) => s.isDone)) currentStatus = "C";

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: Container(
            decoration: BoxDecoration(
              color: isDark ? Colors.white.withOpacity(0.05) : Colors.white.withOpacity(0.7),
              borderRadius: BorderRadius.circular(32),
              border: Border.all(
                color: isDark ? Colors.white.withOpacity(0.1) : Colors.white.withOpacity(0.4),
                width: 1.5,
              ),
            ),
            child: Column(
              children: [
                _buildCompactHeader(report, accent, isDark, currentStatus),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 22),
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
                const SizedBox(height: 15),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCompactHeader(JobCardReportModel report, Color accent, bool isDark, String status) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: accent.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.directions_car_filled_rounded, color: accent, size: 22),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(report.carModel, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 16, color: isDark ? Colors.white : Colors.black87)),
                Text("${report.plateNo} • ${report.docNum}", style: GoogleFonts.inter(fontSize: 11, color: Colors.grey[500])),
              ],
            ),
          ),
          _buildStatusBadge(status),
        ],
      ),
    );
  }

  /// --- SCALE-ANIMATED STEP ---
  Widget _buildAnimatedStep({required JobStageModel stage, required bool isLast, required Color accent, required bool isDark}) {
    final statusColor = _getStatusColor(stage.status, accent);

    return IntrinsicHeight(
      child: Row(
        children: [
          _buildTimeline(stage, isLast, statusColor, isDark),
          const SizedBox(width: 15),
          Expanded(
            child: AnimatedScale(
              scale: stage.isActive ? 1.02 : 1.0,
              duration: const Duration(milliseconds: 400),
              child: Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: stage.isActive ? statusColor.withOpacity(0.1) : Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: stage.isActive ? statusColor.withOpacity(0.2) : Colors.transparent),
                ),
                child: Row(
                  children: [
                    Icon(stage.icon, size: 16, color: statusColor),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(stage.title, style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w800, color: isDark ? Colors.white : Colors.black87)),
                          Text(stage.status, style: GoogleFonts.inter(fontSize: 10, color: statusColor, fontWeight: FontWeight.bold)),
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

  Widget _buildTimeline(JobStageModel stage, bool isLast, Color color, bool isDark) {
    return Column(
      children: [
        Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            color: stage.isDone ? color : (stage.isActive ? Colors.white : Colors.transparent),
            shape: BoxShape.circle,
            border: Border.all(color: stage.isDone || stage.isActive ? color : Colors.grey[400]!, width: 2),
            boxShadow: stage.isActive ? [BoxShadow(color: color.withOpacity(0.3), blurRadius: 8)] : [],
          ),
          child: stage.isDone ? const Icon(Icons.check, size: 12, color: Colors.white) : null,
        ),
        if (!isLast) Expanded(child: Container(width: 2, color: stage.isDone ? color : Colors.grey[300])),
      ],
    );
  }

  Color _getStatusColor(String status, Color defaultAccent) {
    if (status.isEmpty) return defaultAccent;
    switch (status[0].toUpperCase()) {
      case 'C': return Colors.green;
      case 'R': return Colors.red;
      case 'I': return Colors.orange;
      case 'A': return const Color(0xFF2AAEB3);
      default: return defaultAccent;
    }
  }

  Widget _buildPremiumHeader(BuildContext context, bool isDark, Color accent) {
    return Container(
      padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 10, bottom: 20, left: 25, right: 25),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("VEHICLE TRACKER", style: GoogleFonts.plusJakartaSans(fontSize: 10, fontWeight: FontWeight.w900, color: accent, letterSpacing: 2)),
              Text("Service Center", style: GoogleFonts.plusJakartaSans(fontSize: 26, fontWeight: FontWeight.w900, color: isDark ? Colors.white : Colors.black87)),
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
      decoration: BoxDecoration(color: accent.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
      child: Row(
        children: [
          _PulseDot(color: accent),
          const SizedBox(width: 8),
          Text("LIVE", style: GoogleFonts.plusJakartaSans(fontSize: 11, fontWeight: FontWeight.w900, color: accent)),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    final color = _getStatusColor(status, Colors.blue);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
      child: Text(status.toUpperCase(), style: GoogleFonts.plusJakartaSans(fontSize: 9, fontWeight: FontWeight.w900, color: color)),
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
      child: BackdropFilter(filter: ImageFilter.blur(sigmaX: 80, sigmaY: 80), child: const SizedBox.shrink()),
    );
  }
}

class _PulseDot extends StatefulWidget {
  final Color color;
  const _PulseDot({required this.color});

  @override
  _PulseDotState createState() => _PulseDotState();
}

class _PulseDotState extends State<_PulseDot> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 1))..repeat(reverse: true);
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
        decoration: BoxDecoration(color: widget.color, shape: BoxShape.circle, boxShadow: [BoxShadow(color: widget.color.withOpacity(0.5), blurRadius: 10)]),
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
      alignment: Alignment.bottomRight, // Keeps it pinned to the right before expanding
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
                        boxShadow: isExpanded ? [] : [
                          BoxShadow(
                            color: Colors.white.withOpacity(0.2),
                            blurRadius: 4,
                            spreadRadius: -2,
                          )
                        ],
                      ),
                      child: Icon(
                        isExpanded ? Icons.keyboard_arrow_right_rounded : Icons.search_rounded,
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
                        padding: const EdgeInsets.only(left: 5, right: 15),
                        child: TextField(
                          controller: searchController,
                          autofocus: true,
                          onChanged: (val) => widget.controller.filterSearch(val),
                          cursorColor: widget.accent,
                          style: GoogleFonts.plusJakartaSans(
                            color: widget.isDark ? Colors.white : const Color(0xFF1E293B),
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                          decoration: InputDecoration(
                            hintText: "Search job or plate...",
                            hintStyle: GoogleFonts.plusJakartaSans(
                              color: widget.isDark ? Colors.white30 : Colors.black26,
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
                        child: Icon(Icons.cancel_rounded,
                            size: 18,
                            color: widget.isDark ? Colors.white24 : Colors.grey[300]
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
