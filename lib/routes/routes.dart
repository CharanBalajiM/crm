import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sba_crm/constants/router_constant.dart';
import 'package:sba_crm/screens/customer_management/customer_management_screen.dart';
import 'package:sba_crm/screens/dashboard/dashboard_screen.dart';
import 'package:sba_crm/screens/order_management/order_management_screen.dart';
import 'package:sba_crm/screens/portfolio_management/portfolio_management_screen.dart';
import 'package:sba_crm/screens/profile/profile_screen.dart';
import 'package:sba_crm/screens/followups/followups_screen.dart';
import 'package:sba_crm/widgets/main_shell/main_navigation_shell.dart';

CustomTransitionPage<void> _fadeRoutePage({
  required LocalKey key,
  required Widget child,
}) {
  return CustomTransitionPage<void>(
    key: key,
    child: child,
    transitionDuration: const Duration(milliseconds: 150),
    reverseTransitionDuration: const Duration(milliseconds: 150),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(
        opacity: CurveTween(curve: Curves.easeInOut).animate(animation),
        child: child,
      );
    },
  );
}

GoRouter createRouter({required String initialLocation}) {
  return GoRouter(
    initialLocation: initialLocation,
    routes: [
      ShellRoute(
        builder: (context, state, child) =>
            MainNavigationShell(state: state, child: child),
        routes: [
          GoRoute(
            path: RouterConstant.dashboardRoute,
            pageBuilder: (context, state) => _fadeRoutePage(
              key: state.pageKey,
              child: const DashboardScreen(),
            ),
          ),
          GoRoute(
            path: RouterConstant.customerManagementRoute,
            pageBuilder: (context, state) => _fadeRoutePage(
              key: state.pageKey,
              child: CustomerManagementScreen(
                action: state.uri.queryParameters['action'],
                customerName: state.uri.queryParameters['customerName'],
              ),
            ),
          ),
          GoRoute(
            path: RouterConstant.orderManagementRoute,
            pageBuilder: (context, state) => _fadeRoutePage(
              key: state.pageKey,
              child: OrderManagementScreen(
                action: state.uri.queryParameters['action'],
                orderId: state.uri.queryParameters['orderId'],
              ),
            ),
          ),
          GoRoute(
            path: RouterConstant.portfolioManagementRoute,
            pageBuilder: (context, state) => _fadeRoutePage(
              key: state.pageKey,
              child: PortfolioManagementScreen(
                action: state.uri.queryParameters['action'],
              ),
            ),
          ),
          GoRoute(
            path: RouterConstant.profileRoute,
            pageBuilder: (context, state) => _fadeRoutePage(
              key: state.pageKey,
              child: const ProfileScreen(),
            ),
          ),
          GoRoute(
            path: RouterConstant.followUpsRoute,
            pageBuilder: (context, state) => _fadeRoutePage(
              key: state.pageKey,
              child: const FollowUpsScreen(),
            ),
          ),
        ],
      ),
    ],
  );
}
