import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:vtx_new/AppData/Routes.dart';

class SplashController extends GetxController {
  static const int splashDuration = 3; // seconds

  @override
  void onInit() {
    super.onInit();
    _navigateToLogin();
  }

  void _navigateToLogin() {
    Future.delayed(const Duration(seconds: splashDuration), () {
      Get.offAllNamed(AppRoutes.login);
    });
  }
}