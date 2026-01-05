/// File: lib/app.dart
/// 
/// WIDGET ROOT APLIKASI
/// ====================
/// File ini berisi widget root aplikasi (CokoApp) yang mengatur konfigurasi
/// global aplikasi seperti tema, routing, dan locale.
/// 
/// FUNGSI UTAMA:
/// 1. Mengatur MaterialApp sebagai root widget aplikasi
/// 2. Mengonfigurasi tema aplikasi (warna, font, dll)
/// 3. Menentukan halaman awal aplikasi (LoginPage)
/// 4. Mengatur DevicePreview untuk development
/// 
/// INPUT: Tidak ada input dari user
/// OUTPUT: MaterialApp yang dikonfigurasi dengan tema dan routing
/// 
/// ALUR KERJA:
/// 1. MaterialApp dibuat dengan konfigurasi tema
/// 2. Home di-set ke LoginPage (halaman pertama yang ditampilkan)
/// 3. DevicePreview diintegrasikan untuk preview di berbagai device

import 'package:device_preview/device_preview.dart';
import 'package:flutter/material.dart';
import 'package:kiosk/core/theme/app_theme.dart';
import 'package:kiosk/features/auth/presentation/pages/login_page.dart';

/// Class CokoApp - Widget root aplikasi
/// 
/// Widget ini adalah root dari seluruh aplikasi. Semua halaman dan widget
/// lainnya adalah child dari widget ini.
class CokoApp extends StatelessWidget {
  const CokoApp({super.key});

  @override
  Widget build(BuildContext context) {
    // MaterialApp: Root widget untuk aplikasi Material Design
    // Mengatur tema, routing, dan konfigurasi global aplikasi
    return MaterialApp(
      // Menyembunyikan banner "DEBUG" di pojok kanan atas
      debugShowCheckedModeBanner: false,
      
      // Judul aplikasi (digunakan untuk task switcher, dll)
      title: 'Coko Drinks',
      
      // DevicePreview configuration
      locale: DevicePreview.locale(context),
      builder: DevicePreview.appBuilder,
      
      // Tema aplikasi - menggunakan tema terang dan gelap
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      // Mengikuti pengaturan sistem HP secara langsung
      themeMode: ThemeMode.system,
      
      // Halaman awal aplikasi - LoginPage akan ditampilkan pertama kali
      // Setelah login, user akan diarahkan ke HomePage atau AdminPage
      home: const LoginPage(),
    );
  }
}
