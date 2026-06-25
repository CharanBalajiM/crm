import 'package:flutter/material.dart';
import 'package:sba_crm/constants/router_constant.dart';
import 'package:sba_crm/routes/routes.dart';
import 'package:sba_crm/theme/app_theme.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Sree Balaji CRM',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: createRouter(
        initialLocation: RouterConstant.dashboardRoute,
      ),
    );
  }
}
