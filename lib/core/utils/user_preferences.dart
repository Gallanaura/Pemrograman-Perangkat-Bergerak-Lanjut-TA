/// File: lib/core/utils/user_preferences.dart
/// 
/// MANAJEMEN SESSION USER
/// =======================
/// File ini mengelola penyimpanan data user session menggunakan SharedPreferences.
/// SharedPreferences adalah penyimpanan key-value sederhana yang persisten
/// di device (tetap tersimpan meskipun aplikasi ditutup).
/// 
/// FUNGSI UTAMA:
/// 1. Menyimpan data user setelah login (userId, username)
/// 2. Mengambil data user yang sedang login
/// 3. Menghapus data user saat logout
/// 
/// INPUT:
/// - saveUser: userId (int), username (String)
/// - getUserId: Tidak ada
/// - getUsername: Tidak ada
/// - clearUser: Tidak ada
/// 
/// OUTPUT:
/// - saveUser: void (menyimpan ke SharedPreferences)
/// - getUserId: int? (ID user atau null jika belum login)
/// - getUsername: String? (username atau null jika belum login)
/// - clearUser: void (menghapus data dari SharedPreferences)
/// 
/// PENGGUNAAN:
/// - Setelah login berhasil, panggil saveUser() untuk menyimpan session
/// - Di halaman lain, panggil getUserId() untuk mendapatkan ID user yang login
/// - Saat logout, panggil clearUser() untuk menghapus session
/// 
/// CATATAN:
/// - Data disimpan secara lokal di device
/// - Data tetap tersimpan meskipun aplikasi ditutup
/// - Data dihapus saat uninstall aplikasi

import 'package:shared_preferences/shared_preferences.dart';

/// Class UserPreferences - Utility untuk manajemen session user
/// 
/// Menggunakan SharedPreferences untuk menyimpan data user session.
/// Semua method adalah static, jadi bisa dipanggil langsung tanpa
/// membuat instance.
class UserPreferences {
  // Key untuk menyimpan user ID di SharedPreferences
  static const String _userIdKey = 'user_id';
  
  // Key untuk menyimpan username di SharedPreferences
  static const String _usernameKey = 'username';

  /// Menyimpan data user yang sedang login
  /// 
  /// Dipanggil setelah login berhasil untuk menyimpan session user.
  /// Data ini akan digunakan di halaman lain untuk identifikasi user.
  /// 
  /// PARAMETER:
  /// - userId: ID user dari database (int)
  /// - username: Username user (String)
  /// 
  /// CONTOH PENGGUNAAN:
  /// ```dart
  /// await UserPreferences.saveUser(1, 'john_doe');
  /// ```
  static Future<void> saveUser(int userId, String username) async {
    // Mendapatkan instance SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    
    // Menyimpan user ID sebagai integer
    await prefs.setInt(_userIdKey, userId);
    
    // Menyimpan username sebagai string
    await prefs.setString(_usernameKey, username);
  }

  /// Mengambil ID user yang sedang login
  /// 
  /// Mengembalikan ID user jika sudah login, atau null jika belum login.
  /// 
  /// RETURN: int? (ID user atau null)
  /// 
  /// CONTOH PENGGUNAAN:
  /// ```dart
  /// final userId = await UserPreferences.getUserId();
  /// if (userId != null) {
  ///   // User sudah login
  /// }
  /// ```
  static Future<int?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    // Mengambil user ID, return null jika tidak ada
    return prefs.getInt(_userIdKey);
  }

  /// Mengambil username user yang sedang login
  /// 
  /// Mengembalikan username jika sudah login, atau null jika belum login.
  /// 
  /// RETURN: String? (username atau null)
  /// 
  /// CONTOH PENGGUNAAN:
  /// ```dart
  /// final username = await UserPreferences.getUsername();
  /// print('Masuk sebagai: $username');
  /// ```
  static Future<String?> getUsername() async {
    final prefs = await SharedPreferences.getInstance();
    // Mengambil username, return null jika tidak ada
    return prefs.getString(_usernameKey);
  }

  /// Menghapus data user session (logout)
  /// 
  /// Menghapus semua data user yang tersimpan di SharedPreferences.
  /// Dipanggil saat user logout untuk membersihkan session.
  /// 
  /// CONTOH PENGGUNAAN:
  /// ```dart
  /// await UserPreferences.clearUser();
  /// // Setelah ini, getUserId() akan return null
  /// ```
  static Future<void> clearUser() async {
    final prefs = await SharedPreferences.getInstance();
    // Menghapus user ID
    await prefs.remove(_userIdKey);
    // Menghapus username
    await prefs.remove(_usernameKey);
  }
}

