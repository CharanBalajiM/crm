import 'package:flutter/material.dart';
import 'package:sba_crm/constants/router_constant.dart';
import 'package:sba_crm/routes/routes.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Flutter Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      routerConfig: createRouter(
        initialLocation: RouterConstant.dashboardRoute,
      ),
    );
  }
}
