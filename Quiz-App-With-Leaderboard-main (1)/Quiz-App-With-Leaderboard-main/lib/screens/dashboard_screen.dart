import 'dart:io';
import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'home_screen.dart';
import 'leaderboard_screen.dart';
import 'login_screen.dart';
import 'edit_profile_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with SingleTickerProviderStateMixin {
  String _username = "";
  String? _avatar;
  String? _customImage;

  late AnimationController _avatarController;
  late Animation<double> _avatarAnimation;

  @override
  void initState() {
    super.initState();
    _loadUser();

    // Bounce animation for avatar
    _avatarController =
        AnimationController(vsync: this, duration: const Duration(seconds: 2));
    _avatarAnimation = Tween<double>(begin: 0, end: 10)
        .chain(CurveTween(curve: Curves.easeInOut))
        .animate(_avatarController);
    _avatarController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _avatarController.dispose();
    super.dispose();
  }

  Future<void> _loadUser() async {
    final user = await AuthService.getCurrentUser();
    setState(() {
      _username = user?["username"] ?? "Guest";
      _avatar = user?["avatar"];
      _customImage = user?["customImage"];
    });
  }

  Future<void> _editProfile(BuildContext context) async {
    final user = await AuthService.getCurrentUser();
    final updated = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EditProfileScreen(
          currentName: _username,
          currentTheme: user?["themeColor"],
          currentAvatar: _avatar,
          customImage: _customImage,
        ),
      ),
    );
    if (updated == true) _loadUser();
  }

  Future<void> _logout(BuildContext context) async {
    await AuthService.logout();
    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  Widget _buildOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    required List<Color> gradientColors,
    int delay = 0,
  }) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 600 + delay),
      curve: Curves.easeOut,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.scale(
            scale: 0.8 + 0.2 * value,
            child: child,
          ),
        );
      },
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: gradientColors,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: gradientColors.last.withOpacity(0.4),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Icon(icon, size: 40, color: Colors.white),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold)),
                    Text(subtitle,
                        style: const TextStyle(
                          color: Colors.white70,
                        )),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios, color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget avatarWidget;
    if (_customImage != null) {
      avatarWidget = CircleAvatar(
        radius: 40,
        backgroundImage: FileImage(File(_customImage!)),
      );
    } else if (_avatar != null) {
      avatarWidget = CircleAvatar(
        radius: 40,
        child: Text(
          _avatar!,
          style: const TextStyle(fontSize: 28, color: Colors.white),
        ),
        backgroundColor: Colors.deepPurple,
      );
    } else {
      avatarWidget = const CircleAvatar(
        radius: 40,
        backgroundColor: Colors.deepPurple,
        child: Icon(Icons.person, size: 50, color: Colors.white),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Home"),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: "Logout",
            onPressed: () => _logout(context),
          ),
        ],
      ),
      body: Stack(
        children: [
          // Gradient background
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.purpleAccent, Colors.deepPurple, Colors.pinkAccent],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  GestureDetector(
                    onTap: () => _editProfile(context),
                    child: AnimatedBuilder(
                      animation: _avatarController,
                      builder: (context, child) {
                        return Transform.translate(
                          offset: Offset(0, -_avatarAnimation.value),
                          child: child,
                        );
                      },
                      child: Column(
                        children: [
                          avatarWidget,
                          const SizedBox(height: 10),
                          Text(
                            _username,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 22,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 5),
                          const Text(
                            "Tap avatar to edit profile",
                            style: TextStyle(color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                  _buildOption(
                    icon: Icons.quiz,
                    title: "Start Quiz",
                    subtitle: "Attempt quizzes and test your knowledge",
                    onTap: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => const HomeScreen()),
                      );
                    },
                    gradientColors: [Colors.purple, Colors.deepPurpleAccent],
                  ),
                  _buildOption(
                    icon: Icons.leaderboard,
                    title: "View Leaderboard",
                    subtitle: "Check scores and rankings",
                    onTap: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => const LeaderboardScreen()),
                      );
                    },
                    gradientColors: [Colors.pinkAccent, Colors.purpleAccent],
                    delay: 200,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
