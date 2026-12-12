import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/utils/app_error_handler.dart';
import 'config/theme/app_theme.dart';
import 'package:neogenesis_ai/screens/home/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: const String.fromEnvironment('SUPABASE_URL'),
    publishableKey: const String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY'),
  );

  AppErrorHandler.install();
  runApp(const MainApp());
}

// Helper global para acceder al cliente de Supabase
final supabase = Supabase.instance.client;

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: AppErrorHandler.navigatorKey,
      scaffoldMessengerKey: AppErrorHandler.messengerKey,
      debugShowCheckedModeBanner: false,
      title: 'NEOGENESIS IA',
      theme: AppTheme.lightTheme,
      home: const HomeScreen(),
    );
  }
}
