/// File: lib/features/home/presentation/widgets/app_drawer.dart
///
/// NAVIGATION DRAWER (MENU SAMPING)
/// =================================
/// Custom widget untuk navigasi samping (Drawer).
/// Memenuhi syarat Assessment 3: Navigasi (Navigation Drawer).
///
/// FUNGSI:
/// 1. Menampilkan informasi user (Header)
/// 2. Menu navigasi (Home, Profile)
/// 3. Tombol Logout
///
library;

import 'package:flutter/material.dart';
import 'package:kiosk/core/theme/app_theme.dart';
import 'package:kiosk/core/utils/user_preferences.dart';
import 'package:kiosk/features/auth/presentation/pages/login_page.dart';
import 'package:kiosk/features/home/presentation/pages/home_page.dart';
import 'package:kiosk/features/home/presentation/pages/profile_page.dart';

class AppDrawer extends StatefulWidget {
  const AppDrawer({super.key});

  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer> {
  String _username = 'Guest';

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final username = await UserPreferences.getUsername();
    if (username != null && mounted) {
      setState(() {
        _username = username;
      });
    }
  }

  void _handleLogout(BuildContext context) async {
    // Tampilkan dialog konfirmasi
    final bool? shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Apakah anda yakin ingin keluar?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Keluar',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (shouldLogout == true && context.mounted) {
      await UserPreferences.clearUser();
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const LoginPage()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          // Header Drawer
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(
              color: AppColors.brandBrown,
            ),
            accountName: Text(
              _username,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            accountEmail: const Text('User Coko Drinks'), // Placeholder
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.white,
              child: Text(
                _username.isNotEmpty ? _username[0].toUpperCase() : 'G',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.brandBrown,
                ),
              ),
            ),
          ),

          // Menu Items
          ListTile(
            leading: const Icon(Icons.home_outlined),
            title: const Text('Beranda'),
            onTap: () {
              Navigator.pop(context); // Tutup drawer
              // Jika sudah di home, tidak perlu navigasi
            },
          ),
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: const Text('Profile'),
            onTap: () {
              Navigator.pop(context); // Tutup drawer
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfilePage()),
              );
            },
          ),
          
          const Spacer(), // Dorong logout ke bawah
          const Divider(),
          
          // Logout Menu
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text(
              'Logout',
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
            ),
            onTap: () => _handleLogout(context),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
