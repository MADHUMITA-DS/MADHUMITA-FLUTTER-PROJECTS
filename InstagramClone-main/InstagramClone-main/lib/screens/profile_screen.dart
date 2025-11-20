import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final List<Map<String, dynamic>> _posts = [];
  bool _isGridView = true;
  int _selectedTab = 0;

  @override
  void initState() {
    super.initState();
    _loadPosts();
  }

  void _loadPosts() {
    _posts.addAll([
      {
        'id': '1',
        'image':
            'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=400',
        'likes': '1.2K',
        'comments': '45',
      },
      {
        'id': '2',
        'image':
            'https://images.unsplash.com/photo-1469474968028-56623f02e42e?w=400',
        'likes': '856',
        'comments': '23',
      },
      {
        'id': '3',
        'image':
            'https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?w=400',
        'likes': '2.3K',
        'comments': '89',
      },
      {
        'id': '4',
        'image':
            'https://images.unsplash.com/photo-1542736667-069246bdbc6d?w=400',
        'likes': '567',
        'comments': '12',
      },
      {
        'id': '5',
        'image':
            'https://images.unsplash.com/photo-1501854140801-50d01698950b?w=400',
        'likes': '1.5K',
        'comments': '67',
      },
      {
        'id': '6',
        'image':
            'https://images.unsplash.com/photo-1441974231531-c6227db76b6e?w=400',
        'likes': '3.2K',
        'comments': '156',
      },
      {
        'id': '7',
        'image':
            'https://images.unsplash.com/photo-1470071459604-3b5ec3a7fe05?w=400',
        'likes': '789',
        'comments': '34',
      },
      {
        'id': '8',
        'image':
            'https://images.unsplash.com/photo-1426604966848-d7adac402bff?w=400',
        'likes': '2.1K',
        'comments': '78',
      },
      {
        'id': '9',
        'image':
            'https://images.unsplash.com/photo-1505765050516-f72dcac9c60e?w=400',
        'likes': '934',
        'comments': '41',
      },
    ]);
  }

  void _showEditProfileSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const EditProfileSheet(),
    );
  }

  void _showSettingsSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const SettingsSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Row(
          children: [
            const Text(
              'your_username',
              style: TextStyle(
                color: Colors.black,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 4),
            Icon(Icons.keyboard_arrow_down,
                color: Colors.grey.shade600, size: 20),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.add_box_outlined, color: Colors.grey.shade800),
            onPressed: () {},
          ),
          IconButton(
            icon: Icon(Icons.menu, color: Colors.grey.shade800),
            onPressed: _showSettingsSheet,
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Profile Header
            _buildProfileHeader(),
            // Bio Section
            _buildBioSection(),
            // Highlight Stories
            _buildHighlights(),
            // Tab Bar
            _buildTabBar(),
            // Posts Grid/List
            _buildPostsSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          // Profile Picture
          Stack(
            children: [
              Container(
                padding: const EdgeInsets.all(3),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [Colors.pink, Colors.orange],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                  ),
                  child: const CircleAvatar(
                    radius: 42,
                    backgroundImage: NetworkImage(
                      'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=300',
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 2,
                right: 2,
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: const BoxDecoration(
                    color: Colors.blue,
                    shape: BoxShape.circle,
                    border: Border.fromBorderSide(
                      BorderSide(color: Colors.white, width: 2),
                    ),
                  ),
                  child: const Icon(Icons.add, size: 14, color: Colors.white),
                ),
              ),
            ],
          ),
          const SizedBox(width: 20),
          // Stats
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStat('125', 'Posts'),
                _buildStat('1.2K', 'Followers'),
                _buildStat('350', 'Following'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStat(String count, String label) {
    return Column(
      children: [
        Text(
          count,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

  Widget _buildBioSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Your Name',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Flutter Developer | Instagram Clone',
            style: TextStyle(fontSize: 14),
          ),
          const SizedBox(height: 4),
          const Text(
            '📍 Mumbai, India',
            style: TextStyle(fontSize: 14),
          ),
          const SizedBox(height: 4),
          const Text(
            'https://yourportfolio.com',
            style: TextStyle(
              fontSize: 14,
              color: Colors.blue,
            ),
          ),
          const SizedBox(height: 12),
          // Action Buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _showEditProfileSheet,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'Edit profile',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: () {},
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text('Share profile'),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: () {},
                style: OutlinedButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Icon(Icons.person_add, size: 18),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHighlights() {
    final List<Map<String, dynamic>> highlights = [
      {
        'title': 'Travel',
        'image':
            'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=150'
      },
      {
        'title': 'Food',
        'image':
            'https://images.unsplash.com/photo-1565958011703-44f9829ba187?w=150'
      },
      {
        'title': 'Work',
        'image':
            'https://images.unsplash.com/photo-1542736667-069246bdbc6d?w=150'
      },
      {
        'title': 'Fun',
        'image':
            'https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?w=150'
      },
      {'title': 'New', 'image': ''},
    ];

    return SizedBox(
      height: 100,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: highlights.length,
        itemBuilder: (context, index) {
          final highlight = highlights[index];
          return _buildHighlightItem(highlight, index == highlights.length - 1);
        },
      ),
    );
  }

  Widget _buildHighlightItem(Map<String, dynamic> highlight, bool isNew) {
    return Container(
      width: 70,
      margin: const EdgeInsets.only(right: 12),
      child: Column(
        children: [
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.grey.shade300, width: 1),
              color: isNew ? Colors.grey.shade100 : null,
            ),
            child: isNew
                ? const Icon(Icons.add, size: 30, color: Colors.grey)
                : CircleAvatar(
                    backgroundImage: NetworkImage(highlight['image']),
                  ),
          ),
          const SizedBox(height: 4),
          Text(
            highlight['title'],
            style: const TextStyle(fontSize: 12),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: Colors.grey.shade300)),
      ),
      child: Row(
        children: [
          Expanded(
            child: IconButton(
              icon: Icon(
                Icons.grid_on,
                color: _selectedTab == 0 ? Colors.black : Colors.grey,
              ),
              onPressed: () {
                setState(() {
                  _selectedTab = 0;
                  _isGridView = true;
                });
              },
            ),
          ),
          Expanded(
            child: IconButton(
              icon: Icon(
                Icons.perm_contact_calendar,
                color: _selectedTab == 1 ? Colors.black : Colors.grey,
              ),
              onPressed: () {
                setState(() {
                  _selectedTab = 1;
                  _isGridView = false;
                });
              },
            ),
          ),
          Expanded(
            child: IconButton(
              icon: Icon(
                Icons.person_pin,
                color: _selectedTab == 2 ? Colors.black : Colors.grey,
              ),
              onPressed: () {
                setState(() {
                  _selectedTab = 2;
                  _isGridView = false;
                });
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPostsSection() {
    if (!_isGridView) {
      return const Padding(
        padding: EdgeInsets.all(50.0),
        child: Column(
          children: [
            Icon(Icons.perm_contact_calendar, size: 80, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'Photos and videos of you',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              'When people tag you in photos and videos,\nthey\'ll appear here.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 2,
        mainAxisSpacing: 2,
      ),
      itemCount: _posts.length,
      itemBuilder: (context, index) {
        final post = _posts[index];
        return _buildPostGridItem(post, index);
      },
    );
  }

  Widget _buildPostGridItem(Map<String, dynamic> post, int index) {
    return GestureDetector(
      onTap: () {
        // Handle post tap
      },
      child: Stack(
        children: [
          CachedNetworkImage(
            imageUrl: post['image'],
            width: double.infinity,
            height: double.infinity,
            fit: BoxFit.cover,
            placeholder: (context, url) => Container(
              color: Colors.grey.shade200,
            ),
            errorWidget: (context, url, error) => Container(
              color: Colors.grey.shade200,
              child: const Icon(Icons.error, color: Colors.grey),
            ),
          ),
          // Overlay for multiple images/videos
          if (index % 3 == 0)
            const Positioned(
              top: 8,
              right: 8,
              child: Row(
                children: [
                  Icon(Icons.collections, size: 16, color: Colors.white),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

// Edit Profile Sheet
class EditProfileSheet extends StatefulWidget {
  const EditProfileSheet({super.key});

  @override
  State<EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<EditProfileSheet> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _websiteController = TextEditingController();
  final TextEditingController _bioController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _genderController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Set initial values
    _nameController.text = 'Your Name';
    _usernameController.text = 'your_username';
    _websiteController.text = 'https://yourportfolio.com';
    _bioController.text = 'Flutter Developer | Instagram Clone';
    _emailController.text = 'your.email@example.com';
    _phoneController.text = '+91 9876543210';
    _genderController.text = 'Prefer not to say';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.9,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: Colors.grey.shade300)),
            ),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
                const Expanded(
                  child: Center(
                    child: Text(
                      'Edit Profile',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    // Save profile changes
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Profile updated successfully'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  },
                  child: const Text(
                    'Done',
                    style: TextStyle(
                      color: Colors.blue,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Profile Picture
                  _buildProfilePictureSection(),
                  const SizedBox(height: 20),
                  // Form Fields
                  _buildFormField('Name', _nameController),
                  _buildFormField('Username', _usernameController),
                  _buildFormField('Website', _websiteController),
                  _buildBioField('Bio', _bioController),
                  _buildFormField('Email', _emailController),
                  _buildFormField('Phone Number', _phoneController),
                  _buildGenderField('Gender', _genderController),
                  const SizedBox(height: 20),
                  // Additional Options
                  _buildOptionTile(
                      'Switch to Professional Account', Icons.work_outline),
                  _buildOptionTile(
                      'Personal Information Settings', Icons.settings_outlined),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfilePictureSection() {
    return Column(
      children: [
        Stack(
          children: [
            const CircleAvatar(
              radius: 50,
              backgroundImage: NetworkImage(
                'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=300',
              ),
            ),
            Positioned(
              bottom: 0,
              right: 0,
              child: Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  color: Colors.blue,
                  shape: BoxShape.circle,
                ),
                child:
                    const Icon(Icons.camera_alt, size: 18, color: Colors.white),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        const Text(
          'Change Profile Photo',
          style: TextStyle(
            color: Colors.blue,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildFormField(String label, TextEditingController controller) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: controller,
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBioField(String label, TextEditingController controller) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: controller,
            maxLines: 3,
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGenderField(String label, TextEditingController controller) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: controller,
            readOnly: true,
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              suffixIcon: const Icon(Icons.arrow_drop_down),
            ),
            onTap: () {
              _showGenderOptions(context);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildOptionTile(String title, IconData icon) {
    return ListTile(
      leading: Icon(icon, color: Colors.black),
      title: Text(title),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: () {
        // Handle option tap
      },
    );
  }

  void _showGenderOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SizedBox(
        height: 250,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: Colors.grey.shade300)),
              ),
              child: const Text(
                'Select Gender',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            _buildGenderOption('Male', context),
            _buildGenderOption('Female', context),
            _buildGenderOption('Custom', context),
            _buildGenderOption('Prefer not to say', context),
          ],
        ),
      ),
    );
  }

  Widget _buildGenderOption(String gender, BuildContext context) {
    return ListTile(
      title: Text(gender),
      onTap: () {
        setState(() {
          _genderController.text = gender;
        });
        Navigator.pop(context);
      },
    );
  }
}

// Settings Sheet
class SettingsSheet extends StatelessWidget {
  const SettingsSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: Colors.grey.shade300)),
            ),
            child: const Row(
              children: [
                Expanded(
                  child: Center(
                    child: Text(
                      'Settings',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // Account Section
                  _buildSectionHeader('Account'),
                  _buildSettingsOption(
                      Icons.settings, 'Account Settings', context),
                  _buildSettingsOption(Icons.security, 'Security', context),
                  _buildSettingsOption(Icons.lock_outline, 'Privacy', context),
                  _buildSettingsOption(
                      Icons.notifications, 'Notifications', context),
                  _buildSettingsOption(Icons.storage, 'Data Usage', context),

                  // Content Section
                  _buildSectionHeader('Content'),
                  _buildSettingsOption(Icons.bookmark_border, 'Saved', context),
                  _buildSettingsOption(Icons.qr_code, 'QR Code', context),
                  _buildSettingsOption(
                      Icons.favorite_border, 'Liked Posts', context),

                  // Support Section
                  _buildSectionHeader('Support'),
                  _buildSettingsOption(Icons.help_outline, 'Help', context),
                  _buildSettingsOption(Icons.info_outline, 'About', context),
                  _buildSettingsOption(
                      Icons.bug_report, 'Report a Problem', context),

                  // Actions Section
                  _buildSectionHeader('Actions'),
                  _buildSettingsOption(
                      Icons.switch_account, 'Switch Account', context),
                  _buildSettingsOption(Icons.logout, 'Log Out', context,
                      isLogout: true),

                  const SizedBox(height: 20),
                  const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text(
                      'Instagram Clone v1.0.0',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        color: Colors.grey.shade50,
        child: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.grey,
          ),
        ));
  }

  Widget _buildSettingsOption(IconData icon, String title, BuildContext context,
      {bool isLogout = false}) {
    return ListTile(
      leading: Icon(icon, color: isLogout ? Colors.red : Colors.black),
      title: Text(
        title,
        style: TextStyle(
          color: isLogout ? Colors.red : Colors.black,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: () {
        Navigator.pop(context);
        if (isLogout) {
          _showLogoutConfirmation(context);
        }
        // Handle other options
      },
    );
  }

  void _showLogoutConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Log Out'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Close settings
              // Handle logout logic
            },
            child: const Text(
              'Log Out',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}
