import 'package:get/get_navigation/src/routes/get_route.dart';
import 'package:vtx_new/Screen/DashBoard/AdminDashBoard/AdminDashBoardDesing.dart';
import 'package:vtx_new/Screen/DashBoard/SupervisorDashBoardDesing/SupervisorDashBoardDesing.dart';
 import 'package:vtx_new/Screen/Login/LoginDesign.dart';
import 'package:vtx_new/Screen/Modules/CommonScreen/JobDetails/JobDetailsDesign.dart';
import 'package:vtx_new/Screen/Modules/CommonScreen/Performance/PerformanceDesign.dart';
import 'package:vtx_new/Screen/Modules/CommonScreen/Reports/ReportDesign.dart';
import 'package:vtx_new/Screen/Modules/Delivery/DeliveryDetail/DeliveryDetailDesing.dart';
import 'package:vtx_new/Screen/Modules/Delivery/DeliveryJobs/DeliveryJobDesign.dart';
import 'package:vtx_new/Screen/Modules/Dismantling/DismantlingDetail/DismantlingDetailDesing.dart';
import 'package:vtx_new/Screen/Modules/Dismantling/DismantlingJobs/DismantligJobDesign.dart';
import 'package:vtx_new/Screen/Modules/HydroDipping/HydroDippingDetail/HydroDippingDetailDesing.dart';
import 'package:vtx_new/Screen/Modules/HydroDipping/HydroDippingJobs/HydroDippingJobDesign.dart';
import 'package:vtx_new/Screen/Modules/Leather/LeatherDetail/LeatherDetailDesing.dart';
import 'package:vtx_new/Screen/Modules/Leather/LeatherJobs/LeatherJobDesign.dart';
import 'package:vtx_new/Screen/Modules/Painting/PaintingDetail/PaintingDetailDesing.dart';
import 'package:vtx_new/Screen/Modules/Painting/PaintingJobs/PaintingJobDesign.dart';
import 'package:vtx_new/Screen/Modules/Quality/QualityDetail/QualityDetailDesing.dart';
import 'package:vtx_new/Screen/Modules/Quality/QualityJobs/QualityJobDesign.dart';
import 'package:vtx_new/Screen/Modules/Refitting/RefittingDetail/RefittingDetailDesing.dart';
import 'package:vtx_new/Screen/Modules/Refitting/RefittingJobs/RefittingJobDesign.dart';
import 'package:vtx_new/Screen/Splash/SplashDesign.dart';

class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String forgotPassword = '/forgot-password';
  static const String dashboardAdmin = '/dashboardAdmin';
  static const String dashboardSupervisor = '/dashboardSupervisor';

  static const String viewjob = '/viewjob';

  // DISMANTLING
  static const String dismantlingjob = '/dismantlingjob';
  static const String dismantlingdetails = '/dismantlingdetails';

  // PAINTING
  static const String paintingjob = '/paintingjob';
  static const String paintingdetails = '/paintingdetails';

  // LEATHER
  static const String leatherjob = '/leatherjob';
  static const String leatherdetails = '/leatherdetails';

  // HYDRODIPPING
  static const String hydrodippingjob = '/hydrodippingjob';
  static const String hydrodippingdetails = '/hydrodippingdetails';

  // REFITTING
  static const String refittingjob = '/refittingjob';
  static const String refittingdetails = '/refittingdetails';

  // QUALITY
  static const String qualityjob = '/qualityjob';
  static const String qualitydetails = '/qualitydetails';

  // DELVIERY
  static const String deliveryjob = '/deliveryjob';
  static const String deliverydetails = '/deliverydetails';

  // REPORTS

  static const String reports = '/reports';
  static const String performance = '/performance';

}

class AppPages {
  static final routes = [
    GetPage(name: AppRoutes.splash, page: () => SplashDesign()),
    GetPage(name: AppRoutes.login, page: () => LoginDesign()),

    // Add dashboard pages here:
    GetPage(name: AppRoutes.dashboardAdmin, page: () => AdminDashBoardDesing()),
    GetPage(
      name: AppRoutes.dashboardSupervisor,
      page: () => SupervisorDashBoardDesing(),
    ),

    GetPage(name: AppRoutes.viewjob, page: () => JobDetailsDesign()),

    // DISMANTLING
    GetPage(name: AppRoutes.dismantlingjob, page: () => DismantlingJobDesign()),
    GetPage(name: AppRoutes.dismantlingdetails, page: () => DismantlingDetailDesing()),

    // PAINTING

    GetPage(name: AppRoutes.paintingjob, page: () => PaintingJobDesign()),
    GetPage(name: AppRoutes.paintingdetails, page: () => PaintingDetailDesing()),

    // LEATHER

    GetPage(name: AppRoutes.leatherjob, page: () => LeatherJobDesign()),
    GetPage(name: AppRoutes.leatherdetails, page: () => LeatherDetailDesing()),

    // HYDRO DIPPING

    GetPage(name: AppRoutes.hydrodippingjob, page: () => HydroDippingJobDesign()),
    GetPage(name: AppRoutes.hydrodippingdetails, page: () => HydroDippingDetailDesing()),

    // REFITTING

    GetPage(name: AppRoutes.refittingjob, page: () => RefittingJobDesign()),
    GetPage(name: AppRoutes.refittingdetails, page: () => RefittingDetailDesing()),

    // QUALITY

    GetPage(name: AppRoutes.qualityjob, page: () => QualityJobDesign()),
    GetPage(name: AppRoutes.qualitydetails, page: () => QualityDetailDesing()),

    // DELIVERY

    GetPage(name: AppRoutes.deliveryjob, page: () => DeliveryJobDesign()),
    GetPage(name: AppRoutes.deliverydetails, page: () => DeliveryDetailDesing()),


    // DELIVERY

    GetPage(name: AppRoutes.reports, page: () => ReportDesign()),
    GetPage(name: AppRoutes.performance, page: () => PerformanceDesign()),


  ];
}
