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
        titleSpacing: 0,
        leading: isProfileRoute
            ? IconButton(
                icon: const Icon(
                  Icons.arrow_back_rounded,
                  color: ColorConstant.primary,
                ),
                onPressed: () => context.go(RouterConstant.dashboardRoute),
              )
            : null,
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [AnimatedLogo()],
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

class AnimatedLogo extends StatefulWidget {
  const AnimatedLogo({super.key});

  @override
  State<AnimatedLogo> createState() => _AnimatedLogoState();
}

class _AnimatedLogoState extends State<AnimatedLogo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4000),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) {
            return LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              stops: const [0.3, 0.5, 0.7],
              colors: [
                Colors.transparent,
                Colors.white.withAlpha(200),
                Colors.transparent,
              ],
              transform: _SlidingGradientTransform(
                slidePercent: _controller.value,
              ),
            ).createShader(bounds);
          },
          child: child,
        );
      },
      child: Image.asset(
        'assets/images/sba_nexus_logo.png',
        height: 150,
        fit: BoxFit.cover,
      ),
    );
  }
}

class _SlidingGradientTransform extends GradientTransform {
  final double slidePercent;

  const _SlidingGradientTransform({required this.slidePercent});

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) {
    return Matrix4.translationValues(
      bounds.width * (slidePercent * 2 - 1),
      0.0,
      0.0,
    );
  }
}
