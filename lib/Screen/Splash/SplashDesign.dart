import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:vtx_new/AppData/AppColors.dart';
import 'package:vtx_new/AppData/AppConfig.dart';
import 'package:vtx_new/Screen/Splash/SplashController.dart';

class SplashDesign extends StatelessWidget {
  const SplashDesign({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(SplashController());

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Subtle Top Right Accent (Soft, not glowing)
          Positioned(
            top: -50,
            right: -50,
            child: CircleAvatar(
              radius: 100,
              backgroundColor: AppColors.primaryTeal.withOpacity(0.03),
            ),
          ),

          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Minimalist Logo
                SizedBox(
                  height: 180, // Slightly smaller for elegance
                  child: Image.asset(
                    'assets/images/artboard1.png',
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(height: 60),

                // Professional Brand Title
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "VTX",
                      style: GoogleFonts.inter(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryTeal,
                        letterSpacing: -0.5,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Text(
                        "&",
                        style: GoogleFonts.inter(
                          color: AppColors.textTertiary,
                          fontSize: 24,
                          fontWeight: FontWeight.w300,
                        ),
                      ),
                    ),
                    Text(
                      "ROX",
                      style: GoogleFonts.inter(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Subtitle with wider tracking for a premium feel
                Text(
                  "AUTOMOTIVE INTELLIGENCE",
                  style: GoogleFonts.inter(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 3.5,
                  ),
                ),
              ],
            ),
          ),

          // Footer
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 60),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryTeal),
                    ),
                  ),
                  const SizedBox(height: 32),
                  Text(
                    "Version ${AppConfig.mobVersionName}",
                    style: GoogleFonts.inter(
                      color: AppColors.textTertiary,
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}