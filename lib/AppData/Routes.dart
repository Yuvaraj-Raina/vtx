import 'package:get/get_navigation/src/routes/get_route.dart';
import 'package:vtx_new/Screen/AdminModule/AdminDashBoard/AdminDashBoardDesign.dart';
import 'package:vtx_new/Screen/AdminModule/AlterJob/AlterJobDesign.dart';
import 'package:vtx_new/Screen/AdminModule/CreateJob/CreateJobDesign.dart';
import 'package:vtx_new/Screen/Login/LoginDesign.dart';
import 'package:vtx_new/Screen/Splash/SplashDesign.dart';

import '../Screen/ExecutorDashBoard/Modules/CommonScreen/JobDetails/JobDetailsDesign.dart';
import '../Screen/ExecutorDashBoard/Modules/Delivery/DeliveryDetail/DeliveryDetailDesing.dart';
import '../Screen/ExecutorDashBoard/Modules/Delivery/DeliveryJobs/DeliveryJobDesign.dart';
import '../Screen/ExecutorDashBoard/Modules/Dismantling/DismantlingDetail/DismantlingDetailDesing.dart';
import '../Screen/ExecutorDashBoard/Modules/Dismantling/DismantlingJobs/DismantligJobDesign.dart';
import '../Screen/ExecutorDashBoard/Modules/HydroDipping/HydroDippingDetail/HydroDippingDetailDesing.dart';
import '../Screen/ExecutorDashBoard/Modules/HydroDipping/HydroDippingJobs/HydroDippingJobDesign.dart';
import '../Screen/ExecutorDashBoard/Modules/Leather/LeatherDetail/LeatherDetailDesing.dart';
import '../Screen/ExecutorDashBoard/Modules/Leather/LeatherJobs/LeatherJobDesign.dart';
import '../Screen/ExecutorDashBoard/Modules/Painting/PaintingDetail/PaintingDetailDesing.dart';
import '../Screen/ExecutorDashBoard/Modules/Painting/PaintingJobs/PaintingJobDesign.dart';
import '../Screen/ExecutorDashBoard/Modules/Quality/QualityDetail/QualityDetailDesing.dart';
import '../Screen/ExecutorDashBoard/Modules/Quality/QualityJobs/QualityJobDesign.dart';
import '../Screen/ExecutorDashBoard/Modules/Refitting/RefittingDetail/RefittingDetailDesing.dart';
import '../Screen/ExecutorDashBoard/Modules/Refitting/RefittingJobs/RefittingJobDesign.dart';
import '../Screen/ExecutorDashBoard/SupervisorDashBoard/SupervisorDashBoardDesing.dart';
import '../Screen/FactoryModule/FactoryDashBoard/FactoryDashBoardDesing.dart';
import '../Screen/FactoryModule/ToBeAssignedDetail/ToBeAssignedDetailDesign.dart';
import '../Screen/FactoryModule/ToBeAssignedJobs/ToBeAssignedJobDesing.dart';
import '../Screen/FactoryModule/TotalAssignesJobs/TotalAssignedJobDesign.dart';
import '../Screen/Reports/Performance/PerformanceDesign.dart';
import '../Screen/Reports/Reports/ChassisReport/ChassisReportDesign.dart';
import '../Screen/Reports/Reports/JobCardReport/ReportDesign.dart';

class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String forgotPassword = '/forgot-password';
  static const String dashboardFactory = '/dashboardFactory';
  static const String dashboardSupervisor = '/dashboardSupervisor';
  static const String dashboardAdmin = '/dashboardAdmin';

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

  static const String jobreports = '/jobreports';
  static const String performance = '/performance';
  static const String chassisreports = '/chassisreports';

  // FACTORY MODULES

  static const String tobeassigned = '/tobeassigned';
  static const String factoryassign = '/factoryassign';
  static const String factorytotaljob = '/factorytotaljob';

  // ADMIN MODULES

  static const String createjob = '/createjob';
  static const String alterjob = '/alterjob';
}

class AppPages {
  static final routes = [
    GetPage(name: AppRoutes.splash, page: () => SplashDesign()),
    GetPage(name: AppRoutes.login, page: () => LoginDesign()),

    // Add dashboard pages here:
    GetPage(
      name: AppRoutes.dashboardFactory,
      page: () => FactoryDashBoardDesing(),
    ),
    GetPage(
      name: AppRoutes.dashboardSupervisor,
      page: () => SupervisorDashBoardDesing(),
    ),
    GetPage(name: AppRoutes.dashboardAdmin, page: () => AdminDashBoardDesign()),

    GetPage(name: AppRoutes.viewjob, page: () => JobDetailsDesign()),

    // DISMANTLING
    GetPage(name: AppRoutes.dismantlingjob, page: () => DismantlingJobDesign()),
    GetPage(
      name: AppRoutes.dismantlingdetails,
      page: () => DismantlingDetailDesing(),
    ),

    // PAINTING
    GetPage(name: AppRoutes.paintingjob, page: () => PaintingJobDesign()),
    GetPage(
      name: AppRoutes.paintingdetails,
      page: () => PaintingDetailDesing(),
    ),

    // LEATHER
    GetPage(name: AppRoutes.leatherjob, page: () => LeatherJobDesign()),
    GetPage(name: AppRoutes.leatherdetails, page: () => LeatherDetailDesing()),

    // HYDRO DIPPING
    GetPage(
      name: AppRoutes.hydrodippingjob,
      page: () => HydroDippingJobDesign(),
    ),
    GetPage(
      name: AppRoutes.hydrodippingdetails,
      page: () => HydroDippingDetailDesing(),
    ),

    // REFITTING
    GetPage(name: AppRoutes.refittingjob, page: () => RefittingJobDesign()),
    GetPage(
      name: AppRoutes.refittingdetails,
      page: () => RefittingDetailDesing(),
    ),

    // QUALITY
    GetPage(name: AppRoutes.qualityjob, page: () => QualityJobDesign()),
    GetPage(name: AppRoutes.qualitydetails, page: () => QualityDetailDesing()),

    // DELIVERY
    GetPage(name: AppRoutes.deliveryjob, page: () => DeliveryJobDesign()),
    GetPage(
      name: AppRoutes.deliverydetails,
      page: () => DeliveryDetailDesing(),
    ),

    // DELIVERY
    GetPage(name: AppRoutes.jobreports, page: () => ReportDesign()),
    GetPage(name: AppRoutes.performance, page: () => PerformanceDesign()),
    GetPage(name: AppRoutes.chassisreports, page: () => ChassisReportDesign()),

    GetPage(name: AppRoutes.factoryassign, page: () => ToBeAssignedJobDesing()),
    GetPage(name: AppRoutes.factorytotaljob, page: () => TotalAssignedJobDesign()),
    GetPage(
      name: AppRoutes.tobeassigned,
      page: () => ToBeAssignedDetailDesign(),
    ),

    GetPage(name: AppRoutes.createjob, page: () => CreateJobDesign()),
    GetPage(
      name: AppRoutes.alterjob,
      page: () => AlterJobDesign(),
    ),
  ];
}
