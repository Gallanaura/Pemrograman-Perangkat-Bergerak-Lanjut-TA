/// File: lib/core/services/image_storage_service.dart
/// 
/// MANAJEMEN PENYIMPANAN GAMBAR PRODUK
/// ====================================
/// File ini menangani penyimpanan file gambar produk yang di-upload oleh admin
/// ke storage lokal device. Menggunakan path_provider untuk mendapatkan
/// direktori aplikasi.
/// 
/// FUNGSI UTAMA:
/// 1. saveProductImage(): Menyimpan file gambar ke storage lokal
/// 2. deleteProductImage(): Menghapus file gambar dari storage
/// 3. isLocalPath(): Mengecek apakah path adalah file lokal (bukan URL)
/// 
/// INPUT:
/// - saveProductImage: imageFile (File), productName (String)
/// - deleteProductImage: imagePath (String)
/// - isLocalPath: imagePath (String?)
/// 
/// OUTPUT:
/// - saveProductImage: String (path file yang disimpan)
/// - deleteProductImage: bool (true jika berhasil dihapus)
/// - isLocalPath: bool (true jika path lokal, false jika URL)
/// 
/// PENGGUNAAN:
/// - Saat admin upload gambar produk, gambar disimpan ke folder 'product_images'
/// - Path file disimpan di database (kolom image_url)
/// - Saat produk dihapus, file gambar juga dihapus
/// 
/// PLATFORM SUPPORT:
/// - Mobile/Desktop: Menyimpan file ke direktori aplikasi
/// - Web: Tidak didukung (throw UnsupportedError)

import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

/// Class ImageStorageService - Service untuk manajemen file gambar
/// 
/// Menggunakan pattern Singleton untuk memastikan hanya ada satu instance.
/// Semua operasi file gambar produk dilakukan melalui service ini.
class ImageStorageService {
  // Instance singleton
  static final ImageStorageService _instance = ImageStorageService._internal();
  
  // Factory constructor untuk mendapatkan instance
  factory ImageStorageService() => _instance;
  
  // Private constructor untuk Singleton pattern
  ImageStorageService._internal();

  /// Mendapatkan direktori untuk menyimpan gambar produk
  /// 
  /// Method ini mendapatkan atau membuat direktori 'product_images' di
  /// direktori aplikasi. Direktori ini digunakan untuk menyimpan semua
  /// gambar produk yang di-upload.
  /// 
  /// RETURN: Future<Directory> - Direktori untuk menyimpan gambar
  /// 
  /// LOKASI:
  /// - Mobile: /data/data/com.example.kiosk/app_flutter/product_images/
  /// - Desktop: {app_documents}/product_images/
  /// - Web: Throw UnsupportedError (web tidak mendukung file system)
  /// 
  /// PROSES:
  /// 1. Mendapatkan direktori aplikasi (getApplicationDocumentsDirectory)
  /// 2. Membuat subdirektori 'product_images'
  /// 3. Membuat direktori jika belum ada
  Future<Directory> _getProductImagesDirectory() async {
    if (kIsWeb) {
      // Web doesn't support file system access like mobile/desktop
      throw UnsupportedError('File storage not supported on web. Use image URLs instead.');
    }

    // Mendapatkan direktori aplikasi
    // Mobile: /data/data/com.example.kiosk/app_flutter/
    // Desktop: {user_documents}/kiosk/
    final appDir = await getApplicationDocumentsDirectory();
    
    // Membuat path ke subdirektori 'product_images'
    final imagesDir = Directory(path.join(appDir.path, 'product_images'));
    
    // Membuat direktori jika belum ada
    if (!await imagesDir.exists()) {
      await imagesDir.create(recursive: true); // recursive: true untuk membuat parent dir jika perlu
    }
    
    return imagesDir;
  }

