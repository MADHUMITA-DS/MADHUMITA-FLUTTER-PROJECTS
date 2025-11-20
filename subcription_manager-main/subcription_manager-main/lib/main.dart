// main.dart - Fixed version with proper navigation after login
// ignore_for_file: avoid_print, prefer_const_constructors, unused_import

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

import 'screens/splash_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/login_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/add_subscription_screen.dart';
import 'backend/db_helper.dart';
import 'backend/session_manager.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  print('=== APP STARTING ===');
  
  // Initialize database first
  try {
    await DBHelper.database;
    print('Database initialized successfully');
  } catch (e) {
    print('Database initialization error: $e');
  }
  
  runApp(MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  ThemeMode _themeMode = ThemeMode.light;
  Map<String, dynamic>? _currentUser;
  bool _isRememberMeEnabled = false;
  bool _isInitialized = false;
  bool _showSplash = true;

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    try {
      print('=== INITIALIZING APP ===');
      
      // Show splash for minimum 2 seconds
      await Future.delayed(Duration(seconds: 2));
      
      await _loadUserSession();
      
      setState(() {
        _isInitialized = true;
        _showSplash = false;
      });
      
      print('=== APP INITIALIZATION COMPLETE ===');
      print('Current User: $_currentUser');
      print('Remember Me: $_isRememberMeEnabled');
    } catch (e) {
      print('Error initializing app: $e');
      setState(() {
        _isInitialized = true;
        _showSplash = false;
        _currentUser = null;
        _isRememberMeEnabled = false;
      });
    }
  }

  Future<void> _loadUserSession() async {
    try {
      print('Checking SessionManager for existing session');
      final user = await SessionManager.getUserSession();
      final rememberMe = await SessionManager.isRememberMeEnabled();
      
      if (user != null) {
        final dbUser = await DBHelper.getUserById(user['userId']);
        if (dbUser != null) {
          setState(() {
            _currentUser = user;
            _isRememberMeEnabled = rememberMe;
          });
          print('SessionManager user loaded successfully');
        } else {
          print('User from SessionManager not found in database');
          await SessionManager.clearSession();
        }
      } else {
        print('No user session in SessionManager');
      }
    } catch (e) {
      print('Error loading user session: $e');
      await SessionManager.clearSession();
      setState(() {
        _currentUser = null;
        _isRememberMeEnabled = false;
      });
    }
  }

  void _handleLogin(int userId, String name, String email, bool rememberMe) async {
    print('=== LOGIN HANDLER CALLED ===');
    print('User ID: $userId');
    print('Name: $name');
    print('Email: $email');
    print('Remember Me: $rememberMe');
    
    try {
      await SessionManager.saveUserSession(userId, name, email, rememberMe: rememberMe);
      
      // Update state immediately
      setState(() {
        _currentUser = {
          'userId': userId,
          'name': name,
          'email': email,
        };
        _isRememberMeEnabled = rememberMe;
      });
      
      // Show login success animation and message
      _showLoginSuccessAnimation();
      
    } catch (e) {
      print('Error in login handler: $e');
    }
  }

  void _showLoginSuccessAnimation() {
    // Show success message
    ScaffoldMessenger.of(_navigatorKey.currentContext!).showSnackBar(
      SnackBar(
        content: Row(
          children: const [
            Icon(Icons.check_circle, color: Colors.white),
            SizedBox(width: 8),
            Text('Successfully logged in!'),
          ],
        ),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );

    // Force navigation to dashboard after a delay
    Future.delayed(Duration(milliseconds: 1500), () {
      if (mounted) {
        // Force navigation using navigator key - THIS WILL DEFINITELY WORK
        _navigatorKey.currentState?.pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => _buildDashboardScreen()),
          (route) => false, // Remove all previous routes
        );
        print('✅ FORCED NAVIGATION TO DASHBOARD COMPLETED');
      }
    });
  }

  void _handleLogout() async {
    print('=== LOGOUT HANDLER CALLED ===');
    
    try {
      await SessionManager.clearSession();
      
      setState(() {
        _currentUser = null;
        _isRememberMeEnabled = false;
      });
      
      // Navigate back to login screen
      _navigatorKey.currentState?.pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => LoginScreen(onLogin: _handleLogin)),
        (route) => false,
      );
      
      print('=== LOGOUT COMPLETED ===');
    } catch (e) {
      print('Error in logout handler: $e');
    }
  }

  void _handleThemeChanged(ThemeMode themeMode) {
    setState(() {
      _themeMode = themeMode;
    });
  }

  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    print('=== BUILDING MYAPP WIDGET ===');
    print('Initialized: $_isInitialized');
    print('Current User: $_currentUser');
    print('Show Splash: $_showSplash');
    
    if (_showSplash) {
      return MaterialApp(
        home: SplashScreen(onFinish: _initializeApp),
        debugShowCheckedModeBanner: false,
      );
    }

    if (!_isInitialized) {
      return MaterialApp(
        home: Scaffold(
          backgroundColor: Colors.white,
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                ),
                SizedBox(height: 20),
                Text(
                  'Loading Subscription Manager...',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return MaterialApp(
      title: 'Subscription Manager',
      theme: ThemeData.light().copyWith(
        primaryColor: Colors.blue,
        colorScheme: ColorScheme.fromSwatch().copyWith(secondary: Colors.blueAccent),
      ),
      darkTheme: ThemeData.dark(),
      themeMode: _themeMode,
      navigatorKey: _navigatorKey,
      
      // Use simple ternary operator - the navigation will be forced in _showLoginSuccessAnimation
      home: _currentUser != null ? _buildDashboardScreen() : OnboardingScreen(onFinished: _showLoginScreen),
      
      routes: {
        '/login': (context) => LoginScreen(onLogin: _handleLogin),
        '/signup': (context) => SignupScreen(
          onSignup: _handleLogin,
          onSignupSuccess: (int userId, String name, String email, bool rememberMe) {},
        ),
        '/dashboard': (context) => _buildDashboardScreen(),
        '/add-subscription': (context) {
          final userId = ModalRoute.of(context)!.settings.arguments as int;
          return AddSubscriptionScreen(userId: userId);
        },
      },
      
      debugShowCheckedModeBanner: false,
    );
  }

  Future<void> _showLoginScreen() async {
    if (mounted) {
      _navigatorKey.currentState?.pushReplacement(
        MaterialPageRoute(builder: (context) => LoginScreen(onLogin: _handleLogin)),
      );
    }
  }

  Widget _buildDashboardScreen() {
    print('>>> BUILDING DASHBOARD SCREEN <<<');
    print('User ID: ${_currentUser!['userId']}');
    print('Name: ${_currentUser!['name']}');
    print('Email: ${_currentUser!['email']}');
    
    return DashboardScreen(
      name: _currentUser!['name'],
      email: _currentUser!['email'],
      userId: _currentUser!['userId'],
      onThemeChanged: _handleThemeChanged,
      themeMode: _themeMode,
      onLogout: _handleLogout,
    );
  }
}