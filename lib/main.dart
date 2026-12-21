import 'package:customerapp/core/providers/app_config_provider.dart';
import 'package:customerapp/core/providers/fleet_provider.dart';
import 'package:customerapp/core/providers/auth_provider.dart';
import 'package:customerapp/core/prefs_manager.dart';
import 'package:customerapp/core/providers/booking_provider.dart';
import 'package:customerapp/core/providers/notifications_provider.dart';
import 'package:customerapp/core/service/booking_navigation.dart';
import 'package:customerapp/core/service/dialog_service.dart';
import 'package:customerapp/core/service/firebase_messaging_service.dart';
import 'package:customerapp/core/service/notification_channel_service.dart';
import 'package:customerapp/screens/auth/login_screen.dart';
import 'package:customerapp/screens/splash_screen.dart';
import 'package:customerapp/utils/app_theme.dart';
import 'package:device_preview/device_preview.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:easy_localization/easy_localization.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await PrefsManager().init();
  await Firebase.initializeApp();
  await NotificationChannelService.init();

  // Register background FCM handler
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  // Initialize FCM
  await FirebaseMessagingService.instance.initialize();

  // runApp(DevicePreview(enabled: !kReleaseMode, builder: (context) => MyApp()));
  final lang = PrefsManager().getLanguageCode();
  final startLocale = (lang != null && lang.isNotEmpty)
      ? Locale(lang)
      : const Locale('en');
  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('ar')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      startLocale: startLocale,
      child: const MyApp(),
    ),
  );
}

const String googleMapsApiKey = 'AIzaSyBB-E4SS2q3HG5Mx7zhx0Y-ky7TF1bwOBA';

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      DialogService().setContext(
        Navigator.of(context, rootNavigator: true).context,
      );
    });
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => BookingProvider()),
        ChangeNotifierProvider(create: (_) => NotificationsProvider()),
        ChangeNotifierProvider(create: (_) => AppConfigProvider()..load()),
        ChangeNotifierProvider(create: (_) => FleetProvider()..load()),
      ],
      child: MaterialApp(
        title: 'Whiteline',
        navigatorKey: BookingNavigation.navigatorKey,
        useInheritedMediaQuery: true,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.lightTheme,
        themeMode: ThemeMode.light,
        localizationsDelegates: context.localizationDelegates,
        supportedLocales: context.supportedLocales,
        locale: context.locale,
        builder: (context, child) {
          final mediaQuery = MediaQuery.of(context);

          final scaleFactor = mediaQuery.textScaler.scale(1.0);

          return MediaQuery(
            data: mediaQuery.copyWith(
              textScaler: TextScaler.linear(scaleFactor.clamp(0.8, 0.9)),
            ),
            child: child!,
          );
        },
        home: const SplashScreen(),
        routes: {'/login': (context) => const LoginScreen()},
      ),
    );
  }
}
