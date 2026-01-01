import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'features/pest/data/repositories/pest_repository.dart';
import 'features/pest/presentation/screens/home_screen.dart';
import 'features/pest/presentation/screens/report_screen.dart';
import 'features/pest/presentation/screens/map_screen.dart';
import 'features/pest/presentation/screens/library_screen.dart';
import 'features/pest/presentation/screens/alerts_screen.dart';
import 'core/providers/sync_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  // Note: You'll need to configure Firebase first (see README)
  try {
    await Firebase.initializeApp();
  } catch (e) {
    print('Firebase initialization failed: $e');
    // Continue without Firebase for offline-only mode
  }

  // Initialize pest library from local data
  final pestRepository = PestRepository();
  await pestRepository.initializePestLibrary();

  runApp(
    const ProviderScope(
      child: AgriPulseApp(),
    ),
  );
}

class AgriPulseApp extends ConsumerWidget {
  const AgriPulseApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Initialize auto-sync
    ref.watch(autoSyncProvider);

    return MaterialApp(
      title: 'AgriPulse',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.green,
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.green,
          brightness: Brightness.light,
        ),
        cardTheme: CardTheme(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ),
      home: const HomeScreen(),
      routes: {
        '/home': (context) => const HomeScreen(),
        '/report': (context) => const ReportScreen(),
        '/map': (context) => const MapScreen(),
        '/library': (context) => const LibraryScreen(),
        '/alerts': (context) => const AlertsScreen(),
      },
    );
  }
}
