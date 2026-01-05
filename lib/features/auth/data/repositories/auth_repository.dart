/// File: lib/features/auth/data/repositories/auth_repository.dart
/// 
/// REPOSITORY AUTENTIKASI DAN MANAJEMEN USER
/// =========================================
/// File ini menangani semua operasi database terkait user:
/// login, signup, mendapatkan data user, dan update profil.
/// 
/// FUNGSI UTAMA:
/// 1. login(): Autentikasi user dengan email/username dan password
/// 2. signUp(): Mendaftarkan user baru
/// 3. getUserById(): Mengambil data user berdasarkan ID
/// 4. updateUser(): Memperbarui data profil user
/// 
/// INPUT:
/// - login: emailOrUsername (String), password (String)
/// - signUp: username, email, password, phone (optional)
/// - getUserById: userId (int)
/// - updateUser: userId, username (optional), email (optional), phone (optional)
/// 
/// OUTPUT:
/// - login: Map<String, dynamic>? (data user atau null jika gagal)
/// - signUp: bool (true jika berhasil)
/// - getUserById: Map<String, dynamic>? (data user atau null)
/// - updateUser: bool (true jika berhasil)
/// 
/// PENGGUNAAN:
/// - LoginPage memanggil login() untuk autentikasi
/// - SignUpPage memanggil signUp() untuk registrasi
/// - ProfilePage memanggil getUserById() dan updateUser() untuk edit profil

import 'package:sqflite/sqflite.dart';
import 'package:kiosk/core/database/database_helper.dart';

/// Class AuthRepository - Repository untuk operasi autentikasi
/// 
/// Menggunakan DatabaseHelper untuk mengakses database.
/// Semua operasi database terkait user dilakukan di sini.
class AuthRepository {
  // Instance DatabaseHelper (singleton)
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  /// Melakukan autentikasi user
  /// 
  /// Method ini mencari user di database berdasarkan email atau username,
  /// kemudian memverifikasi password. Jika cocok, mengembalikan data user.
  /// 
  /// PARAMETER:
  /// - emailOrUsername: Email atau username user (String)
  /// - password: Password user (String)
  /// 
  /// PROSES:
  /// 1. Query database untuk mencari user dengan email/username dan password
  /// 2. Jika ditemukan, return data user
  /// 3. Jika tidak ditemukan, return null
  /// 
  /// RETURN: Map<String, dynamic>? (data user atau null jika gagal)
  /// 
  /// CONTOH PENGGUNAAN:
  /// ```dart
  /// final user = await authRepository.login('admin@kiosk.com', 'admin123');
  /// if (user != null) {
  ///   // Login berhasil
  /// }
  /// ```
  Future<Map<String, dynamic>?> login(String emailOrUsername, String password) async {
    try {
      // Mendapatkan instance database
      final db = await _dbHelper.database;
      
      // Debug: Check all users (untuk debugging)
      // Menampilkan semua user di database untuk troubleshooting
      final allUsers = await db.query('users');
      print('All users in database: ${allUsers.length}');
      for (var user in allUsers) {
        print('User: ${user['username']}, Email: ${user['email']}');
      }
      
      // Query database untuk mencari user
      // WHERE: (email = ? OR username = ?) AND password = ?
      // Artinya: Cari user yang email ATAU username cocok, DAN password cocok
      final result = await db.query(
        'users', // Nama tabel
        where: '(email = ? OR username = ?) AND password = ?', // Kondisi WHERE
        whereArgs: [emailOrUsername, emailOrUsername, password], // Parameter untuk ?
        limit: 1, // Hanya perlu 1 hasil (user yang login)
      );

      print('Login attempt: $emailOrUsername, found: ${result.length}');
      
      // Jika user ditemukan, return data user
      if (result.isNotEmpty) {
        return result.first; // Return user pertama (seharusnya hanya 1)
      }
      
      // Jika tidak ditemukan, return null
      return null;
    } catch (e) {
      print('Login error: $e');
      return null;
    }
  }

  /// Mendaftarkan user baru
  /// 
  /// Method ini menyimpan data user baru ke database.
  /// Username dan email harus unique (tidak boleh duplikat).
  /// 
  /// PARAMETER:
  /// - username: Username user (String, required, unique)
  /// - email: Email user (String, required, unique)
  /// - password: Password user (String, required)
  /// - phone: Nomor HP user (String?, optional)
  /// 
  /// PROSES:
  /// 1. Insert data user ke tabel 'users'
  /// 2. Jika berhasil, return true
  /// 3. Jika gagal (misalnya username/email sudah ada), return false
  /// 
  /// RETURN: bool (true jika berhasil, false jika gagal)
  /// 
  /// CONTOH PENGGUNAAN:
  /// ```dart
  /// final success = await authRepository.signUp(
  ///   username: 'john_doe',
  ///   email: 'john@example.com',
  ///   password: 'password123',
  ///   phone: '081234567890',
  /// );
  /// ```
  Future<bool> signUp({
    required String username,
    required String email,
    required String password,
    String? phone,
  }) async {
    final db = await _dbHelper.database;

    try {
      // Insert user baru ke database
      await db.insert(
        'users', // Nama tabel
        {
          'username': username, // Username (unique)
          'email': email, // Email (unique)
          'password': password, // Password (disimpan plain text - untuk production sebaiknya di-hash)
          'phone': phone ?? '', // Nomor HP (kosong jika tidak diisi)
          'created_at': DateTime.now().toIso8601String(), // Timestamp
        },
      );
      return true; // Berhasil
    } catch (e) {
      // Gagal (biasanya karena username/email sudah ada)
      return false;
    }
  }

