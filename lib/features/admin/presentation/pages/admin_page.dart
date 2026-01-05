/// File: lib/features/admin/presentation/pages/admin_page.dart
/// 
/// HALAMAN UTAMA ADMIN
/// ====================
/// File ini menampilkan halaman utama admin dengan tab untuk Products, Orders, dan Sales.
/// Menggunakan TabBar untuk navigasi antar halaman admin.
/// 
/// FUNGSI UTAMA:
/// 1. Menampilkan TabBar dengan 3 tab: Products, Orders, Sales
/// 2. Menampilkan halaman sesuai tab yang dipilih
/// 3. Logout: Klik logo/logout untuk keluar dari aplikasi
/// 
/// TAB:
/// 1. Products (AdminProductsPage): Mengelola produk (CRUD)
/// 2. Sales (AdminSalesPage): Melihat statistik penjualan
/// 3. Orders (AdminOrdersPage): Mengelola order (approve, lihat detail)
/// 
/// INPUT DARI USER:
/// - Klik tab untuk berpindah halaman
/// - Klik logo/logout untuk logout
/// 
/// OUTPUT: Menampilkan halaman admin sesuai tab yang dipilih

import 'package:flutter/material.dart';
import 'package:kiosk/core/theme/app_theme.dart';
import 'package:kiosk/core/utils/user_preferences.dart';
import 'package:kiosk/features/admin/presentation/pages/admin_products_page.dart';
import 'package:kiosk/features/admin/presentation/pages/admin_sales_page.dart';
import 'package:kiosk/features/admin/presentation/pages/admin_orders_page.dart';
import 'package:kiosk/features/auth/presentation/pages/login_page.dart';

/// Class AdminPage - Halaman utama admin
/// 
/// StatefulWidget karena perlu mengelola state tab yang dipilih.
class AdminPage extends StatefulWidget {
  const AdminPage({super.key});

  @override
  State<AdminPage> createState() => _AdminPageState();
}

/// State class untuk AdminPage
/// 
/// Mengelola state tab yang dipilih.
class _AdminPageState extends State<AdminPage> {
  // Index tab yang sedang dipilih (0: Products, 1: Sales, 2: Orders)
  int _selectedIndex = 0;

  // List halaman untuk setiap tab
  final List<Widget> _pages = [
    const AdminProductsPage(), // Tab 0: Products
    const AdminSalesPage(), // Tab 1: Sales
    const AdminOrdersPage(), // Tab 2: Orders
  ];

  void _handleLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Logout'),
          content: const Text('Are you sure you want to logout?'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                // Close dialog first
                Navigator.pop(dialogContext);
                
                // Clear user session
                await UserPreferences.clearUser();
                
                // Wait a bit to ensure dialog is closed
                await Future.delayed(const Duration(milliseconds: 100));
                
                // Navigate to login page and remove all previous routes
                if (context.mounted) {
                  Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (context) => const LoginPage()),
                    (Route<dynamic> route) => false,
                  );
                }
              },
              style: FilledButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.brandBrown,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      _handleLogout(context);
                    },
                    child: const Icon(Icons.admin_panel_settings, color: Colors.white, size: 32),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Admin Panel',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.logout, color: Colors.white),
                    onPressed: () {
                      _handleLogout(context);
                    },
                  ),
                ],
              ),
            ),
            // Content
            Expanded(
              child: _pages[_selectedIndex],
            ),
            // Bottom Navigation
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: BottomNavigationBar(
                currentIndex: _selectedIndex,
                onTap: (index) {
                  setState(() {
                    _selectedIndex = index;
                  });
                },
                selectedItemColor: AppColors.brandBrown,
                unselectedItemColor: Colors.grey,
                items: const [
                  BottomNavigationBarItem(
                    icon: Icon(Icons.inventory_2),
                    label: 'Products',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.analytics),
                    label: 'Sales',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.receipt_long),
                    label: 'Orders',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

