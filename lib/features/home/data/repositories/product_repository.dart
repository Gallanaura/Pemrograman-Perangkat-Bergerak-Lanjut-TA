/// File: lib/features/home/data/repositories/product_repository.dart
/// 
/// REPOSITORY UNTUK OPERASI CRUD PRODUK
/// =====================================
/// File ini menangani semua operasi database terkait produk:
/// mengambil, menambah, mengupdate, dan menghapus produk.
/// 
/// FUNGSI UTAMA:
/// 1. getAllProducts(): Mengambil semua produk dari database
/// 2. getProductsByCategory(): Mengambil produk berdasarkan kategori
/// 3. getProductById(): Mengambil satu produk berdasarkan ID
/// 4. insertProduct(): Menambahkan produk baru
/// 5. updateProduct(): Memperbarui produk yang sudah ada
/// 6. deleteProduct(): Menghapus produk
/// 7. mapToDrinks(): Mengkonversi data database ke model Drink
/// 
/// INPUT:
/// - getAllProducts: Tidak ada
/// - getProductsByCategory: category (String)
/// - getProductById: id (int)
/// - insertProduct: name, price, rating, imageUrl, category
/// - updateProduct: id, dan field-field yang ingin diupdate (optional)
/// - deleteProduct: id (int)
/// 
/// OUTPUT:
/// - getAllProducts: List<Map<String, dynamic>>
/// - getProductsByCategory: List<Map<String, dynamic>>
/// - getProductById: Map<String, dynamic>?
/// - insertProduct: int (ID produk yang baru dibuat)
/// - updateProduct: int (jumlah row yang diupdate)
/// - deleteProduct: int (jumlah row yang dihapus)
/// - mapToDrinks: List<Drink>
/// 
/// PENGGUNAAN:
/// - Home page memanggil getAllProducts() dan getProductsByCategory()
/// - Admin page memanggil semua fungsi untuk CRUD produk
/// - Promo page memanggil getProductsByCategory() untuk filter produk

import 'package:sqflite/sqflite.dart';
import 'package:kiosk/core/database/database_helper.dart';
import 'package:kiosk/features/home/data/models/drink.dart';

/// Class ProductRepository - Repository untuk operasi produk
/// 
/// Menggunakan DatabaseHelper untuk mengakses database.
/// Semua operasi database terkait produk dilakukan di sini.
class ProductRepository {
  // Instance DatabaseHelper (singleton)
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  /// Mengambil semua produk dari database
  /// 
  /// Method ini mengambil semua produk yang ada di database,
  /// diurutkan berdasarkan nama produk (A-Z).
  /// 
  /// RETURN: Future<List<Map<String, dynamic>>> - List semua produk
  /// 
  /// CONTOH PENGGUNAAN:
  /// ```dart
  /// final products = await productRepository.getAllProducts();
  /// ```
  Future<List<Map<String, dynamic>>> getAllProducts() async {
    final db = await _dbHelper.database;
    return await db.query('products', orderBy: 'name');
  }

  /// Mengambil produk berdasarkan kategori
  /// 
  /// Method ini mengambil produk yang memiliki kategori tertentu.
  /// Menggunakan case-insensitive comparison untuk menghindari masalah
  /// case sensitivity (huruf besar/kecil).
  /// 
  /// PARAMETER:
  /// - category: Kategori produk yang dicari (String)
  /// 
  /// RETURN: Future<List<Map<String, dynamic>>> - List produk dengan kategori tertentu
  /// 
  /// CONTOH PENGGUNAAN:
  /// ```dart
  /// final recommended = await productRepository.getProductsByCategory('recommended');
  /// ```
  Future<List<Map<String, dynamic>>> getProductsByCategory(String category) async {
    final db = await _dbHelper.database;
    // Use LOWER() for case-insensitive comparison to handle any case variations
    final result = await db.rawQuery(
      'SELECT * FROM products WHERE LOWER(TRIM(category)) = LOWER(TRIM(?)) ORDER BY name',
      [category],
    );
    print('Query for category "$category": Found ${result.length} products');
    if (result.isNotEmpty) {
      print('Sample product categories: ${result.map((p) => p['category']).toList()}');
    }
    return result;
  }

