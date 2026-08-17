import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';


String getJobTypeName(String code) {
  switch (code.toUpperCase()) {
    case 'N':
      return 'New Job';
    case 'C':
      return 'Complimentary';
    case 'F':
      return 'FOC';
    case 'W':
      return 'Warranty';
    default:
      return code.isEmpty ? '—' : code;
  }
}

class GlobalWidget {
  // --- Modern Color Palette ---



  static const Color _primaryTeal = Color(0xFF2AAEB3);
  static const Color _bgLight = Color(0xFFFCFDFF);
  static const Color _textPrimary = Color(0xFF101828);
  static const Color _textSecondary = Color(0xFF667085);

  static Widget buildEditableInfoTile({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    required bool isDark,
    bool isHighlight = false,
    TextInputType keyboardType = TextInputType.text,
    TextInputAction textInputAction = TextInputAction.newline,
    Function(String)? onChanged,
  }) {
    const Color primaryTeal = Color(0xFF2AAEB3);
    const Color darkCardColor = Color(0xFF1E293B);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? darkCardColor.withOpacity(0.9) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isHighlight
              ? primaryTeal.withOpacity(0.5)
              : (isDark ? Colors.white10 : Colors.grey[200]!),
          width: isHighlight ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.2 : 0.05),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start, // Important for Multi-line
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: primaryTeal.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: primaryTeal, size: 20),
          ),
          const SizedBox(width: 16),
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
                    letterSpacing: 1.0,
                    color: isDark ? Colors.grey[400] : Colors.grey[500],
                  ),
                ),
                const SizedBox(height: 4),
                TextField(
                  controller: controller,
                  onChanged: onChanged,
                  keyboardType: keyboardType,
                  textInputAction: textInputAction,
                  // --- Multi-line Wrap Logic ---
                  maxLines: null,
                  minLines: 1,
                  // -----------------------------
                  cursorColor: primaryTeal,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : darkCardColor,
                  ),
                  decoration: InputDecoration(
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 4),
                    border: InputBorder.none,
                    hintText: "Enter $label",
                    hintStyle: GoogleFonts.plusJakartaSans(
                      color: Colors.grey[400],
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- GLOBAL LOADING DIALOG ---
  static void showLoading({String message = "Processing Job Card..."}) {
    if (Get.isDialogOpen == true) return;

    final isDark = Get.isDarkMode;

    Get.dialog(
      Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: Center(
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              // Glassmorphism effect
              color: isDark
                  ? const Color(0xFF1E293B).withOpacity(0.9)
                  : Colors.white.withOpacity(0.9),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: isDark ? Colors.white10 : Colors.white,
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // 1. Animated Automotive Loader
                Stack(
                  alignment: Alignment.center,
                  children: [
                    const SizedBox(
                      width: 60,
                      height: 60,
                      child: CircularProgressIndicator(
                        strokeWidth: 3,
                        valueColor: AlwaysStoppedAnimation(Color(0xFF2AAEB3)),
                      ),
                    ),
                    // Inner pulsing icon (Car/Service Icon)
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0.8, end: 1.2),
                      duration: const Duration(milliseconds: 800),
                      curve: Curves.easeInOut,
                      builder: (context, value, child) {
                        return Transform.scale(
                          scale: value,
                          child: const Icon(
                            Icons.directions_car_filled_rounded,
                            color: Color(0xFF2AAEB3),
                            size: 24,
                          ),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // 2. Loading Message
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : const Color(0xFF1E293B),
                    letterSpacing: 0.2,
                  ),
                ),

                const SizedBox(height: 8),

                // 3. Subtitle / Status
                Text(
                  "Updating VTX Systems",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey[500],
                    letterSpacing: 1.1,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      barrierDismissible: false,
    );
  }

  // --- HIDE LOADING ---
  static void hideLoading() {
    if (Get.isDialogOpen == true) {
      Get.back();
    }
  }

  // --- 1. SUCCESS DIALOG ---
  static void showSuccess({
    required String title,
    required String message,
    VoidCallback? onTap,
  }) {
    _showCoreDialog(
      title: title,
      message: message,
      icon: Icons.check_circle_rounded,
      accentColor: _primaryTeal,
      buttonText: "CONTINUE",
      onTap: onTap,
    );
  }

  // --- 2. ERROR DIALOG ---
  static void showError({required String title, required String message}) {
    _showCoreDialog(
      title: title,
      message: message,
      icon: Icons.error_rounded,
      accentColor: const Color(0xFFF04438),
      buttonText: "RETRY",
    );
  }

  // --- 3. WARNING DIALOG ---
  static void showWarning({required String title, required String message}) {
    _showCoreDialog(
      title: title,
      message: message,
      icon: Icons.warning_rounded,
      accentColor: const Color(0xFFF79009),
      buttonText: "GOT IT",
    );
  }

  // --- 4. CONFIRMATION / UPDATE DIALOG ---
  static void showConfirmation({
    required String title,
    required String message,
    required VoidCallback onConfirm,
    String confirmText = "CONFIRM",
    IconData icon = Icons.system_update_rounded,
  }) {
    _showCoreDialog(
      title: title,
      message: message,
      icon: icon,
      accentColor: _primaryTeal,
      buttonText: confirmText,
      onTap: onConfirm,
      isConfirmation: true,
    );
  }

  // --- THE SINGLE CORE ENGINE ---
  static void _showCoreDialog({
    required String title,
    required String message,
    required IconData icon,
    required Color accentColor,
    required String buttonText,
    VoidCallback? onTap,
    bool isConfirmation = false,
  }) {
    Get.dialog(
      BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24),
          child: Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: accentColor.withOpacity(0.12),
                  blurRadius: 40,
                  offset: const Offset(0, 20),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Top Visual Section (Hero Area)
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      height: 110,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [accentColor.withOpacity(0.12), Colors.white],
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: accentColor.withOpacity(0.2),
                            blurRadius: 20,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: Icon(icon, color: accentColor, size: 38),
                    ),
                  ],
                ),

                Padding(
                  padding: const EdgeInsets.fromLTRB(28, 8, 28, 28),
                  child: Column(
                    children: [
                      Text(
                        title,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: _textPrimary,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        message,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.inter(
                          fontSize: 15,
                          color: _textSecondary,
                          height: 1.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Actions
                      Row(
                        children: [
                          if (isConfirmation)
                            Expanded(
                              child: TextButton(
                                onPressed: () => Get.back(),
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 16,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                child: Text(
                                  'Cancel',
                                  style: GoogleFonts.inter(
                                    color: _textSecondary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          if (isConfirmation) const SizedBox(width: 12),
                          Expanded(
                            child: _buildPremiumButton(
                              buttonText,
                              accentColor,
                              () {
                                Get.back();
                                if (onTap != null) onTap();
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      transitionCurve: Curves.easeInOutBack,
    );
  }

  // --- SHARED PREMIUM BUTTON ---
  static Widget _buildPremiumButton(
    String text,
    Color color,
    VoidCallback onPressed,
  ) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: Text(
          text,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  // --- RE-DESIGNED MODERN FIELD ---
  static Widget buildModernField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    required String hint,
    bool isPassword = false,
    bool obscure = false,
    VoidCallback? onSuffixTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "  $label",
          style: GoogleFonts.plusJakartaSans(
            color: _textPrimary,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: TextField(
            controller: controller,
            obscureText: obscure,
            cursorColor: _primaryTeal,
            style: GoogleFonts.inter(
              color: _textPrimary,
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: GoogleFonts.inter(
                color: Colors.grey[400],
                fontSize: 14,
              ),
              prefixIcon: const Icon(
                Icons.person_outline,
                color: _primaryTeal,
                size: 22,
              ),
              suffixIcon: isPassword
                  ? IconButton(
                      icon: Icon(
                        obscure
                            ? Icons.visibility_off_rounded
                            : Icons.visibility_rounded,
                        color: Colors.grey[400],
                        size: 20,
                      ),
                      onPressed: onSuffixTap,
                    )
                  : null,
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(vertical: 18),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: Colors.grey[100]!, width: 1.5),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: _primaryTeal, width: 2),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // --- MODERN SEARCHABLE DROPDOWN ---
  static Widget buildSearchableDropdown({
    required String label,
    required String selectedValue,
    required String hint,
    required IconData icon,
    required List<Map<String, String>> items,
    required Function(String name, String url) onSelect,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "  $label",
          style: GoogleFonts.plusJakartaSans(
            color: _textPrimary,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: () => _showSearchSheet(label, items, onSelect),
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey[100]!, width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Icon(icon, color: _primaryTeal, size: 22),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    selectedValue.isEmpty || selectedValue == "Select"
                        ? hint
                        : selectedValue,
                    style: GoogleFonts.inter(
                      color: selectedValue.isEmpty || selectedValue == "Select"
                          ? Colors.grey[400]
                          : _textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                Icon(Icons.expand_more_rounded, color: Colors.grey[400]),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // --- INTERNAL SEARCH SHEET ---
  static void _showSearchSheet(
    String title,
    List<Map<String, String>> items,
    Function(String, String) onSelect,
  ) {
    final RxList<Map<String, String>> filteredItems =
        RxList<Map<String, String>>(items);
    final TextEditingController searchController = TextEditingController();

    Get.bottomSheet(
      Container(
        height: Get.height * 0.7,
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: Column(
          children: [
            // Drag Handle
            Container(
              width: 40,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 20),

            // Header
            Text(
              "Select $title",
              style: GoogleFonts.plusJakartaSans(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: _textPrimary,
              ),
            ),
            const SizedBox(height: 20),

            // Search Bar
            TextField(
              controller: searchController,
              onChanged: (val) {
                filteredItems.value = items
                    .where(
                      (element) => element['name']!.toLowerCase().contains(
                        val.toLowerCase(),
                      ),
                    )
                    .toList();
              },
              decoration: InputDecoration(
                hintText: "Search...",
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: _primaryTeal,
                ),
                filled: true,
                fillColor: Color(0xFFF9FAFB),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // List
            Expanded(
              child: Obx(
                () => ListView.separated(
                  itemCount: filteredItems.length,
                  separatorBuilder: (context, index) =>
                      Divider(color: Colors.grey[50]),
                  itemBuilder: (context, index) {
                    final item = filteredItems[index];
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                      title: Text(
                        item['name']!,
                        style: GoogleFonts.inter(
                          fontWeight: FontWeight.w600,
                          color: _textPrimary,
                        ),
                      ),
                      subtitle: Text(
                        item['url']!,
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: _textSecondary,
                        ),
                      ),
                      trailing: const Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 14,
                        color: Colors.grey,
                      ),
                      onTap: () {
                        onSelect(item['name']!, item['url']!);
                        Get.back();
                      },
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  static Widget buildEmptyState(BuildContext context, bool isDark) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Icon Container with a soft background splash
        Container(
          padding: const EdgeInsets.all(40),
          decoration: BoxDecoration(
            color: isDark ? Colors.grey[900] : Colors.blue[50],
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.car_crash_sharp,
            size: 80,
            color: isDark ? Colors.blueAccent : Colors.blue[400],
          ),
        ),
        const SizedBox(height: 24),
        // Main Heading
        Text(
          "No Jobs Found",
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        const SizedBox(height: 12),
        // Descriptive Subtext
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Text(
            "We couldn't find any jobs matching your criteria. Try adjusting your filters or pull down to refresh.",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: isDark ? Colors.grey[400] : Colors.grey[600],
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }

}
