import 'package:flutter/material.dart';
import '../themes/app_theme.dart';
import '../services/supabase_service.dart';
import 'regulations_screen.dart';
import 'helpsupport_screen.dart';
import 'auth/login_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _supabaseService = SupabaseService();

  @override
  Widget build(BuildContext context) {
    final userName = _supabaseService.userName;
    final userEmail = _supabaseService.userEmail;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Profile Section
            _buildProfileSection(context, userName, userEmail),
            const SizedBox(height: 32),

            // Settings Items
            Text(
              'Settings',
              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                    color: AppTheme.primaryText,
                  ),
            ),
            const SizedBox(height: 16),

            // Settings List
            _buildSettingsItem(
              context,
              icon: Icons.gavel,
              title: 'Government Rules & Regulations',
              subtitle: 'Crypto regulations and compliance',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const RegulationsScreen()),
                );
              },
            ),
            _buildSettingsItem(
              context,
              icon: Icons.help_outline,
              title: 'Help & Support',
              subtitle: 'FAQs and contact support',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const HelpSupportScreen()),
              ),
            ),
            _buildSettingsItem(
              context,
              icon: Icons.info,
              title: 'About',
              subtitle: 'App version & info',
              onTap: () => _showAboutDialog(context),
            ),

            const SizedBox(height: 32),

            // Account Section
            Text(
              'Account',
              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                    color: AppTheme.primaryText,
                  ),
            ),
            const SizedBox(height: 16),

            _buildSettingsItem(
              context,
              icon: Icons.logout,
              title: 'Sign Out',
              subtitle: 'Sign out of your account',
              onTap: () => _showSignOutDialog(context),
              iconColor: AppTheme.accentRed,
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileSection(
      BuildContext context, String userName, String userEmail) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: AppTheme.accentCyan.withOpacity(0.1),
              child: Text(
                userName.isNotEmpty ? userName[0].toUpperCase() : 'U',
                style: const TextStyle(
                  color: AppTheme.accentCyan,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    userName.isNotEmpty ? userName : 'User',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    userEmail.isNotEmpty ? userEmail : 'user@example.com',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: () => _showComingSoon(context, 'Profile editing'),
              icon: const Icon(
                Icons.edit,
                color: AppTheme.secondaryText,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color? iconColor,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: (iconColor ?? AppTheme.accentOrange).withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            color: iconColor ?? AppTheme.accentOrange,
            size: 20,
          ),
        ),
        title: Text(
          title,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        subtitle: Text(
          subtitle,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          color: AppTheme.secondaryText,
          size: 16,
        ),
        onTap: onTap,
      ),
    );
  }

  void _showComingSoon(BuildContext context, String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature coming soon!'),
        backgroundColor: AppTheme.accentOrange,
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.cardBackground,
        title: const Text(
          'About Crypto Wallet Tracker',
          style: TextStyle(color: AppTheme.primaryText),
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Version: 1.0.0',
              style: TextStyle(color: AppTheme.secondaryText),
            ),
            SizedBox(height: 8),
            Text(
              'A modern cryptocurrency tracking app built with Flutter and Supabase.',
              style: TextStyle(color: AppTheme.secondaryText),
            ),
            SizedBox(height: 16),
            Text(
              'Features:',
              style: TextStyle(
                  color: AppTheme.primaryText, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              '• Real-time crypto prices\n• User authentication\n• Portfolio tracking\n• Price alerts\n• Regulatory compliance',
              style: TextStyle(color: AppTheme.secondaryText),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(
              'OK',
              style: TextStyle(color: AppTheme.accentOrange),
            ),
          ),
        ],
      ),
    );
  }

  void _showSignOutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.cardBackground,
        title: const Text(
          'Sign Out',
          style: TextStyle(color: AppTheme.primaryText),
        ),
        content: const Text(
          'Are you sure you want to sign out?',
          style: TextStyle(color: AppTheme.secondaryText),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppTheme.secondaryText),
            ),
          ),
          TextButton(
            onPressed: () async {
              // Close confirmation dialog first
              Navigator.of(context).pop();

              // Capture navigator reference before async work
              final navigator = Navigator.of(context);

              // Show loading indicator dialog
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (_) => const Center(
                  child: CircularProgressIndicator(color: AppTheme.accentCyan),
                ),
              );

              try {
                await _supabaseService.signOut();

                if (!mounted) return;

                // Close loading dialog
                navigator.pop();

                // Navigate to login screen and clear history
                navigator.pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
                );
              } catch (e) {
                if (!mounted) return;

                // Close loading dialog
                navigator.pop();

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Sign out failed: ${e.toString()}'),
                    backgroundColor: AppTheme.accentRed,
                  ),
                );
              }
            },
            child: const Text(
              'Sign Out',
              style: TextStyle(color: AppTheme.accentRed),
            ),
          ),
        ],
      ),
    );
  }
}
