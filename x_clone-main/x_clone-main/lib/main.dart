import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'providers/auth_provider.dart';
import 'providers/notification_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/tweet_provider.dart';
import 'screens/auth_screen.dart';
import 'screens/bookmarks_screen.dart';
import 'screens/edit_profile_screen.dart';
import 'screens/home_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/welcome_screen.dart';
import 'utils/theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase (safely handles hot reload)
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    // Firebase already initialized (hot reload case)
    debugPrint('Firebase already initialized: $e');
  }

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(const XApp());
}

class XApp extends StatelessWidget {
  const XApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => TweetProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
      ],
      child: Consumer2<ThemeProvider, AuthProvider>(
        builder: (context, themeProvider, authProvider, _) {
          return MaterialApp(
            title: 'X',
            theme: XTheme.lightTheme,
            darkTheme: XTheme.darkTheme,
            themeMode: themeProvider.themeMode,
            home: AuthGate(authProvider: authProvider),
            debugShowCheckedModeBanner: false,
            routes: {
              '/splash': (_) => SplashScreen(),
              '/welcome': (_) => WelcomeScreen(),
              '/auth': (_) => AuthScreen(),
              '/home': (_) => HomeScreen(),
              '/settings': (_) => SettingsScreen(),
              '/edit-profile': (_) => EditProfileScreen(),
              '/bookmarks': (_) => BookmarksScreen(),
            },
          );
        },
      ),
    );
  }
}

class AuthGate extends StatefulWidget {
  final AuthProvider authProvider;
  const AuthGate({super.key, required this.authProvider});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  @override
  void initState() {
    super.initState();
    // Check auth status after the frame is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.authProvider.checkAuthStatus();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.authProvider.isLoading) {
      return const SplashScreen();  // Show loading splash screen
    } else if (widget.authProvider.isAuthenticated) {
      return const HomeScreen();    // Show home when authenticated
    } else {
      return const WelcomeScreen(); // Show welcome if not authenticated
    }
  }
}
