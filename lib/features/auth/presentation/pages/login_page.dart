/// File: lib/features/auth/presentation/pages/login_page.dart
/// 
/// HALAMAN LOGIN
/// =============
/// File ini menampilkan halaman login untuk autentikasi user.
/// User dapat login menggunakan email atau username beserta password.
/// 
/// FUNGSI UTAMA:
/// 1. Menampilkan form login dengan field email/username dan password
/// 2. Validasi input user
/// 3. Autentikasi user melalui AuthRepository
/// 4. Menyimpan session user setelah login berhasil
/// 5. Navigate ke HomePage (user biasa) atau AdminPage (admin)
/// 
/// INPUT DARI USER:
/// - Email atau Username (TextField)
/// - Password (TextField dengan obscureText)
/// 
/// PROSES:
/// 1. User memasukkan email/username dan password
/// 2. Klik tombol "Sign In"
/// 3. Validasi form
/// 4. Memanggil AuthRepository.login()
/// 5. Jika berhasil:
///    - Menyimpan user ID dan username ke UserPreferences
///    - Navigate ke HomePage (jika user biasa) atau AdminPage (jika admin)
/// 6. Jika gagal: Tampilkan pesan error
/// 
/// OUTPUT: Navigate ke halaman home atau admin setelah login berhasil
/// 
/// NAVIGASI:
/// - Jika username = 'admin': Navigate ke AdminPage
/// - Jika username != 'admin': Navigate ke HomePage
/// - Klik "Sign Up": Navigate ke SignUpPage
/// - Klik "Forgot Password?": Navigate ke ForgotPasswordPage

import 'package:flutter/material.dart';
import 'package:kiosk/core/theme/app_theme.dart';
import 'package:kiosk/core/utils/user_preferences.dart';
import 'package:kiosk/features/admin/presentation/pages/admin_page.dart';
import 'package:kiosk/features/auth/data/repositories/auth_repository.dart';
import 'package:kiosk/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:kiosk/features/auth/presentation/pages/sign_up_page.dart';
import 'package:kiosk/features/home/presentation/pages/home_page.dart';

/// Class LoginPage - Halaman login
/// 
/// StatefulWidget karena perlu mengelola state form dan loading.
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

/// State class untuk LoginPage
/// 
/// Mengelola state form, loading, dan password visibility.
class _LoginPageState extends State<LoginPage> {
  // Controller untuk field email/username
  final TextEditingController _emailOrUsernameController = TextEditingController();
  
  // Controller untuk field password
  final TextEditingController _passwordController = TextEditingController();
  
  // Key untuk form validation
  final _formKey = GlobalKey<FormState>();
  
  // Repository untuk operasi autentikasi
  final AuthRepository _authRepository = AuthRepository();
  
  // State untuk menyembunyikan/menampilkan password
  bool _obscurePassword = true;
  
  // State untuk loading indicator
  bool _isLoading = false;

  /// Dispose controllers saat widget dihapus
  /// 
  /// Penting untuk mencegah memory leak.
  @override
  void dispose() {
    _emailOrUsernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  /// Method untuk menangani proses login
  /// 
  /// PROSES:
  /// 1. Validasi form
  /// 2. Set loading state ke true
  /// 3. Panggil AuthRepository.login() dengan timeout 10 detik
  /// 4. Jika berhasil:
  ///    - Simpan user session ke UserPreferences
  ///    - Navigate ke HomePage atau AdminPage
  /// 5. Jika gagal: Tampilkan pesan error
  /// 
  /// CATATAN:
  /// - Timeout 10 detik untuk menghindari loading terlalu lama
  /// - Admin (username = 'admin') diarahkan ke AdminPage
  /// - User biasa diarahkan ke HomePage
  Future<void> _handleLogin() async {
    if (_formKey.currentState!.validate()) {
      print('=== LOGIN ATTEMPT START ===');
      print('Email/Username: ${_emailOrUsernameController.text.trim()}');
      print('Password length: ${_passwordController.text.length}');
      
      setState(() {
        _isLoading = true;
      });

      try {
        final user = await _authRepository.login(
          _emailOrUsernameController.text.trim(),
          _passwordController.text,
        ).timeout(
          const Duration(seconds: 10),
          onTimeout: () {
            print('Login timeout!');
            return null;
          },
        );
        
        print('Login result: ${user != null ? "SUCCESS" : "FAILED"}');

        if (!mounted) return;
        
        setState(() {
          _isLoading = false;
        });

        if (user != null) {
          // Save user to preferences
          await UserPreferences.saveUser(
            user['id'] as int,
            user['username'] as String,
          );

          // Check if admin (username = 'admin')
          if (user['username'] == 'admin') {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => const AdminPage(),
              ),
            );
          } else {
            // Navigasi langsung ke HomePage (tanpa bottom nav)
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => const HomePage(),
              ),
            );
          }
        } else {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Invalid email/username or password'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } catch (e) {
        if (!mounted) return;
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.pageBackground,
              Colors.white,
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 60),
                  // Logo/Icon
                  Center(
                    child: Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        color: AppColors.brandBrown.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.local_cafe_rounded,
                        size: 50,
                        color: AppColors.brandBrown,
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                  // Welcome Text
                  Text(
                    'Welcome Back',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.textColor,
                        ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Sign in to continue',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Colors.grey[600],
                        ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 48),
                  // Email or Username Field
                  TextFormField(
                    controller: _emailOrUsernameController,
                    keyboardType: TextInputType.text,
                    decoration: InputDecoration(
                      labelText: 'Email or Username',
                      hintText: 'Enter your email or username',
                      prefixIcon: const Icon(
                        Icons.person_outline,
                        color: AppColors.brandBrown,
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: Colors.grey[300]!),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: Colors.grey[300]!),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(
                          color: AppColors.brandBrown,
                          width: 2,
                        ),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your email or username';
                      }
                      // If it contains @, validate as email
                      if (value.contains('@')) {
                        if (!value.contains('.') || value.length < 5) {
                          return 'Please enter a valid email';
                        }
                      } else {
                        // Validate as username (at least 3 characters)
                        if (value.length < 3) {
                          return 'Username must be at least 3 characters';
                        }
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  // Password Field
                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      hintText: 'Enter your password',
                      prefixIcon: const Icon(
                        Icons.lock_outlined,
                        color: AppColors.brandBrown,
                      ),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          color: Colors.grey[600],
                        ),
                        onPressed: () {
                          setState(() {
                            _obscurePassword = !_obscurePassword;
                          });
                        },
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: Colors.grey[300]!),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: Colors.grey[300]!),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(
                          color: AppColors.brandBrown,
                          width: 2,
                        ),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your password';
                      }
                      if (value.length < 6) {
                        return 'Password must be at least 6 characters';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  // Forgot Password
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ForgotPasswordPage(),
                          ),
                        );
                      },
                      child: Text(
                        'Forgot Password?',
                        style: TextStyle(
                          color: AppColors.brandBrown,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  // Login Button
                  FilledButton(
                    onPressed: _isLoading ? null : _handleLogin,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.brandBrown,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 0,
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : const Text(
                            'Sign In',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                  const SizedBox(height: 24),
                  // Sign Up Link
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Don't have an account? ",
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const SignUpPage(),
                            ),
                          );
                        },
                        child: Text(
                          'Sign Up',
                          style: TextStyle(
                            color: AppColors.brandBrown,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

