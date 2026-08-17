import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:vtx_new/ApiServices/ApiService.dart';
import 'package:vtx_new/AppData/AppColors.dart';
import 'package:vtx_new/AppData/AppConfig.dart';
import 'package:vtx_new/AppData/Routes.dart';
import 'package:vtx_new/AppData/SessionManager.dart';
import 'package:vtx_new/GlobalWidget/GlobalWidget.dart';

class LoginController extends GetxController {
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  final RxString selectedDatabase = 'Select'.obs;
  final RxBool rememberMe = false.obs;
  final RxBool isLoading = false.obs;
  final RxBool isPasswordVisible = false.obs;
  final RxBool isAllPermissionsGranted = false.obs;

  final SessionManager _session = SessionManager.instance;
  final ApiService _apiService = ApiService.instance;

  final List<Map<String, String>> databases = [
    {
      'name': 'VTX Test',
      'url': 'http://amgsap-crm.dyndns.org:2326',
      'databasename': 'TEST_VTX_22072025',
    },
  ];

  var mobVersion = 0.0.obs;

  @override
  void onInit() {
    super.onInit();

    // ✅ Direct assign (no parsing needed)
    mobVersion.value = AppConfig.mobVersion;

    _loadSavedCredentials();
    checkPermissions();
  }

  @override
  void onClose() {
    usernameController.dispose();
    passwordController.dispose();
    super.onClose();
  }

  Future<void> checkPermissions() async {
    isLoading.value = true;

    try {
      final cameraGranted = await _requestCameraPermission();
      final galleryGranted = await _requestGalleryPermission();
      final notificationGranted = await _requestNotificationPermission();

      isAllPermissionsGranted.value =
          cameraGranted && galleryGranted && notificationGranted;

      if (!isAllPermissionsGranted.value) {
        _showPermissionDialog(
          "Camera, Gallery, and Notification permissions are required for full app functionality.",
          missingPermissions: _getMissingPermissionsMessage(
            cameraGranted,
            galleryGranted,
            notificationGranted,
          ),
        );
      }
    } catch (e) {
      debugPrint('Permission check error: $e');
      _showPermissionDialog(
        'Error checking permissions. Please grant permissions manually.',
      );
    } finally {
      isLoading.value = false;
    }
  }

  String _getMissingPermissionsMessage(
    bool camera,
    bool gallery,
    bool notification,
  ) {
    List<String> missing = [];
    if (!camera) missing.add("Camera");
    if (!gallery) missing.add("Gallery");
    if (!notification) missing.add("Notification");
    return "Missing permissions: ${missing.join(', ')}";
  }

  Future<bool> _requestCameraPermission() async {
    final status = await Permission.camera.request();

    if (status.isGranted) {
      return true;
    } else if (status.isPermanentlyDenied) {
      _showOpenSettingsDialog("Camera permission is permanently denied.");
      return false;
    } else {
      return false;
    }
  }

  Future<bool> _requestGalleryPermission() async {
    if (Platform.isIOS) {
      final status = await Permission.photos.request();
      if (status.isGranted) {
        return true;
      } else if (status.isPermanentlyDenied) {
        _showOpenSettingsDialog("Gallery permission is permanently denied.");
        return false;
      }
      return false;
    } else if (Platform.isAndroid) {
      if (await _isAndroid13OrHigher()) {
        final photosStatus = await Permission.photos.request();
        final videosStatus = await Permission.videos.request();

        if (photosStatus.isGranted || videosStatus.isGranted) {
          return true;
        }

        if (photosStatus.isPermanentlyDenied ||
            videosStatus.isPermanentlyDenied) {
          _showOpenSettingsDialog("Gallery permission is permanently denied.");
        }
        return false;
      } else {
        final storageStatus = await Permission.storage.request();

        if (storageStatus.isGranted) {
          return true;
        } else if (storageStatus.isPermanentlyDenied) {
          _showOpenSettingsDialog("Storage permission is permanently denied.");
          return false;
        }
        return false;
      }
    }
    return false;
  }

  Future<bool> _requestNotificationPermission() async {
    if (Platform.isAndroid && await _isAndroid13OrHigher()) {
      final status = await Permission.notification.request();

      if (status.isGranted) {
        return true;
      } else if (status.isPermanentlyDenied) {
        _showOpenSettingsDialog(
          "Notification permission is permanently denied.",
        );
        return false;
      }
      return false;
    }
    return true;
  }

