import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sba_crm/constants/color_constant.dart';
import 'package:sba_crm/constants/router_constant.dart';
import 'package:sba_crm/constants/size_constant.dart';

class MainNavigationShell extends StatelessWidget {
  final GoRouterState state;
  final Widget child;

  const MainNavigationShell({
    super.key,
    required this.state,
    required this.child,
  });

  int _getSelectedIndex() {
    final location = state.uri.path;
    if (location.startsWith(RouterConstant.customerManagementRoute)) {
      return 1;
    }
    if (location.startsWith(RouterConstant.orderManagementRoute)) {
      return 2;
    }
    if (location.startsWith(RouterConstant.portfolioManagementRoute)) {
      return 3;
    }
    return 0;
  }

  void _onItemTapped(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.go(RouterConstant.dashboardRoute);
        break;
      case 1:
        context.go(RouterConstant.customerManagementRoute);
        break;
      case 2:
        context.go(RouterConstant.orderManagementRoute);
        break;
      case 3:
        context.go(RouterConstant.portfolioManagementRoute);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isProfileRoute = state.uri.path == RouterConstant.profileRoute;

    return Scaffold(
      appBar: AppBar(
        leading: isProfileRoute
            ? IconButton(
                icon: const Icon(
                  Icons.arrow_back_rounded,
                  color: ColorConstant.primary,
                ),
                onPressed: () => context.go(RouterConstant.dashboardRoute),
              )
            : null,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: ColorConstant.primary.withAlpha(20),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.blur_on_rounded,
                color: ColorConstant.primary,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            RichText(
              text: const TextSpan(
                style: TextStyle(
                  fontFamily: 'Cormorant Garamond',
                  fontSize: SizeConstants.textXMedium,
                  fontWeight: FontWeight.bold,
                ),
                children: [
                  TextSpan(
                    text: 'SBA ',
                    style: TextStyle(
                      color: ColorConstant.textPrimary,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  TextSpan(
                    text: 'NEXUS',
                    style: TextStyle(
                      color: ColorConstant.primary,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.notifications_none_rounded,
              color: ColorConstant.primary,
            ),
            onPressed: () {},
          ),
          IconButton(
            icon: Icon(
              isProfileRoute
                  ? Icons.account_circle
                  : Icons.account_circle_outlined,
              color: ColorConstant.primary,
            ),
            onPressed: () => context.go(RouterConstant.profileRoute),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _getSelectedIndex(),
        onDestinationSelected: (index) => _onItemTapped(context, index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_alt_outlined),
            selectedIcon: Icon(Icons.people_alt),
            label: 'Customers',
          ),
          NavigationDestination(
            icon: Icon(Icons.shopping_cart_outlined),
            selectedIcon: Icon(Icons.shopping_cart),
            label: 'Orders',
          ),
          NavigationDestination(
            icon: Icon(Icons.photo_library_outlined),
            selectedIcon: Icon(Icons.photo_library),
            label: 'Portfolio',
          ),
        ],
      ),
    );
  }
}
