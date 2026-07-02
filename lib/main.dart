import 'package:flutter/material.dart';
import 'package:sba_crm/constants/router_constant.dart';
import 'package:sba_crm/routes/routes.dart';
import 'package:sba_crm/theme/app_theme.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:sba_crm/firebase_options.dart';
import 'package:sba_crm/services/firestore_service.dart';
import 'package:sba_crm/services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    FirestoreService().initialize();
  } catch (e) {
    // Graceful fallback: FirestoreService will operate in in-memory MockDb mode
  }
  
  // Initialize Notification Service
  try {
    await NotificationService().init();
  } catch (e) {
    // Graceful handling of local notification init errors (e.g. on unsupported platforms)
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'SBA Nexus',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: createRouter(
        initialLocation: RouterConstant.dashboardRoute,
      ),
    );
  }
}
