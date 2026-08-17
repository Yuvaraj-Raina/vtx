import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:vtx_new/AppData/AppThemes.dart';

import 'AdminDashBoardController.dart';
 

class AdminDashBoardDesign extends StatefulWidget {
  const AdminDashBoardDesign({super.key});

  @override
  State<AdminDashBoardDesign> createState() => _AdminDashBoardDesignState();
}

class _AdminDashBoardDesignState extends State<AdminDashBoardDesign> {
  final AdminDashBoardController controller = Get.put(
    AdminDashBoardController(),
  );
  final RxInt _currentIndex = 0.obs;

  final List<Widget> _pages = [
    const CombinedWorkDashboard(),
    const UserProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    final accent = const Color(0xFF2AAEB3);
    return Obx(() {
      // Re-evaluating theme here ensures the scaffold updates immediately
      bool isDark = Get.isDarkMode;
      return Scaffold(
        extendBody: true,
        backgroundColor: isDark
            ? const Color(0xFF0F172A)
            : const Color(0xFFF8FAFC),
        body: IndexedStack(index: _currentIndex.value, children: _pages),
        bottomNavigationBar: _buildBottomNav(context, accent, isDark),
      );
    });
  }

  Widget _buildBottomNav(BuildContext context, Color accent, bool isDark) {
    return Container(
      margin: const EdgeInsets.fromLTRB(24, 0, 24, 30),
      height: 70,
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF1E293B).withOpacity(0.9)
            : Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(
          color: isDark ? Colors.white10 : Colors.black.withOpacity(0.05),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.3 : 0.05),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(25),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _navItem(0, Icons.grid_view_rounded, "Work", accent),
              _navItem(1, Icons.person_rounded, "Profile", accent),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navItem(int index, IconData icon, String label, Color accent) {
    bool isSelected = _currentIndex.value == index;
    return GestureDetector(
      onTap: () => _currentIndex.value = index,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOutBack,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? accent.withOpacity(0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Row(
          children: [
            Icon(icon, color: isSelected ? accent : Colors.grey[500], size: 24),
            if (isSelected) const SizedBox(width: 8),
            if (isSelected)
              Text(
                label,
                style: GoogleFonts.plusJakartaSans(
                  color: accent,
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class CombinedWorkDashboard extends StatelessWidget {
  const CombinedWorkDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AdminDashBoardController>();
    final accent = const Color(0xFF2AAEB3);
    final bool isDark = Get.isDarkMode; // ✅ NOT reactive

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: RefreshIndicator(
        color: accent,
        backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
        displacement: 80,
        onRefresh: () async {
          controller.loadDatas();
        },
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            /// 🔹 HEADER
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 70, 24, 25),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Work Hub",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 32,
                            fontWeight: FontWeight.w900,
                            color: isDark
                                ? Colors.white
                                : const Color(0xFF0F172A),
                          ),
                        ),
                        Text(
                          "Operational Control",
                          style: GoogleFonts.inter(
                            color: Colors.grey[500],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    _buildDatePill(isDark, accent),
                  ],
                ),
              ),
            ),

            /// 🔹 STATS CARD (Reactive)
            SliverToBoxAdapter(
              child: Obx(() {
                final deptCode = controller.UserDepartmentCode.value;

                return Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 15,
                  ),
                  child: Container(
                    height: 120,
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF1E293B).withOpacity(0.8)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(40),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildCircularStat(
                          controller.jobsTotal.value,
                          "Total Jobs Created",
                          const Color(0xFF6366F1),
                          isDark,
                        ),

                        _buildCircularStat(
                          controller.jobsCreated.value,
                          "Monthly Created Jobs",
                          const Color(0xFF10B981),
                          isDark,
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),

            /// 🔹 TITLE
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 40, 24, 16),
                child: Text(
                  "MANAGEMENT PROGRAMS",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: Colors.grey,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
            ),

            /// 🔹 LIST (Reactive)
            Obx(() {
              final code = controller.UserDesignation.value;

              return SliverList(
                delegate: SliverChildListDelegate([
                  if (code == "A") ...[
                    _progTile(
                      "Create Job Order",
                      Icons.checklist_sharp,
                      Colors.blue,
                      'O',
                      controller.jobsCreated,
                      controller,
                      isDark,
                    ),

                    _progTile(
                      "Created Jobs",
                      Icons.check_circle,
                      Colors.blue,
                      'C',
                      controller.jobsTotal,
                      controller,
                      isDark,
                    ),
                  ],
                ]),
              );
            }),



            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 30, 24, 120),
                child: Row(
                  children: [
                    // Expanded(
                    //   child: _buildActionCard(
                    //     title: "Performance",
                    //     subtitle: "Analytics",
                    //     icon: Icons.query_stats_rounded,
                    //     gradientColors: const [Color(0xFF6366F1), Color(0xFF4F46E5)],
                    //     shadowColor: const Color(0xFF6366F1),
                    //     onTap: controller.navigateToPerformance,
                    //     isDark: isDark,
                    //   ),
                    // ),
                    // const SizedBox(width: 14),
                    Expanded(
                      child: _buildActionCard(
                        title: "Reports",
                        subtitle: "General",
                        icon: Icons.folder_copy_rounded,
                        gradientColors: const [Color(0xFFEC4899), Color(0xFFDB2777)],
                        shadowColor: const Color(0xFFEC4899),
                        onTap: controller.navigateToReports,
                        isDark: isDark,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _buildActionCard(
                        title: "Chassis",
                        subtitle: "Tracking",
                        icon: Icons.directions_car_filled_rounded,
                        gradientColors: const [Color(0xFF2AAEB3), Color(0xFF0D9488)],
                        shadowColor: const Color(0xFF2AAEB3),
                        onTap: controller.navigateToChassisReports,
                        isDark: isDark,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            /// 🔹 FOOTER
            // SliverToBoxAdapter(
            //   child: Padding(
            //     padding: const EdgeInsets.fromLTRB(24, 30, 24, 120),
            //     child: Row(
            //       children: [
            //         _reportAction(
            //           "Performance",
            //           Icons.query_stats,
            //           Colors.indigo,
            //           controller.navigateToPerformance,
            //           isDark,
            //         ),
            //
            //         _reportAction(
            //           "Reports",
            //           Icons.folder,
            //           Colors.pink,
            //           controller.navigateToReports,
            //           isDark,
            //         ),
            //         const SizedBox(width: 16),
            //         SizedBox.shrink()
            //       ],
            //     ),
            //   ),
            // ),
          ],
        ),
      ),
    );
  }


  Widget _buildActionCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required List<Color> gradientColors,
    required Color shadowColor,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 130,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: isDark ? Colors.white.withOpacity(0.08) : Colors.grey[200]!,
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: shadowColor.withOpacity(isDark ? 0.2 : 0.08),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: gradientColors,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: shadowColor.withOpacity(0.35),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(
                icon,
                color: Colors.white,
                size: 20,
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: isDark ? Colors.white : const Color(0xFF1E293B),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[500],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }


  Widget _buildDatePill(bool isDark, Color accent) {
    DateTime now = DateTime.now();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withOpacity(0.05) : Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: isDark ? Colors.white10 : Colors.grey[200]!),
      ),
      child: Text(
        "${now.day} - ${_getMonthName(now.month)} - ${now.year}",
        style: GoogleFonts.plusJakartaSans(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          color: accent,
        ),
      ),
    );
  }

  String _getMonthName(int month) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return months[month - 1];
  }

  Widget _buildCircularStat(int val, String label, Color color, bool isDark) {
    // We use val.toDouble() for the animation end point
    return Expanded(
      child: TweenAnimationBuilder<double>(
        duration: const Duration(milliseconds: 1500),
        tween: Tween(begin: 0.0, end: val.toDouble()),
        curve: Curves.easeOutExpo, // A smooth, high-end feel
        builder: (context, animatedValue, child) {
          // Calculate percentage based on the ANIMATED value
          double pct = (animatedValue / 100).clamp(0.0, 1.0);

          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  // 1. Outer Glow Aura
                  Container(
                    height: 75,
                    width: 75,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: color.withOpacity(isDark ? 0.15 : 0.1),
                          blurRadius: 25,
                          spreadRadius: -5,
                        ),
                      ],
                    ),
                  ),

                  // 2. The Custom Gradient Ring (Now Animates)
                  SizedBox(
                    height: 64,
                    width: 64,
                    child: CustomPaint(
                      painter: GradientProgressPainter(
                        pct: pct, // This now updates as it counts up
                        color: color,
                        isDark: isDark,
                      ),
                    ),
                  ),

                  // 3. Inner Glossy Floating Island
                  Container(
                    height: 40,
                    width: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isDark ? const Color(0xFF1E293B) : Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.15),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                      border: Border.all(
                        color: isDark
                            ? Colors.white.withOpacity(0.05)
                            : Colors.white,
                        width: 1,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        animatedValue.toInt().toString(), // Rolling number
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -1,
                          color: isDark
                              ? Colors.white
                              : const Color(0xFF0F172A),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // 4. Floating Label
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    label.toUpperCase(),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.1,
                      color: isDark ? Colors.white70 : Colors.blueGrey[700],
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _progTile(
      String title,
      IconData icon,
      Color color,
      String type,
      RxInt count,
      AdminDashBoardController ctrl,
      bool isDark,
      ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: TweenAnimationBuilder<double>(
        duration: const Duration(milliseconds: 600),
        tween: Tween(begin: 0.0, end: 1.0),
        curve: Curves.easeOutBack, // Smooth overshoot effect
        builder: (context, value, child) {
          return Opacity(
            opacity: value.clamp(0.0, 1.0),
            child: Transform.scale(scale: 0.9 + (0.1 * value), child: child),
          );
        },
        child: Stack(
          clipBehavior: Clip.none, // Allows the badge to pop out
          children: [
            // MAIN CARD
            InkWell(
              onTap: () => ctrl.navigateToJobs(type),
              borderRadius: BorderRadius.circular(28),
              child: Container(
                height: 95,
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E293B) : Colors.white,
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: color.withOpacity(isDark ? 0.1 : 0.12),
                      blurRadius: 30,
                      offset: const Offset(0, 15),
                    ),
                  ],
                  border: Border.all(
                    color: isDark
                        ? Colors.white.withOpacity(0.05)
                        : color.withOpacity(0.08),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      Container(
                        height: 58,
                        width: 58,
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Icon(icon, color: color, size: 28),
                      ),
                      const SizedBox(width: 16),
                      // TITLE
                      Expanded(
                        child: Text(
                          title,
                          style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.w800,
                            fontSize: 17,
                            color: isDark
                                ? Colors.white
                                : const Color(0xFF1E293B),
                          ),
                        ),
                      ),
                      // MINIMAL ARROW
                      Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 14,
                        color: isDark ? Colors.white24 : Colors.grey[300],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // UNIQUE TOP-RIGHT COUNT BADGE
            Positioned(
              top: -8,
              right: 12,
              child: Obx(
                    () => TweenAnimationBuilder<double>(
                  duration: const Duration(seconds: 1),
                  tween: Tween(begin: 0, end: count.value.toDouble()),
                  curve: Curves.elasticOut,
                  builder: (context, value, child) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [color, color.withOpacity(0.8)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: color.withOpacity(0.4),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            value.toInt().toString(),
                            style: GoogleFonts.plusJakartaSans(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            "JOBS",
                            style: GoogleFonts.plusJakartaSans(
                              color: Colors.white.withOpacity(0.8),
                              fontWeight: FontWeight.w700,
                              fontSize: 9,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _reportAction(
      String title,
      IconData icon,
      Color color,
      VoidCallback onTap,
      bool isDark,
      ) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E293B) : Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: color.withOpacity(0.2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color),
              const SizedBox(height: 12),
              Text(
                title,
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w900,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class UserProfilePage extends StatelessWidget {
  const UserProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AdminDashBoardController>();
    final accent = const Color(0xFF2AAEB3);

    return Obx(() {
      bool isDark = Get.isDarkMode;
      return Scaffold(
        backgroundColor: Colors.transparent,
        body: Column(
          children: [
            _buildHeader(controller, accent),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  _tile(
                    "Dark Mode",
                    isDark ? Icons.nightlight_round : Icons.wb_sunny_rounded,
                    isDark ? Colors.amber : Colors.orange,
                    trailing: Switch.adaptive(
                      value: isDark,
                      activeColor: accent,
                      onChanged: (v) {
                        Get.changeThemeMode(
                          v ? ThemeMode.dark : ThemeMode.light,
                        );
                        Get.changeTheme(v ? AppThemes.dark : AppThemes.light);
                        Get.forceAppUpdate();
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    "INFO",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: Colors.grey,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _tile(
                    "Database",
                    Icons.storage_rounded,
                    Colors.blue,
                    subtitle: controller.UserDatabaseName.value,
                  ),
                  _tile(
                    "Department",
                    Icons.business_rounded,
                    accent,
                    subtitle: controller.UserDepartmentName.value,
                  ),
                  const SizedBox(height: 30),
                  _logoutBtn(controller.logout),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildHeader(AdminDashBoardController ctrl, Color accent) {
    return Container(
      height: 280,
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
        ),
        borderRadius: BorderRadius.only(bottomLeft: Radius.circular(60)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 45,
            backgroundColor: accent.withOpacity(0.2),
            child: const Icon(Icons.person, size: 50, color: Colors.white),
          ),
          const SizedBox(height: 15),
          Text(
            ctrl.UserName.value,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _tile(
      String title,
      IconData icon,
      Color col, {
        Widget? trailing,
        String? subtitle,
      }) {
    bool isDark = Get.isDarkMode;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: ListTile(
        leading: Icon(icon, color: col),
        title: Text(
          title,
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w700,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        subtitle: subtitle != null ? Text(subtitle) : null,
        trailing: trailing,
      ),
    );
  }

  Widget _logoutBtn(VoidCallback onTap) => InkWell(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.redAccent.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Center(
        child: Text(
          "SIGN OUT",
          style: GoogleFonts.plusJakartaSans(
            color: Colors.redAccent,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    ),
  );
}

class GradientProgressPainter extends CustomPainter {
  final double pct;
  final Color color;
  final bool isDark;

  GradientProgressPainter({
    required this.pct,
    required this.color,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final strokeWidth = 8.0;

    // Background track
    final bgPaint = Paint()
      ..color = isDark ? Colors.white.withOpacity(0.05) : color.withOpacity(0.1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, bgPaint);

    // Gradient Progress
    final progressPaint = Paint()
      ..shader = SweepGradient(
        colors: [color.withOpacity(0.4), color],
        stops: const [0.0, 1.0],
        startAngle: 0.0,
        endAngle: 3.14 * 2,
        transform: const GradientRotation(-1.57), // Starts from top
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -1.57,
      3.14 * 2 * pct,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
