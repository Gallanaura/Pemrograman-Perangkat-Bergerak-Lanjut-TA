/// File: lib/main.dart
/// 
/// TITIK MASUK APLIKASI
/// =====================
/// File ini adalah titik masuk utama aplikasi Flutter. Semua aplikasi Flutter
/// harus memiliki fungsi main() yang akan dipanggil pertama kali saat aplikasi
/// dijalankan.
/// 
/// FUNGSI UTAMA:
/// 1. Menginisialisasi Flutter binding - diperlukan sebelum menggunakan
///    Flutter widgets dan services
/// 2. Mengecek platform web untuk inisialisasi database khusus web
/// 3. Menjalankan aplikasi dengan DevicePreview untuk development
/// 
/// INPUT: Tidak ada input dari user
/// OUTPUT: Menjalankan aplikasi Flutter dengan widget CokoApp
/// 
/// ALUR KERJA:
/// 1. WidgetsFlutterBinding.ensureInitialized() - inisialisasi Flutter
/// 2. Cek jika platform web - untuk setup database web
/// 3. runApp() - menjalankan aplikasi dengan DevicePreview wrapper
///    DevicePreview memungkinkan preview aplikasi di berbagai device
///    saat development (tidak aktif di release mode)

import 'package:device_preview/device_preview.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:kiosk/app.dart';

/// Fungsi main() - Titik masuk aplikasi
/// 
/// Fungsi ini dipanggil pertama kali saat aplikasi dijalankan.
/// Menginisialisasi Flutter dan menjalankan aplikasi.
void main() async {
  // Inisialisasi Flutter binding - WAJIB dipanggil sebelum menggunakan
  // Flutter widgets, services, atau plugins
  WidgetsFlutterBinding.ensureInitialized();
  
  // Inisialisasi database factory untuk web jika berjalan di web
  // Di platform web, database menggunakan IndexedDB yang memerlukan
  // inisialisasi khusus. Inisialisasi ini dilakukan di database_web.dart
  if (kIsWeb) {
    // Import dan inisialisasi web database factory
    // Ini akan ditangani di database_web.dart
  }
  
  // Menjalankan aplikasi Flutter
  // DevicePreview: Widget untuk preview aplikasi di berbagai device
  //   - enabled: true di development mode, false di release mode
  //   - builder: Membungkus CokoApp dengan DevicePreview
  runApp(
    DevicePreview(
      enabled: !kReleaseMode,
      builder: (context) => const CokoApp(),
    ),
  );
}