  /// Mengambil data user berdasarkan ID
  /// 
  /// Method ini mengambil data lengkap user dari database berdasarkan ID.
  /// 
  /// PARAMETER:
  /// - userId: ID user yang ingin diambil datanya (int)
  /// 
  /// RETURN: Map<String, dynamic>? (data user atau null jika tidak ditemukan)
  /// 
  /// DATA YANG DIKEMBALIKAN:
  /// - id: ID user
  /// - username: Username user
  /// - email: Email user
  /// - password: Password user
  /// - phone: Nomor HP user
  /// - created_at: Timestamp saat user dibuat
  /// 
  /// CONTOH PENGGUNAAN:
  /// ```dart
  /// final user = await authRepository.getUserById(1);
  /// if (user != null) {
  ///   print('Username: ${user['username']}');
  /// }
  /// ```
  Future<Map<String, dynamic>?> getUserById(int userId) async {
    final db = await _dbHelper.database;
    
    // Query database untuk mencari user berdasarkan ID
    final result = await db.query(
      'users', // Nama tabel
      where: 'id = ?', // WHERE id = userId
      whereArgs: [userId], // Parameter untuk ?
    );

    // Jika user ditemukan, return data user
    if (result.isNotEmpty) {
      return result.first;
    }
    
    // Jika tidak ditemukan, return null
    return null;
  }

  /// Memperbarui data profil user
  /// 
  /// Method ini memperbarui data user di database. Hanya field yang
  /// diberikan yang akan diupdate (partial update).
  /// 
  /// PARAMETER:
  /// - userId: ID user yang ingin diupdate (int, required)
  /// - username: Username baru (String?, optional)
  /// - email: Email baru (String?, optional)
  /// - phone: Nomor HP baru (String?, optional)
  /// 
  /// PROSES:
  /// 1. Membuat map data yang akan diupdate (hanya field yang diberikan)
  /// 2. Update database dengan data tersebut
  /// 3. Return true jika berhasil, false jika gagal
  /// 
  /// RETURN: bool (true jika berhasil, false jika gagal)
  /// 
  /// CONTOH PENGGUNAAN:
  /// ```dart
  /// // Update hanya email
  /// await authRepository.updateUser(
  ///   userId: 1,
  ///   email: 'newemail@example.com',
  /// );
  /// 
  /// // Update username dan phone
  /// await authRepository.updateUser(
  ///   userId: 1,
  ///   username: 'new_username',
  ///   phone: '081234567890',
  /// );
  /// ```
  Future<bool> updateUser({
    required int userId,
    String? username,
    String? email,
    String? phone,
  }) async {
    final db = await _dbHelper.database;
    
    // Map untuk menyimpan data yang akan diupdate
    final Map<String, dynamic> data = {};

    // Hanya tambahkan field ke map jika diberikan (tidak null)
    if (username != null) data['username'] = username;
    if (email != null) data['email'] = email;
    if (phone != null) data['phone'] = phone;

    // Jika tidak ada data yang akan diupdate, return false
    if (data.isEmpty) return false;

    try {
      // Update database
      final result = await db.update(
        'users', // Nama tabel
        data, // Data yang akan diupdate
        where: 'id = ?', // WHERE id = userId
        whereArgs: [userId], // Parameter untuk ?
      );
      
      // Return true jika ada row yang diupdate (result > 0)
      return result > 0;
    } catch (e) {
      print('Update user error: $e');
      return false;
    }
  }

  /// Memperbarui password user
  /// 
  /// Method ini mengubah password user di database.
  /// 
  /// PARAMETER:
  /// - userId: ID user yang ingin diupdate password-nya (int, required)
  /// - newPassword: Password baru (String, required)
  /// 
  /// PROSES:
  /// 1. Update kolom password di database
  /// 2. Return true jika berhasil, false jika gagal
  /// 
  /// RETURN: bool (true jika berhasil, false jika gagal)
  /// 
  /// CONTOH PENGGUNAAN:
  /// ```dart
  /// await authRepository.updatePassword(
  ///   userId: 1,
  ///   newPassword: 'passwordbaru123',
  /// );
  /// ```
  Future<bool> updatePassword({
    required int userId,
    required String newPassword,
  }) async {
    final db = await _dbHelper.database;

    try {
      // Update password di database
      final result = await db.update(
        'users', // Nama tabel
        {'password': newPassword}, // Password baru
        where: 'id = ?', // WHERE id = userId
        whereArgs: [userId], // Parameter untuk ?
      );
      
      // Return true jika ada row yang diupdate (result > 0)
      return result > 0;
    } catch (e) {
      print('Update password error: $e');
      return false;
    }
  }
}

