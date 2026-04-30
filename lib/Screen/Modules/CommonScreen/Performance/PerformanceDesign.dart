import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:vtx_new/Screen/Modules/CommonScreen/Performance/PerformanceContoller.dart';

class PerformanceDesign extends StatefulWidget {
  const PerformanceDesign({super.key});

  @override
  State<PerformanceDesign> createState() => _PerformanceDesignState();
}

class _PerformanceDesignState extends State<PerformanceDesign> {
  final PerformanceController controller = Get.put(PerformanceController());

  @override
  Widget build(BuildContext context) {
    final isDark = Get.isDarkMode;
    final accent = const Color(0xFF2AAEB3);
    final darkBg = const Color(0xFF0F172A);

    return Scaffold(
      backgroundColor: isDark ? darkBg : const Color(0xFFF8FAFC),
      body: Stack(
        children: [
          _buildMeshBackground(accent, isDark),

          SafeArea(
            child: RefreshIndicator(
              edgeOffset: 150,
              backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
              color: accent,
              onRefresh: () => controller.loadDatas(),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),
                    _buildAnimatedHeader(accent, isDark),
                    const SizedBox(height: 20),

                    _buildMainSummaryCard(accent, isDark),

                    const SizedBox(height: 020),

                    _buildSectionTitle("WORKFLOW PIPELINE", accent, isDark),
                    const SizedBox(height: 20),

                    // Grid with Staggered Animation Logic
                    _buildAnimatedGrid(accent, isDark),

                    const SizedBox(height: 20),

                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMeshBackground(Color accent, bool isDark) {
    return Stack(
      children: [
        Positioned(
          top: -150,
          left: -100,
          child: _GlowCircle(
            color: accent.withOpacity(isDark ? 0.12 : 0.08),
            size: 400,
          ),
        ),
        Positioned(
          bottom: 100,
          right: -100,
          child: _GlowCircle(
            color: Colors.purple.withOpacity(isDark ? 0.08 : 0.03),
            size: 300,
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title, Color accent, bool isDark) {
    return Row(
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(seconds: 1),
          builder: (context, value, child) => Container(
            height: 20 * value,
            width: 4,
            decoration: BoxDecoration(
              color: accent,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: isDark ? Colors.white38 : Colors.blueGrey[400],
            letterSpacing: 1.8,
          ),
        ),
      ],
    );
  }

  Widget _buildAnimatedHeader(Color accent, bool isDark) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "PERFORMANCE",
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: accent,
                letterSpacing: 2,
              ),
            ),
            Text(
              "Overview",
              style: GoogleFonts.plusJakartaSans(
                fontSize: 25,
                fontWeight: FontWeight.w900,
                color: isDark ? Colors.white : const Color(0xFF1E293B),
              ),
            ),
          ],
        ),
        ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark
                    ? Colors.white.withOpacity(0.05)
                    : Colors.white.withOpacity(0.7),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: isDark ? Colors.white10 : Colors.white,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min, // Keeps the column tight
                children: [
                  // Big Bold Day
                  Text(
                    DateTime.now().day.toString(),
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w900,
                      fontSize: 22, // Slightly larger for better impact
                      color: accent,
                      height: 1.1, // Removes extra vertical padding
                    ),
                  ),
                  // Month and Year with refined spacing
                  Text(
                    "${_getFormattedMonth(DateTime.now().month)} ${DateTime.now().year}",
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w800,
                      fontSize: 10,
                      letterSpacing: 0.5, // Improves readability for small text
                      color: isDark ? Colors.white38 : Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMainSummaryCard(Color accent, bool isDark) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: isDark
              ? [const Color(0xFF1E293B), const Color(0xFF0F172A)]
              : [accent, const Color(0xFF1D8E92)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: accent.withOpacity(isDark ? 0.2 : 0.4),
            blurRadius: 30,
            offset: const Offset(0, 15),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -20,
            top: -20,
            child: Icon(
              Icons.waves_rounded,
              size: 150,
              color: Colors.white.withOpacity(0.05),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(30),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Jobs Productivity",
                        style: GoogleFonts.plusJakartaSans(
                          color: Colors.white70,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Obx(
                        () => _buildRollingNumber(
                          controller.jobsTotal.value,
                          Colors.white,
                          46,
                        ),
                      ),
                      const SizedBox(height: 15),
                      _buildLiveTag(),
                    ],
                  ),
                ),
                _buildCircularGauge(accent),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCircularGauge(Color accent) {
    return Obx(() {
      double pct = controller.jobsTotal.value == 0
          ? 0
          : (controller.jobsCompleted.value / controller.jobsTotal.value);
      return Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            height: 95,
            width: 95,
            child: CircularProgressIndicator(
              value: pct,
              strokeWidth: 10,
              backgroundColor: Colors.white.withOpacity(0.1),
              color: Colors.white,
              strokeCap: StrokeCap.round,
            ),
          ),
          Column(
            children: [
              Text(
                "${(pct * 100).toInt()}%",
                style: GoogleFonts.plusJakartaSans(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 20,
                ),
              ),
              Text(
                "DONE",
                style: GoogleFonts.plusJakartaSans(
                  color: Colors.white54,
                  fontSize: 8,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      );
    });
  }

  Widget _buildAnimatedGrid(Color accent, bool isDark) {
    return Obx(() {
      final code = controller.UserDepartmentCode.value;

      return GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 2,
        crossAxisSpacing: 15,
        mainAxisSpacing: 15,
        childAspectRatio: 1.0,
        children: [

          /// 🔹 DEFAULT (not 6 & 7)
          if (code != 6 && code != 7) ...[
            _buildStaggeredCard(
              "Assigned",
              controller.jobsAssigned.value,
              Icons.assignment_late_outlined,
              Colors.blueAccent,
              isDark,
              0,
            ),
            _buildStaggeredCard(
              "Accepted",
              controller.jobsAccepted.value,
              Icons.check_circle_outline_rounded,
              Colors.orangeAccent,
              isDark,
              1,
            ),
            _buildStaggeredCard(
              "In Process",
              controller.jobsStarted.value,
              Icons.loop_rounded,
              accent,
              isDark,
              2,
            ),
            _buildStaggeredCard(
              "Completed",
              controller.jobsCompleted.value,
              Icons.handshake,
              accent,
              isDark,
              3,
            ),
          ]

          /// 🔹 DEPT 6
          else if (code == 6) ...[
            _buildStaggeredCard(
              "Quality Check",
              controller.jobsStarted.value,
              Icons.loop_rounded,
              Colors.purple,
              isDark,
              0,
            ),
            _buildStaggeredCard(
              "Completed",
              controller.jobsCompleted.value,
              Icons.handshake,
              accent,
              isDark,
              1,
            ),
          ]

          /// 🔹 DEPT 7
          else if (code == 7) ...[
              _buildStaggeredCard(
                "Need to Deliver",
                controller.jobsStarted.value,
                Icons.local_shipping,
                Colors.orange,
                isDark,
                0,
              ),
              _buildStaggeredCard(
                "Delivered",
                controller.jobsCompleted.value,
                Icons.handshake,
                accent,
                isDark,
                1,
              ),
            ],
        ],
      );
    });
  }

  Widget _buildStaggeredCard(
    String label,
    int count,
    IconData icon,
    Color color,
    bool isDark,
    int index,
  ) {
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 400 + (index * 150)),
      tween: Tween(begin: 0.0, end: 1.0),
      curve: Curves.easeOutBack,
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 30 * (1 - value)),
          child: Opacity(
            opacity: value.clamp(0.0, 1.0),
            child: _buildModernStatCard(label, count, icon, color, isDark),
          ),
        );
      },
    );
  }

  Widget _buildModernStatCard(
    String label,
    int count,
    IconData icon,
    Color color,
    bool isDark,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark ? Colors.white.withOpacity(0.05) : Colors.transparent,
        ),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(isDark ? 0.1 : 0.06),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            /// ICON
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 20),
            ),

            /// COUNT
            Text(
              "$count",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: isDark ? Colors.white : Colors.black,
              ),
            ),

            /// LABEL
            Text(
              label.toUpperCase(),
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: isDark ? Colors.white38 : Colors.grey,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }



  Widget _buildRollingNumber(
    int value,
    Color textColor,
    double size, {
    String suffix = "",
  }) {
    return TweenAnimationBuilder<double>(
      duration: const Duration(seconds: 2),
      tween: Tween(begin: 0, end: value.toDouble()),
      curve: Curves.easeOutExpo,
      builder: (context, val, child) => Text(
        "${val.toInt()}$suffix",
        style: GoogleFonts.plusJakartaSans(
          fontSize: size,
          fontWeight: FontWeight.w900,
          color: textColor,
          letterSpacing: -1,
        ),
      ),
    );
  }

  Widget _buildLiveTag() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const _PulseDot(),
          const SizedBox(width: 6),
          Text(
            "LIVE SYNC",
            style: GoogleFonts.plusJakartaSans(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  String _getFormattedMonth(int month) {
    const months = [
      'JAN',
      'FEB',
      'MAR',
      'APR',
      'MAY',
      'JUN',
      'JUL',
      'AUG',
      'SEP',
      'OCT',
      'NOV',
      'DEC',
    ];
    return months[(month - 1).clamp(0, 11)];
  }
}

// Custom Pulse Animation for the Live Tag
class _PulseDot extends StatefulWidget {
  const _PulseDot();
  @override
  State<_PulseDot> createState() => _PulseDotState();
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
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _controller,
      child: Container(
        width: 6,
        height: 6,
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

class _GlowCircle extends StatelessWidget {
  final Color color;
  final double size;
  const _GlowCircle({required this.color, required this.size});
  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        boxShadow: [BoxShadow(color: color, blurRadius: 100, spreadRadius: 50)],
      ),
    );
  }
}
