import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'config/router/app_router.dart';
import 'core/constants/env_config.dart';
import 'core/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  debugPrint('========================================');
  debugPrint('STEP 1: App Started');
  debugPrint('========================================');

  try {
    debugPrint('STEP 2: About to initialize Supabase...');
    debugPrint('URL: ${EnvConfig.supabaseUrl}');
    debugPrint('Key length: ${EnvConfig.supabaseAnonKey.length}');
    
    await Supabase.initialize(
      url: EnvConfig.supabaseUrl,
      anonKey: EnvConfig.supabaseAnonKey,
    );
    
    debugPrint('STEP 3: ✅ Supabase initialized successfully!');
    debugPrint('Client: ${Supabase.instance.client}');
    
    // CRITICAL: Force the auth client to fully initialize before Riverpod starts
    // This prevents "Supabase client not initialized" errors when auth_provider
    // tries to subscribe to authStateChanges in its build() method
    final _ = Supabase.instance.client.auth.currentSession;
    debugPrint('STEP 3.5: Auth client confirmed ready');
    debugPrint('========================================');

    debugPrint('STEP 4: About to create ProviderScope...');
    
    // Initialize Sentry
    if (EnvConfig.sentryDsn.isNotEmpty) {
      await SentryFlutter.init(
        (options) {
          options.dsn = EnvConfig.sentryDsn;
          options.tracesSampleRate = 1.0;
          options.environment = EnvConfig.environment;
        },
        appRunner: () {
          debugPrint('STEP 5: Running app with Sentry...');
          runApp(const ProviderScope(child: MyApp()));
        },
      );
    } else {
      debugPrint('STEP 5: Running app without Sentry...');
      runApp(const ProviderScope(child: MyApp()));
    }
    
    debugPrint('STEP 6: App launched successfully!');
    
  } catch (e, stackTrace) {
    debugPrint('========================================');
    debugPrint('❌ ERROR OCCURRED!');
    debugPrint('Error type: ${e.runtimeType}');
    debugPrint('Error: $e');
    debugPrint('Stack trace:');
    debugPrint('$stackTrace');
    debugPrint('========================================');
    
    runApp(
      MaterialApp(
        home: Scaffold(
          backgroundColor: Colors.white,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(Icons.error_outline, size: 80, color: Colors.red),
                  const SizedBox(height: 24),
                  const Text(
                    'Initialization Failed',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.red.shade200),
                    ),
                    child: Text(
                      'Error: $e',
                      style: const TextStyle(color: Colors.red, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    debugPrint('STEP 7: MyApp.build() called');
    
    try {
      debugPrint('STEP 8: Watching routerProvider...');
      final router = ref.watch(routerProvider);
      debugPrint('STEP 9: Router obtained successfully');

      return MaterialApp.router(
        title: 'ShopZify',
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system,
        routerConfig: router,
        debugShowCheckedModeBanner: false,
      );
    } catch (e, stack) {
      debugPrint('❌ Error in MyApp.build(): $e');
      debugPrint('Stack: $stack');
      rethrow;
    }
  }
}