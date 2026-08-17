import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:vtx_new/AppData/AppColors.dart';
import 'package:vtx_new/AppData/AppConfig.dart';
import 'package:vtx_new/AppData/Routes.dart';
import 'package:vtx_new/GlobalWidget/GlobalWidget.dart';
import 'package:vtx_new/Screen/Login/LoginController.dart';

class LoginDesign extends StatefulWidget {
  const LoginDesign({super.key});

  @override
  State<LoginDesign> createState() => _LoginDesignState();
}

class _LoginDesignState extends State<LoginDesign> {
  final LoginController controller = Get.put(LoginController());

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      // Adapt background color to theme
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Stack(
        children: [
          // 1. Dynamic Background Decoration
          Positioned(
            top: -100,
            right: -100,
            child: _buildCircle(400, AppColors.primaryTeal.withOpacity(isDark ? 0.05 : 0.1)),
          ),
          Positioned(
            bottom: -50,
            left: -50,
            child: _buildCircle(300, AppColors.primaryTeal.withOpacity(isDark ? 0.03 : 0.05)),
          ),

          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 60),

                  // Logo Container - Adapt color to theme
                  Hero(
                    tag: 'logo',
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: theme.cardColor,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(isDark ? 0.3 : 0.05),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          )
                        ],
                      ),
                      child: Image.asset('assets/images/artboard1.png', height: 100),
                    ),
                  ),

                  const SizedBox(height: 24),

                  Text(
                    "VTX & ROX",
                    style: GoogleFonts.plusJakartaSans(
                      color: theme.textTheme.headlineLarge?.color,
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1,
                    ),
                  ),

                  const SizedBox(height: 40),

                  // 3. The Theme-Aware Premium Card
                  _buildPremiumCard(context, theme, isDark),

                  const SizedBox(height: 30),

                  Text(
                    'Version ${AppConfig.mobVersionName}',
                    style: GoogleFonts.inter(
                        color: theme.hintColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),

          Obx(() => controller.isLoading.value
              ? _buildLoadingOverlay()
              : const SizedBox.shrink()),
        ],
      ),
    );
  }

  Widget _buildPremiumCard(BuildContext context, ThemeData theme, bool isDark) {
    return Container(
      margin: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.4 : 0.06),
            blurRadius: 40,
            offset: const Offset(0, 20),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            padding: const EdgeInsets.all(32.0),
            decoration: BoxDecoration(
              // Gradient adapts based on Dark/Light mode
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  theme.cardColor.withOpacity(isDark ? 0.8 : 0.95),
                  theme.cardColor.withOpacity(isDark ? 0.6 : 0.85),
                ],
              ),
              borderRadius: BorderRadius.circular(32),
              border: Border.all(
                color: isDark ? Colors.white10 : Colors.white.withOpacity(0.5),
                width: 1.5,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome Back',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: theme.textTheme.titleLarge?.color,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Enter your credentials to continue',
                  style: GoogleFonts.inter(
                    color: theme.hintColor,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 32),

                GlobalWidget.buildModernField(
                  label: 'User ID',
                  controller: controller.usernameController,
                  icon: Icons.alternate_email_rounded,
                  hint: 'User Name',
                ),

                const SizedBox(height: 20),

                Obx(() => GlobalWidget.buildModernField(
                  label: 'Password',
                  controller: controller.passwordController,
                  icon: Icons.lock_outline_rounded,
                  hint: '••••••••',
                  isPassword: true,
                  obscure: !controller.isPasswordVisible.value,
                  onSuffixTap: controller.togglePasswordVisibility,
                )),

                const SizedBox(height: 24),
                _buildDatabasePicker(theme, isDark),

                const SizedBox(height: 16),
                _buildRememberMe(theme),

                const SizedBox(height: 32),
                _buildLoginButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDatabasePicker(ThemeData theme, bool isDark) {
    return Obx(() => InkWell(
      onTap: controller.showDatabasePicker,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          // Uses theme colors instead of Colors.grey[50]
          color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey[100],
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: isDark ? Colors.white10 : Colors.grey[300]!),
        ),
        child: Row(
          children: [
            const Icon(Icons.storage, color: AppColors.primaryTeal, size: 20),
            const SizedBox(width: 12),
            Text(
              controller.selectedDatabase.value,
              style: GoogleFonts.inter(
                  color: theme.textTheme.bodyLarge?.color,
                  fontWeight: FontWeight.w600),
            ),
            const Spacer(),
            Icon(Icons.expand_more_rounded, color: theme.hintColor),
          ],
        ),
      ),
    ));
  }

  Widget _buildRememberMe(ThemeData theme) {
    return Obx(() => InkWell(
      onTap: () => controller.onRememberMeChanged(!controller.rememberMe.value),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Checkbox(
            value: controller.rememberMe.value,
            onChanged: controller.onRememberMeChanged,
            activeColor: AppColors.primaryTeal,
            checkColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
          ),
          Text('Keep me logged in',
              style: GoogleFonts.inter(
                  color: theme.hintColor,
                  fontSize: 14,
                  fontWeight: FontWeight.w500)),
        ],
      ),
    ));
  }

  Widget _buildCircle(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
    );
  }

  Widget _buildLoginButton() {
    return Container(
      width: double.infinity,
      height: 58,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryTeal.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          )
        ],
      ),
      child: ElevatedButton(
        onPressed: controller.onLoginPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryTeal,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          elevation: 0,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Sign In',
                style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(width: 10),
            const Icon(Icons.arrow_forward_rounded, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingOverlay() => Container(
      color: Colors.black26,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
        child: const Center(
            child: CircularProgressIndicator(color: AppColors.primaryTeal)),
      ));
}