  Future<bool> _isAndroid13OrHigher() async {
    if (Platform.isAndroid) {
      return await Permission.notification.isGranted != null;
    }
    return false;
  }

  void _showOpenSettingsDialog(String message) {
    Get.dialog(
      Dialog(
        backgroundColor: AppColors.background,
        elevation: 4, // Subtle shadow for depth
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header with Settings Icon
            Container(
              height: 90,
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.surface, // Clean off-white header
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(20),
                ),
                border: const Border(
                  bottom: BorderSide(color: AppColors.border, width: 1),
                ),
              ),
              child: const Icon(
                Icons.settings_suggest_rounded,
                color: AppColors.primaryTeal,
                size: 44,
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Text(
                    'Permission Required',
                    style: GoogleFonts.inter(
                      // Using Inter instead of Orbitron
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 32),
                  Row(
                    children: [
                      Expanded(
                        child: TextButton(
                          onPressed: () => Get.back(),
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          child: const Text(
                            'CANCEL',
                            style: TextStyle(
                              color: AppColors.textTertiary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            Get.back();
                            openAppSettings();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryTeal,
                            foregroundColor:
                                Colors.white, // White text on Teal button
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'OPEN SETTINGS',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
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
      barrierDismissible: false,
      barrierColor: Colors.black54, // Standard dimmed background
    );
  }

  void _showPermissionDialog(String message, {String? missingPermissions}) {
    Get.dialog(
      Dialog(
        backgroundColor: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header with a soft Teal background
            Container(
              height: 100,
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.primaryTeal.withOpacity(0.08),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(20),
                ),
              ),
              child: const Icon(
                Icons.security_outlined, // Changed to a cleaner icon
                color: AppColors.primaryTeal,
                size: 48,
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
              child: Column(
                children: [
                  Text(
                    'Access Required',
                    style: GoogleFonts.inter(
                      // Professional font
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                      height: 1.5,
                    ),
                  ),
                  if (missingPermissions != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Text(
                        missingPermissions,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: AppColors.primaryTeal,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 32),

                  // Action Buttons
                  Row(
                    children: [
                      Expanded(
                        child: TextButton(
                          onPressed: () => Get.back(),
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'EXIT',
                            style: TextStyle(
                              color: AppColors.textTertiary,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            Get.back();
                            checkPermissions();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryTeal,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'RETRY',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1,
                            ),
                          ),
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
      barrierDismissible: false,
      barrierColor: Colors.black.withOpacity(0.5), // Standard dimmed background
    );
  }

  void _loadSavedCredentials() {
    if (_session.isCheckedIn()) {
      usernameController.text = _session.getSavedUser();
      passwordController.text = _session.getSavedPass();
      rememberMe.value = true;
    }
  }

  void onRememberMeChanged(bool? value) {
    rememberMe.value = value ?? false;
    if (rememberMe.value) {
      _session.saveCredentials(
        usernameController.text.trim(),
        passwordController.text.trim(),
        true,
      );
    } else {
      _session.saveCredentials('', '', false);
    }
  }

  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  void selectDatabase(String name, String url, String databasename) {
    selectedDatabase.value = name;
    ApiService.baseUrl = url;
    ApiService.dbname = databasename;

    _session.saveURL(url);
    Get.back();
  }

  void showDatabasePicker() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 1. Modern Drag Handle
            Container(
              width: 40,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 24),

            // 2. Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primaryTeal.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.storage_rounded,
                    color: AppColors.primaryTeal,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'Select Environment',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // 3. Dynamic Database List
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  children: databases.map((db) {
                    bool isSelected = selectedDatabase.value == db['name'];

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: InkWell(
                        onTap: () {
                          selectDatabase(
                            db['name']!,
                            db['url']!,
                            db['databasename']!,
                          );
                          Get.back(); // Close sheet
                        },
                        borderRadius: BorderRadius.circular(16),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 18,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.primaryTeal.withOpacity(0.05)
                                : Colors.grey[50],
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.primaryTeal
                                  : Colors.grey[200]!,
                              width: 1.5,
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      db['name']!,
                                      style: GoogleFonts.inter(
                                        fontWeight: isSelected
                                            ? FontWeight.w700
                                            : FontWeight.w600,
                                        fontSize: 16,
                                        color: isSelected
                                            ? AppColors.primaryTeal
                                            : AppColors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      db['url']!.replaceFirst('https://', ''),
                                      style: GoogleFonts.inter(
                                        fontSize: 12,
                                        color: AppColors.textTertiary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (isSelected)
                                const Icon(
                                  Icons.check_circle_rounded,
                                  color: AppColors.primaryTeal,
                                )
                              else
                                Icon(
                                  Icons.arrow_forward_ios_rounded,
                                  size: 14,
                                  color: Colors.grey[400],
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent, // Required for rounded corners
    );
  }

  void onLoginPressed() async {
    if (!isAllPermissionsGranted.value) {
      await checkPermissions();

      if (!isAllPermissionsGranted.value) {
        GlobalWidget.showWarning(
          title: 'Access Required',
          message:
              'Please grant all requested permissions to proceed with login.',
        );
        return;
      }
    }

    if (usernameController.text.trim().isEmpty) {
      GlobalWidget.showWarning(
        title: 'Validation',
        message: 'Enter a valid User ID!',
      );
      return;
    }

    if (passwordController.text.trim().isEmpty) {
      GlobalWidget.showWarning(
        title: 'Validation',
        message: 'Password cannot be empty!',
      );
      return;
    }

    if (selectedDatabase.value == 'Select') {
      GlobalWidget.showWarning(
        title: 'Configuration',
        message: 'Please select a database!',
      );
      return;
    }

    checkVersionAndLogin();
  }

  Future<void> checkVersionAndLogin() async {
    debugPrint("checkVersionAndLogin   Calling ");
    try {
      double latestVersion = await _apiService.checkVersion(
        formId: 1, // ✅ FIXED
        code: "",
      );

      debugPrint("Latest: $latestVersion | Current: ${mobVersion.value}");

      if (latestVersion > mobVersion.value) {
        GlobalWidget.showError(
          title: 'Update Required',
          message: 'Please update the app to latest version',
        );
        return;
      }

      if (latestVersion < mobVersion.value) {
        GlobalWidget.showError(
          title: 'Version Error',
          message: 'App version mismatch, contact admin',
        );
        return;
      }

      // ✅ Only login if version matches
      await login();
    } catch (e) {
      GlobalWidget.showError(title: 'Error', message: e.toString());
    }
  }

  Future<void> login() async {
    if (usernameController.text.trim().isEmpty) {
      GlobalWidget.showError(
        title: 'Validation Error',
        message: 'Please enter username',
      );
      return;
    }

    if (passwordController.text.trim().isEmpty) {
      GlobalWidget.showError(
        title: 'Validation Error',
        message: 'Please enter password',
      );
      return;
    }

    isLoading.value = true;

    try {
      final userData = await _apiService.login(
        userId: usernameController.text.trim(),
        password: passwordController.text.trim(),
      );

      debugPrint('User Data Received: $userData');

      if (userData != null && userData.isNotEmpty) {
        await SessionManager.instance.saveLoginData(userData);

        debugPrint('Login ID: ${SessionManager.instance.getULoginId()}');
        debugPrint('User Name: ${SessionManager.instance.getUSaleEmp()}');
        debugPrint('Dept: ${SessionManager.instance.getDepartmentName()}');

        if (userData['SAPUrl'] != null) {
          await SessionManager.instance.saveURL(userData['SAPUrl']);
        }

        if (rememberMe.value) {
          await SessionManager.instance.saveCredentials(
            usernameController.text.trim(),
            passwordController.text.trim(),
            true,
          );
        }

        usernameController.clear();
        passwordController.clear();

        isLoading.value = false;

        GlobalWidget.showSuccess(
          title: 'Authorized',
          message: 'Welcome ${userData['U_SaleEmp'] ?? ''}',
          onTap: () {
            Get.back();
            navigateToDashboard();
          },
        );
      } else {
        isLoading.value = false;
        GlobalWidget.showError(
          title: 'Auth Error',
          message: 'Invalid credentials',
        );
      }
    } catch (e) {
      isLoading.value = false;
      GlobalWidget.showError(title: 'Login Failed', message: e.toString());
    }
  }

  void navigateToDashboard() {
    final dept = _session.getUDsg();
    final deptid = _session.getUDept();

    String route;

    switch (dept) {
      case 'FM':
        route = AppRoutes.dashboardFactory;
        break;
      case 'A':
        route = AppRoutes.dashboardAdmin;
        break;
      case 'EX':
        route = AppRoutes.dashboardSupervisor;
        break;
      default:
        route = AppRoutes.dashboardSupervisor;
    }

    Get.offAllNamed(route);
  }
}
