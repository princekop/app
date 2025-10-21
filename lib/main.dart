import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/services/storage_service.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    const ProviderScope(
      child: ZingoApp(),
    ),
  );
}

class ZingoApp extends ConsumerWidget {
  const ZingoApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Initialize storage
    final storageAsync = ref.watch(initializedStorageProvider);

    return storageAsync.when(
      data: (_) {
        final router = ref.watch(routerProvider);

        return MaterialApp.router(
          title: 'Zingo',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: ThemeMode.system,
          routerConfig: router,
        );
      },
      loading: () => const MaterialApp(
        home: Scaffold(
          body: Center(
            child: CircularProgressIndicator(),
          ),
        ),
      ),
      error: (error, stack) => MaterialApp(
        home: Scaffold(
          body: Center(
            child: Text('Error initializing app: $error'),
          ),
        ),
      ),
    );
  }
}