  /// Menyimpan file gambar produk ke storage lokal
  /// 
  /// Method ini menyalin file gambar yang di-upload ke direktori 'product_images'
  /// dengan nama file yang unik berdasarkan nama produk dan timestamp.
  /// 
  /// PARAMETER:
  /// - imageFile: File gambar yang akan disimpan (File)
  /// - productName: Nama produk (String) - digunakan untuk nama file
  /// 
  /// PROSES:
  /// 1. Mendapatkan direktori penyimpanan gambar
  /// 2. Membuat nama file: {productName}_{timestamp}.{extension}
  /// 3. Menyalin file ke direktori penyimpanan
  /// 4. Mengembalikan path file yang disimpan
  /// 
  /// RETURN: Future<String> - Path lengkap file yang disimpan
  /// 
  /// CONTOH:
  /// - Input: imageFile (File), productName: "Dark Korawa"
  /// - Output: "/data/.../product_images/Dark_Korawa_1234567890.jpg"
  /// 
  /// CATATAN:
  /// - Nama produk di-sanitize (menghapus karakter khusus)
  /// - Timestamp digunakan untuk memastikan nama file unik
  /// - Extension file dipertahankan dari file asli
  Future<String> saveProductImage(File imageFile, String productName) async {
    if (kIsWeb) {
      throw UnsupportedError('File storage not supported on web. Use image URLs instead.');
    }

    // Mendapatkan direktori penyimpanan
    final imagesDir = await _getProductImagesDirectory();
    
    // Timestamp untuk membuat nama file unik
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    
    // Sanitize nama produk: hapus karakter khusus, ganti spasi dengan underscore
    // Contoh: "Dark Korawa!" -> "Dark_Korawa"
    final sanitizedProductName = productName
        .replaceAll(RegExp(r'[^\w\s-]'), '') // Hapus karakter khusus
        .replaceAll(' ', '_'); // Ganti spasi dengan underscore
    
    // Nama file: {productName}_{timestamp}.{extension}
    // Contoh: Dark_Korawa_1234567890.jpg
    final fileName = '${sanitizedProductName}_$timestamp${path.extension(imageFile.path)}';
    
    // Menyalin file ke direktori penyimpanan
    // copy() menyalin file, tidak memindahkan (file asli tetap ada)
    final savedFile = await imageFile.copy(path.join(imagesDir.path, fileName));
    
    // Mengembalikan path lengkap file yang disimpan
    // Path ini akan disimpan di database (kolom image_url)
    return savedFile.path;
  }

  /// Menghapus file gambar dari storage lokal
  /// 
  /// Method ini menghapus file gambar berdasarkan path-nya.
  /// Biasanya dipanggil saat produk dihapus atau gambar diganti.
  /// 
  /// PARAMETER:
  /// - imagePath: Path lengkap file gambar yang akan dihapus (String)
  /// 
  /// PROSES:
  /// 1. Membuat File object dari path
  /// 2. Cek apakah file ada
  /// 3. Hapus file jika ada
  /// 
  /// RETURN: Future<bool> - true jika berhasil dihapus, false jika gagal
  /// 
  /// CONTOH PENGGUNAAN:
  /// ```dart
  /// final deleted = await imageStorageService.deleteProductImage('/path/to/image.jpg');
  /// if (deleted) {
  ///   print('Image deleted successfully');
  /// }
  /// ```
  Future<bool> deleteProductImage(String imagePath) async {
    if (kIsWeb) {
      return false; // Web tidak mendukung file system
    }

    try {
      // Membuat File object dari path
      final file = File(imagePath);
      
      // Cek apakah file ada sebelum menghapus
      if (await file.exists()) {
        await file.delete(); // Hapus file
        return true; // Berhasil dihapus
      }
      
      // File tidak ada
      return false;
    } catch (e) {
      print('Error deleting image: $e');
      return false;
    }
  }

  /// Mengecek apakah path adalah file lokal (bukan URL)
  /// 
  /// Method ini digunakan untuk membedakan antara:
  /// - File lokal: "/path/to/image.jpg" -> return true
  /// - URL: "https://example.com/image.jpg" -> return false
  /// 
  /// PARAMETER:
  /// - imagePath: Path atau URL gambar (String?)
  /// 
  /// RETURN: bool
  /// - true: Path adalah file lokal
  /// - false: Path adalah URL atau null/empty
  /// 
  /// PENGGUNAAN:
  /// Digunakan untuk menentukan apakah harus menggunakan Image.file()
  /// (untuk file lokal) atau Image.network() (untuk URL).
  /// 
  /// CONTOH:
  /// ```dart
  /// if (imageStorageService.isLocalPath(imagePath)) {
  ///   // Gunakan Image.file()
  /// } else {
  ///   // Gunakan Image.network()
  /// }
  /// ```
  bool isLocalPath(String? imagePath) {
    // Jika null atau empty, bukan path lokal
    if (imagePath == null || imagePath.isEmpty) return false;
    
    // Check if it's a URL (starts with http:// or https://)
    // Jika dimulai dengan http:// atau https://, berarti URL
    if (imagePath.startsWith('http://') || imagePath.startsWith('https://')) {
      return false; // Ini URL, bukan file lokal
    }
    
    // Otherwise, assume it's a local file path
    // Jika tidak dimulai dengan http/https, berarti file lokal
    return true;
  }
}