  /// Mengambil satu produk berdasarkan ID
  /// 
  /// PARAMETER:
  /// - id: ID produk yang dicari (int)
  /// 
  /// RETURN: Future<Map<String, dynamic>?> - Data produk atau null jika tidak ditemukan
  /// 
  /// CONTOH PENGGUNAAN:
  /// ```dart
  /// final product = await productRepository.getProductById(1);
  /// ```
  Future<Map<String, dynamic>?> getProductById(int id) async {
    final db = await _dbHelper.database;
    final result = await db.query(
      'products',
      where: 'id = ?',
      whereArgs: [id],
    );
    return result.isNotEmpty ? result.first : null;
  }

  /// Menambahkan produk baru ke database
  /// 
  /// PARAMETER:
  /// - name: Nama produk (String, required)
  /// - price: Harga produk dalam rupiah (int, required)
  /// - rating: Rating produk (double, default 4.0)
  /// - imageUrl: URL atau path file gambar (String?, optional)
  /// - category: Kategori produk (String, default 'all')
  /// 
  /// RETURN: Future<int> - ID produk yang baru dibuat
  /// 
  /// CONTOH PENGGUNAAN:
  /// ```dart
  /// final productId = await productRepository.insertProduct(
  ///   name: 'Dark Korawa',
  ///   price: 20000,
  ///   rating: 4.5,
  ///   category: 'recommended',
  /// );
  /// ```
  Future<int> insertProduct({
    required String name,
    required int price,
    double rating = 4.0,
    String? imageUrl,
    String category = 'all',
  }) async {
    final db = await _dbHelper.database;
    return await db.insert(
      'products',
      {
        'name': name,
        'price': price,
        'rating': rating,
        'image_url': imageUrl ?? '',
        'category': category,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      },
    );
  }

  /// Memperbarui produk yang sudah ada
  /// 
  /// Hanya field yang diberikan yang akan diupdate (partial update).
  /// 
  /// PARAMETER:
  /// - id: ID produk yang akan diupdate (int, required)
  /// - name: Nama baru (String?, optional)
  /// - price: Harga baru (int?, optional)
  /// - rating: Rating baru (double?, optional)
  /// - imageUrl: URL/path gambar baru (String?, optional)
  /// - category: Kategori baru (String?, optional)
  /// 
  /// RETURN: Future<int> - Jumlah row yang diupdate
  /// 
  /// CONTOH PENGGUNAAN:
  /// ```dart
  /// await productRepository.updateProduct(
  ///   id: 1,
  ///   price: 25000,
  ///   category: 'discount',
  /// );
  /// ```
  Future<int> updateProduct({
    required int id,
    String? name,
    int? price,
    double? rating,
    String? imageUrl,
    String? category,
  }) async {
    final db = await _dbHelper.database;
    final Map<String, dynamic> data = {
      'updated_at': DateTime.now().toIso8601String(),
    };

    if (name != null) data['name'] = name;
    if (price != null) data['price'] = price;
    if (rating != null) data['rating'] = rating;
    if (imageUrl != null) data['image_url'] = imageUrl;
    if (category != null) data['category'] = category;

    return await db.update(
      'products',
      data,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Menghapus produk dari database
  /// 
  /// PARAMETER:
  /// - id: ID produk yang akan dihapus (int)
  /// 
  /// RETURN: Future<int> - Jumlah row yang dihapus
  /// 
  /// CATATAN:
  /// - Hanya menghapus produk, tidak menghapus file gambar
  /// - Untuk menghapus file gambar juga, gunakan ImageStorageService
  /// 
  /// CONTOH PENGGUNAAN:
  /// ```dart
  /// await productRepository.deleteProduct(1);
  /// ```
  Future<int> deleteProduct(int id) async {
    final db = await _dbHelper.database;
    return await db.delete(
      'products',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Mengkonversi List<Map> dari database ke List<Drink>
  /// 
  /// Method ini mengkonversi data mentah dari database (Map) menjadi
  /// model Drink yang digunakan di UI.
  /// 
  /// PARAMETER:
  /// - maps: List data produk dari database (List<Map<String, dynamic>>)
  /// 
  /// RETURN: List<Drink> - List model Drink
  /// 
  /// CONTOH PENGGUNAAN:
  /// ```dart
  /// final products = await productRepository.getAllProducts();
  /// final drinks = productRepository.mapToDrinks(products);
  /// ```
  List<Drink> mapToDrinks(List<Map<String, dynamic>> maps) {
    return maps.map((map) {
      return Drink(
        map['name'] as String,
        id: map['id'] as int?,
        price: map['price'] as int,
        rating: (map['rating'] as num).toDouble(),
        imageUrl: map['image_url'] as String?,
        category: map['category'] as String? ?? 'all',
      );
    }).toList();
  }
}

