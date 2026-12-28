import 'package:flutter/material.dart';
import '../../features/acquirers/presentation/screens/acquirers_screen.dart';
import '../../features/device_management/presentation/screens/device_management_screen.dart';
import '../../features/administration/data/models/user_detail_item_model.dart';
import '../../features/administration/presentation/screens/merchant_management_screen.dart';
import '../../features/administration/presentation/screens/role_management_screen.dart';
import '../../features/administration/presentation/screens/user_detail_screen.dart';
import '../../features/administration/presentation/screens/user_management_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/profile_screen.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/home/presentation/screens/dashboard_screen.dart';

import '../../features/model_management/presentation/screens/model_management_screen.dart';

import '../../features/history/presentation/screens/history_screen.dart';
import '../../features/reports/presentation/screens/device_connection_report_screen.dart';
import '../../features/reports/presentation/screens/device_heart_beat_history_screen.dart';
import '../../features/reports/presentation/screens/device_search_report_screen.dart';
import '../../features/reports/presentation/screens/parameters_status_screen.dart';
import '../../features/reports/presentation/screens/rki_keys_status_screen.dart';
import '../../features/reports/presentation/screens/swap_device_status_screen.dart';
import '../../features/reports/presentation/screens/system_audit_report_screen.dart';
import '../../features/reviews/presentation/screens/all_requests_screen.dart';
import '../../features/device_management/data/models/device_item_model.dart';
import '../../features/device_management/presentation/screens/device_detail_screen.dart';

class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String dashboard = '/dashboard';
  static const String user = '/user';
  static const String userDetail = '/user/detail';
  static const String role = '/role';
  static const String acquirer = '/acquirer';
  static const String merchant = '/merchant';
  static const String device = '/device';
  static const String deviceDetail = '/device/detail';
  static const String model = '/model';
  static const String deviceConnectionReport = '/device-connection-report';
  static const String deviceHeartBeatHistory = '/device-heart-beat-history';
  static const String deviceSearchReport = '/device-search-report';
  static const String parametersStatus = '/parameters-status';
  static const String swapDeviceStatus = '/swap-device-status';
  static const String systemAuditReport = '/system-audit-report';
  static const String rkiKeysStatus = '/rki-keys-status';
  static const String reviews = '/reviews';
  static const String history = '/history';
  static const String profile = '/profile';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case dashboard:
        return MaterialPageRoute(builder: (_) => const DashboardScreen());
      case user:
        return MaterialPageRoute(builder: (_) => const UserManagementScreen());
      case userDetail:
        final userArg = settings.arguments as UserDetailItemModel;
        return MaterialPageRoute(builder: (_) => UserDetailScreen(user: userArg));
      case role:
        return MaterialPageRoute(builder: (_) => const RoleManagementScreen());
      case acquirer:
        return MaterialPageRoute(builder: (_) => const AcquirersScreen());
      case merchant:
        return MaterialPageRoute(builder: (_) => const MerchantManagementScreen());
      case device:
        return MaterialPageRoute(builder: (_) => const DeviceManagementScreen());
      case deviceDetail:
        final deviceArg = settings.arguments as DeviceItemModel;
        return MaterialPageRoute(builder: (_) => DeviceDetailScreen(device: deviceArg));
      case model:
        return MaterialPageRoute(builder: (_) => const ModelManagementScreen());
      case deviceConnectionReport:
        return MaterialPageRoute(builder: (_) => const DeviceConnectionReportScreen());
      case deviceHeartBeatHistory:
        return MaterialPageRoute(builder: (_) => const DeviceHeartBeatHistoryScreen());
      case deviceSearchReport:
        return MaterialPageRoute(builder: (_) => const DeviceSearchReportScreen());
      case parametersStatus:
        return MaterialPageRoute(builder: (_) => const ParametersStatusScreen());
      case swapDeviceStatus:
        return MaterialPageRoute(builder: (_) => const SwapDeviceStatusScreen());
      case systemAuditReport:
        return MaterialPageRoute(builder: (_) => const SystemAuditReportScreen());
      case rkiKeysStatus:
        return MaterialPageRoute(builder: (_) => const RkiKeysStatusScreen());
      case reviews:
        return MaterialPageRoute(builder: (_) => const AllRequestsScreen());
      case history:
        return MaterialPageRoute(builder: (_) => const HistoryScreen());
      case profile:
        return MaterialPageRoute(builder: (_) => const ProfileScreen());
      default:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
    }
  }
}
