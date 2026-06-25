import 'package:go_router/go_router.dart';
import 'package:sba_crm/constants/router_constant.dart';
import 'package:sba_crm/screens/dashboard/dashboard_screen.dart';

GoRouter createRouter({required String initialLocation}) {
  return GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: RouterConstant.dashboardRoute,
        builder: (context, state) => const DashboardScreen(),
      ),
    ],
  );
}
