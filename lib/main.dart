import 'package:flutter/material.dart';

import 'services/run_service_factory.dart';
import 'services/supabase_service.dart';
import 'theme/app_theme.dart';
import 'views/splash_screen_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  const supabasePublishableKey =
      String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

  final repository = await createRunService(
    supabaseUrl: supabaseUrl,
    publishableKey: supabasePublishableKey,
  );

  runApp(FlutterRunTrackerApp(repository: repository));
}

class FlutterRunTrackerApp extends StatelessWidget {
  const FlutterRunTrackerApp({required this.repository, super.key});

  final RunService repository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Run Tracker',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: SplashScreenUI(repository: repository),
    );
  }
}
