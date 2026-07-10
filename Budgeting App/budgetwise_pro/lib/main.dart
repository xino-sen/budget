import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'models/adapters.dart';
import 'services/storage_service.dart';
import 'services/data_seed_service.dart';
import 'utils/theme.dart';
import 'providers/providers.dart';
import 'screens/auth/welcome_screen.dart';
import 'screens/main_shell.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize storage
  await StorageService.initialize();
  
  // Register Hive adapters manually
  _registerAdapters();
  
  // Initialize default achievements
  await StorageService.initializeAchievements();
  
  // Seed sample data for first-time users
  await DataSeedService.seedSampleData();
  
  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
    ),
  );

  runApp(
    const ProviderScope(
      child: BudgetWiseApp(),
    ),
  );
}

void _registerAdapters() {
  if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(UserAdapter());
  if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(TransactionAdapter());
  if (!Hive.isAdapterRegistered(2)) Hive.registerAdapter(GoalAdapter());
  if (!Hive.isAdapterRegistered(3)) Hive.registerAdapter(BudgetAdapter());
  if (!Hive.isAdapterRegistered(4)) Hive.registerAdapter(WalletAdapter());
  if (!Hive.isAdapterRegistered(5)) Hive.registerAdapter(AppNotificationAdapter());
  if (!Hive.isAdapterRegistered(6)) Hive.registerAdapter(AchievementAdapter());
}

class BudgetWiseApp extends ConsumerWidget {
  const BudgetWiseApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);
    final user = ref.watch(authProvider);

    return MaterialApp(
      title: 'BudgetWise Pro',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      home: user == null ? const WelcomeScreen() : const MainShell(),
    );
  }
}
