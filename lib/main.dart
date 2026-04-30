import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vtx_new/ApiServices/SapService.dart';
import 'package:vtx_new/AppData/AppThemes.dart';
import 'package:vtx_new/AppData/Routes.dart';
import 'package:vtx_new/AppData/SessionManager.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized(); // ✅ MUST be first

  // ✅ Initialize Session Manager safely
  try {
    await SessionManager.instance.init().timeout(
      const Duration(seconds: 7),
      onTimeout: () {
        debugPrint("SessionManager: Initialization timed out.");
      },
    );
  } catch (e) {
    debugPrint("SessionManager: Critical Init Error: $e");
  }

  Get.put<SAPService>(SAPService(), permanent: true);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'VTX',
      debugShowCheckedModeBanner: false,

      // Themes
      theme: AppThemes.light,
      darkTheme: AppThemes.dark,
      themeMode: ThemeMode.system,

      // Routing
      initialRoute: AppRoutes.splash,
      getPages: AppPages.routes,

      // Smooth transition
      defaultTransition: Transition.fade,
      transitionDuration: const Duration(milliseconds: 400),
    );
  }
}
