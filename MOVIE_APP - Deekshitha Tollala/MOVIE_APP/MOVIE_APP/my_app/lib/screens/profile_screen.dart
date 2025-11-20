import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // If using Provider
// Import your authentication service
// import 'package:your_app/services/auth_service.dart';
// import 'package:your_app/models/user_model.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // User data - will be populated from your auth system
  Map<String, dynamic> userData = {
    'name': 'Loading...',
    'email': 'Loading...',
    'phone': 'Loading...',
  };

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  // Method to load user data from your authentication system
  Future<void> _loadUserData() async {
    try {
      // TODO: Replace with your actual user data fetching method
      
      // Example 1: Using Provider
      // final authService = Provider.of<AuthService>(context, listen: false);
      // UserModel currentUser = authService.currentUser;
      
      // Example 2: Using SharedPreferences
      // final prefs = await SharedPreferences.getInstance();
      // String? userName = prefs.getString('userName');
      // String? userEmail = prefs.getString('userEmail');
      // String? userPhone = prefs.getString('userPhone');
      
      // Example 3: Using Firebase Auth
      // User? user = FirebaseAuth.instance.currentUser;
      // if (user != null) {
      //   userData['name'] = user.displayName ?? 'No Name';
      //   userData['email'] = user.email ?? 'No Email';
      //   userData['phone'] = user.phoneNumber ?? 'No Phone';
      // }

      // Simulate API call delay - Remove this in production
      await Future.delayed(const Duration(milliseconds: 500));

      // TODO: Replace this with your actual user data
      // Temporary example data - REMOVE THIS AND USE REAL DATA
      setState(() {
        userData = {
          'name': 'shabira begam', // Replace with user.displayName or user.name
          'email': 'shabirabegam123@gmail.com', // Replace with user.email
          'phone': '9492178233', // Replace with user.phoneNumber
        };
        isLoading = false;
      });

    } catch (e) {
      print('Error loading user data: $e');
      setState(() {
        userData = {
          'name': 'Error loading name',
          'email': 'Error loading email',
          'phone': 'Error loading phone',
        };
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadUserData,
            tooltip: 'Refresh Profile',
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Profile Header
                _buildProfileHeader(),
                const SizedBox(height: 20),
                
                // Profile Information
                _buildProfileInfoCard(),
                const SizedBox(height: 16),
                
                // Additional Sections
                _buildSafeAdditionalSections(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Column(
      children: [
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.blue[100],
          ),
          child: isLoading
              ? const CircularProgressIndicator()
              : Icon(
                  Icons.person,
                  size: 50,
                  color: Colors.blue[700],
                ),
        ),
        const SizedBox(height: 16),
        Text(
          userData['name'] ?? 'No Name',
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        Text(
          userData['email'] ?? 'No Email',
          style: TextStyle(
            fontSize: 16,
            color: Colors.grey[600],
          ),
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 8),
        if (isLoading)
          const CircularProgressIndicator()
        else
          Text(
            'Member since ${DateTime.now().year}', // Customize this
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
      ],
    );
  }

  Widget _buildProfileInfoCard() {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildInfoTile('Full Name', userData['name']),
            _buildDivider(),
            _buildInfoTile('Email Address', userData['email']),
            _buildDivider(),
            _buildInfoTile('Phone Number', userData['phone']),
            // Add more fields as needed
            _buildDivider(),
            _buildInfoTile('User ID', 'UID-12345'), // Add user ID if available
          ],
        ),
      ),
    );
  }

  Widget _buildInfoTile(String title, String? value) {
    return SizedBox(
      height: 60,
      child: Align(
        alignment: Alignment.centerLeft,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.grey[600],
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value ?? 'Not available',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Divider(height: 1, thickness: 1, color: Colors.grey[300]);
  }

  Widget _buildSafeAdditionalSections() {
    return Column(
      children: [
        _buildSettingsSection(),
        const SizedBox(height: 12),
        _buildSupportSection(),
        const SizedBox(height: 12),
        _buildAboutSection(),
      ],
    );
  }

  Widget _buildSettingsSection() {
    return _buildSectionCard(
      icon: Icons.settings,
      title: 'Settings',
      tiles: [
        _buildActionTile('Edit Profile', Icons.edit, _editProfile),
        _buildActionTile('Change Password', Icons.lock, _changePassword),
        _buildActionTile('Privacy Settings', Icons.privacy_tip, _openPrivacy),
        _buildActionTile('Notifications', Icons.notifications, _openNotifications),
      ],
    );
  }

  Widget _buildSupportSection() {
    return _buildSectionCard(
      icon: Icons.help,
      title: 'Help & Support',
      tiles: [
        _buildActionTile('Contact Support', Icons.support_agent, _contactSupport),
        _buildActionTile('FAQ', Icons.help_outline, _openFAQ),
      ],
    );
  }

  Widget _buildAboutSection() {
    return _buildSectionCard(
      icon: Icons.info,
      title: 'About',
      tiles: [
        _buildActionTile('Terms of Service', Icons.description, _openTerms),
        _buildActionTile('Privacy Policy', Icons.policy, _openPrivacyPolicy),
        _buildActionTileWithTrailing(
          'App Version', 
          Icons.apps, 
          _showVersion, 
          const Text('1.0.0', style: TextStyle(color: Colors.grey))
        ),
        _buildActionTile('Logout', Icons.logout, _logout, isLogout: true),
      ],
    );
  }

  Widget _buildSectionCard({
    required IconData icon,
    required String title,
    required List<Widget> tiles,
  }) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Colors.blue, size: 20),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Column(
              children: tiles.asMap().entries.map((entry) {
                int index = entry.key;
                Widget tile = entry.value;
                if (index < tiles.length - 1) {
                  return Column(
                    children: [
                      tile,
                      _buildDivider(),
                    ],
                  );
                }
                return tile;
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionTile(String title, IconData icon, VoidCallback onTap, {bool isLogout = false}) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      minLeadingWidth: 0,
      leading: Icon(
        icon, 
        color: isLogout ? Colors.red : Colors.blue, 
        size: 22
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 15,
          color: isLogout ? Colors.red : Colors.black,
        ),
      ),
      trailing: isLogout 
          ? null 
          : const Icon(Icons.chevron_right, color: Colors.grey),
      onTap: onTap,
    );
  }

  Widget _buildActionTileWithTrailing(String title, IconData icon, VoidCallback onTap, Widget trailing) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      minLeadingWidth: 0,
      leading: Icon(icon, color: Colors.blue, size: 22),
      title: Text(title, style: const TextStyle(fontSize: 15)),
      trailing: trailing,
      onTap: onTap,
    );
  }

  // Action methods
  void _editProfile() {
    // Navigate to edit profile screen
    // Navigator.push(context, MaterialPageRoute(builder: (context) => EditProfileScreen(userData: userData)));
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Navigate to Edit Profile')),
    );
  }

  void _changePassword() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Navigate to Change Password')),
    );
  }

  void _openPrivacy() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Privacy Settings clicked')),
    );
  }

  void _openNotifications() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Notifications clicked')),
    );
  }

  void _contactSupport() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Contact Support clicked')),
    );
  }

  void _openFAQ() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('FAQ clicked')),
    );
  }

  void _openTerms() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Terms of Service clicked')),
    );
  }

  void _openPrivacyPolicy() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Privacy Policy clicked')),
    );
  }

  void _showVersion() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('App Version: 1.0.0')),
    );
  }

  void _logout() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Logout'),
          content: const Text('Are you sure you want to logout?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                // TODO: Implement logout logic
                // authService.logout();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Logged out successfully')),
                );
                // Navigate to login screen
                // Navigator.pushReplacementNamed(context, '/login');
              },
              child: const Text('Logout', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }
}