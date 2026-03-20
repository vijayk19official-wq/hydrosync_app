import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:firebase_core/firebase_core.dart';
// import 'firebase_options.dart';
import 'theme/app_theme.dart';
import 'screens/dashboard_screen.dart';
import 'screens/system_details_screen.dart';
import 'screens/control_panel_screen.dart';
import 'screens/settings_screen.dart';

import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService().init();
  // await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const ProviderScope(child: HydrosyncApp()));
}

class HydrosyncApp extends StatelessWidget {
  const HydrosyncApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hydrosync',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      initialRoute: '/',
      routes: {
        '/': (context) => const DashboardScreen(),
        '/details': (context) => const SystemDetailsScreen(),
        '/control': (context) => const ControlPanelScreen(),
        '/settings': (context) => const SettingsScreen(),
      },
    );
  }
}
