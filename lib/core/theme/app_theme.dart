/// File: lib/core/theme/app_theme.dart
/// 
/// TEMA DAN WARNA APLIKASI
/// ========================
/// File ini mendefinisikan warna brand dan tema aplikasi yang digunakan
/// secara konsisten di seluruh aplikasi. Semua warna dan styling global
/// didefinisikan di sini.
/// 
/// FUNGSI UTAMA:
/// 1. Mendefinisikan warna brand aplikasi (AppColors)
/// 2. Mengatur tema Material Design (AppTheme)
/// 3. Memastikan konsistensi warna di seluruh aplikasi
/// 
/// INPUT: Tidak ada input
/// OUTPUT: ThemeData yang digunakan oleh MaterialApp
/// 
/// PENGGUNAAN:
/// - AppColors digunakan di seluruh widget untuk warna konsisten
/// - AppTheme.light digunakan di MaterialApp sebagai tema global

import 'package:flutter/material.dart';

/// Class AppColors - Warna brand aplikasi
/// 
/// Semua warna yang digunakan di aplikasi didefinisikan di sini untuk
/// memastikan konsistensi. Jika ingin mengubah warna brand, cukup ubah
/// nilai di sini dan semua bagian aplikasi akan terupdate otomatis.
class AppColors {
  /// Warna utama brand aplikasi (coklat)
  /// Digunakan untuk: tombol, icon, accent, border
  /// Hex: #B27452
  static const brandBrown = Color(0xFFB27452);
  
  /// Warna background halaman
  /// Digunakan untuk: scaffold background, card background
  /// Hex: #F7F3EE (krem/beige)
  static const pageBackground = Color(0xFFF7F3EE);
  
  /// Warna background halaman (Dark Mode)
  static const pageBackgroundDark = Color(0xFF1E1E1E);
  
  /// Warna surface/card (Dark Mode)
  static const surfaceDark = Color(0xFF2C2C2C);
  
  /// Warna teks utama (Dark Mode)
  static const textColorDark = Color(0xFFE0E0E0);
  
  /// Warna teks utama (Light Mode)
  static const textColor = Color(0xFF4A3426);
}

/// Class AppTheme - Tema Material Design aplikasi
/// 
/// Mengatur tema global aplikasi menggunakan Material Design 3.
/// Tema ini akan diterapkan ke semua widget di aplikasi secara otomatis.
class AppTheme {
  /// Tema terang aplikasi
  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.pageBackground,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.brandBrown,
        brightness: Brightness.light,
      ),
      textTheme: ThemeData.light().textTheme.apply(
            bodyColor: AppColors.textColor,
            displayColor: AppColors.textColor,
          ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.pageBackground,
        foregroundColor: AppColors.textColor,
        elevation: 0,
      ),
    );
  }

  /// Tema gelap aplikasi
  /// 
  /// Menambahkan dukungan untuk mode gelap (Dark Mode).
  /// Menggunakan warna background dan surface yang lebih gelap.
  static ThemeData get dark {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.pageBackgroundDark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.brandBrown,
        brightness: Brightness.dark,
        surface: AppColors.surfaceDark,
        onSurface: AppColors.textColorDark,
      ),
      textTheme: ThemeData.dark().textTheme.apply(
            bodyColor: AppColors.textColorDark,
            displayColor: AppColors.textColorDark,
          ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.pageBackgroundDark,
        foregroundColor: AppColors.textColorDark,
        elevation: 0,
      ),
      // Customisasi komponen lain untuk dark mode
      cardTheme: const CardThemeData(
        color: AppColors.surfaceDark,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.surfaceDark,
        selectedItemColor: AppColors.brandBrown,
        unselectedItemColor: Colors.grey,
      ),
    );
  }
}

