import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:memory_hub/core/theme/app_theme.dart';
import 'package:memory_hub/core/routing/app_router.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  tz.initializeTimeZones();

  // Request permission for Android 13+
  FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();
  final androidImpl = flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  androidImpl?.requestNotificationsPermission();
  androidImpl?.requestExactAlarmsPermission();

  await Supabase.initialize(
    url: 'https://supabase-api.malaylayek.work.gd',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJyb2xlIjoiYW5vbiIsImlzcyI6InN1cGFiYXNlIiwiaWF0IjoxNzcxOTA4MzQyLCJleHAiOjE5Mjk1ODgzNDJ9.ATS3-psp8oD6zfR6uQG3HaWTZRaCkefSvtOuDWd4g8I',
  );

  runApp(const ProviderScope(child: MemoryHubApp()));
}

class MemoryHubApp extends ConsumerWidget {
  const MemoryHubApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'MemoryHub',
      theme: AppTheme.darkTheme,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}
