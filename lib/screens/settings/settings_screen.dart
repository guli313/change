import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../auth/login_screen.dart';
import '../profile/edit_profile_screen.dart';
import 'delete_account_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _userName = 'User';
  String _userEmail = '';
  bool _isGuest = false;
  Map<String, String> _profileData = {};

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  void _loadUserData() {
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user != null) {
        final metadata = user.userMetadata ?? {};
        final name = metadata['name']?.toString() ??
            metadata['full_name']?.toString() ??
            (user.email != null ? user.email!.split('@')[0] : 'User');
        final phone = metadata['phone']?.toString() ?? '';
        final bio = metadata['bio']?.toString() ?? '';
        setState(() {
          _userName = name;
          _userEmail = user.email ?? '';
          _isGuest = user.isAnonymous;
          _profileData = {
            'name': name,
            'email': user.email ?? '',
            'phone': phone,
            'bio': bio,
          };
        });
      }
    } catch (e) {
      debugPrint('Error loading user data: $e');
    }
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1717),
        title: const Text('Logout', style: TextStyle(color: Colors.white)),
        content: const Text(
          'Are you sure you want to logout?',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Logout', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      try {
        await Supabase.instance.client.auth.signOut();
        if (mounted) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const LoginScreen()),
            (route) => false,
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Logout failed: $e')),
          );
        }
      }
    }
  }

  void _showInfoDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1717),
        title: Text(title, style: const TextStyle(color: Colors.white)),
        content: Text(message, style: const TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child:
                const Text('OK', style: TextStyle(color: Color(0xFFCBA35C))),
          ),
        ],
      ),
    );
  }

  void _openEditProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EditProfileScreen(
          currentData: _profileData,
          isGuest: _isGuest,
        ),
      ),
    );
  }

  Widget _buildTile({
    required IconData icon,
    required String title,
    required Color color,
    VoidCallback? onTap,
  }) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: color),
      ),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w500),
      ),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
    );
  }

  Widget _sectionTitle(String text, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, top: 20),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF6F7FB),
      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Image.asset(
                'assets/icons/appicon.png',
                height: 24,
                width: 24,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(width: 8),
            const Text(
              "Settings",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          // ── Profile Card ──────────────────────────────────────────
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.deepPurple,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 35,
                  backgroundColor: Colors.white,
                  child: Icon(Icons.person, size: 38, color: Colors.deepPurple),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _userName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _userEmail,
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: _openEditProfile,
                  icon: const Icon(Icons.edit, color: Colors.white),
                ),
              ],
            ),
          ),

          // ── Account ───────────────────────────────────────────────
          _sectionTitle("Account"),

          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18)),
            child: Column(
              children: [
                _buildTile(
                  icon: Icons.person_outline,
                  title: "Edit Profile",
                  color: Colors.blue,
                  onTap: _openEditProfile,
                ),
                const Divider(height: 1),
                _buildTile(
                  icon: Icons.lock_outline,
                  title: "Privacy",
                  color: Colors.red,
                  onTap: () => _showInfoDialog(
                    'Privacy Policy',
                    'We collect your email, location, and profile data to help you find roommates. '
                        'Your data is stored securely on Supabase and is never sold to third parties. '
                        'You can delete your account at any time.',
                  ),
                ),
                const Divider(height: 1),
                _buildTile(
                  icon: Icons.notifications_none,
                  title: "Notifications",
                  color: Colors.orange,
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Notification settings coming soon'),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                ),
                const Divider(height: 1),
                _buildTile(
                  icon: Icons.help_outline,
                  title: "Help & Support",
                  color: Colors.green,
                  onTap: () => _showInfoDialog(
                    'Help & Support',
                    'For support, contact us at:\nsupport@roommatefinder.com\n\n'
                        'We typically respond within 24 hours.',
                  ),
                ),
              ],
            ),
          ),

          // ── General ───────────────────────────────────────────────
          _sectionTitle("General"),

          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18)),
            child: Column(
              children: [
                _buildTile(
                  icon: Icons.info_outline,
                  title: "About App",
                  color: Colors.indigo,
                  onTap: () => _showInfoDialog(
                    'About Roommate Finder',
                    'Roommate Finder v1.0.0\n\n'
                        'Find your perfect living partner. Browse verified listings, '
                        'chat securely, and connect with compatible roommates near you.\n\n'
                        '© 2026 Roommate Finder. All rights reserved.',
                  ),
                ),
                const Divider(height: 1),
                _buildTile(
                  icon: Icons.description_outlined,
                  title: "Terms & Conditions",
                  color: Colors.teal,
                  onTap: () => _showInfoDialog(
                    'Terms & Conditions',
                    'By using Roommate Finder, you agree to:\n\n'
                        '• Provide accurate profile information\n'
                        '• Treat other users with respect\n'
                        '• Not post false or misleading listings\n'
                        '• Not use the app for illegal activities\n\n'
                        'Violations may result in account suspension.',
                  ),
                ),
              ],
            ),
          ),

          // ── Danger Zone ───────────────────────────────────────────
          _sectionTitle("Danger Zone", color: Colors.red),

          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(color: Colors.red.shade200),
            ),
            child: _buildTile(
              icon: Icons.delete_forever_outlined,
              title: "Delete Account",
              color: Colors.red,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const DeleteAccountScreen(),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 35),

          // ── Logout Button ─────────────────────────────────────────
          SizedBox(
            height: 55,
            child: ElevatedButton.icon(
              onPressed: _logout,
              icon: const Icon(Icons.logout),
              label: const Text(
                "Logout",
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
          ),

          const SizedBox(height: 25),

          const Center(
            child: Text(
              "Roommate Finder v1.0.0",
              style: TextStyle(color: Colors.grey),
            ),
          ),
        ],
      ),
    );
  }
}
