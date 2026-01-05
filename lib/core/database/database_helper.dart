/// File: lib/core/database/database_helper.dart
/// 
/// MANAJEMEN DATABASE SQLITE
/// ==========================
/// File ini adalah inti dari sistem database aplikasi. Menggunakan pattern
/// Singleton untuk memastikan hanya ada satu instance database yang digunakan
/// di seluruh aplikasi.
/// 
/// FUNGSI UTAMA:
/// 1. Menginisialisasi database SQLite
/// 2. Membuat semua tabel database (users, products, orders, dll)
/// 3. Memastikan user default selalu ada (admin dan user)
/// 4. Menangani migrasi database saat versi berubah
/// 5. Menyisipkan data default (produk, promo, user)
/// 
/// INPUT: Tidak ada input langsung dari user
/// OUTPUT: Instance Database SQLite yang siap digunakan
/// 
/// PENGGUNAAN:
/// - Dipanggil oleh repository-repository untuk operasi database
/// - DatabaseHelper.instance.database untuk mendapatkan instance database
/// 
/// PLATFORM SUPPORT:
/// - Mobile (Android/iOS): Menggunakan sqflite
/// - Desktop (Windows/Mac/Linux): Menggunakan sqflite_common_ffi
/// - Web: Menggunakan sqflite_common_ffi_web (IndexedDB)
/// 
/// CONDITIONAL IMPORTS:
/// - database_stub.dart: Stub untuk compile-time
/// - database_io.dart: Untuk mobile dan desktop (dart.library.io)
/// - database_web.dart: Untuk web (dart.library.html)

import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart' hide openDatabase, getDatabasesPath;

// Conditional imports for mobile vs desktop
// Import file yang sesuai dengan platform yang digunakan
import 'database_stub.dart'
    if (dart.library.io) 'database_io.dart'
    if (dart.library.html) 'database_web.dart';

/// Class DatabaseHelper - Singleton untuk manajemen database
/// 
/// Menggunakan pattern Singleton untuk memastikan hanya ada satu instance
/// database di seluruh aplikasi. Ini penting untuk menghindari konflik
/// dan memastikan konsistensi data.
class DatabaseHelper {
  // Instance singleton - hanya ada satu instance di seluruh aplikasi
  static final DatabaseHelper instance = DatabaseHelper._init();
  
  // Database instance - disimpan di sini setelah diinisialisasi
  static Database? _database;

  // Private constructor untuk Singleton pattern
  // Tidak bisa dibuat instance baru dari luar class
  DatabaseHelper._init();

  /// Getter untuk mendapatkan instance database
  /// 
  /// Jika database belum diinisialisasi, akan membuat database baru.
  /// Setelah database dibuat, akan memastikan user default ada.
  /// 
  /// RETURN: Future<Database> - Instance database SQLite
  /// 
  /// CONTOH PENGGUNAAN:
  /// ```dart
  /// final db = await DatabaseHelper.instance.database;
  /// final users = await db.query('users');
  /// ```
  Future<Database> get database async {
    // Jika database sudah ada, langsung return
    if (_database != null) return _database!;
    
    try {
      // Inisialisasi database dengan nama file 'kiosk.db'
      _database = await _initDB('kiosk.db');
      
      // Memastikan user default (admin dan user) selalu ada
      // Dipanggil setiap kali database diakses untuk pertama kali
      await _ensureDefaultUsers();
      
      return _database!;
    } catch (e) {
      print('Database initialization error: $e');
      rethrow;
    }
  }

  /// Memastikan user default selalu ada di database
  /// 
  /// Method ini dipanggil setiap kali database diakses untuk pertama kali.
  /// Memastikan user admin dan user regular selalu ada, sehingga aplikasi
  /// bisa langsung digunakan tanpa perlu registrasi manual.
  /// 
  /// USER DEFAULT:
  /// 1. Admin:
  ///    - Username: admin
  ///    - Email: admin@kiosk.com
  ///    - Password: admin123
  ///    - Phone: (kosong)
  /// 
  /// 2. User Regular:
  ///    - Username: user
  ///    - Email: user@kiosk.com
  ///    - Password: user123
  ///    - Phone: 081234567890
  /// 
  /// PROSES:
  /// 1. Cek apakah admin sudah ada
  /// 2. Cek apakah user regular sudah ada
  /// 3. Insert user yang belum ada
  /// 4. Verify semua user
  Future<void> _ensureDefaultUsers() async {
    if (_database == null) {
      print('Database is null, cannot ensure default users');
      return;
    }
    
    try {
      print('Checking default users...');
      
      // Check if admin exists
      // Query database untuk mencari user dengan username 'admin'
      final adminCheck = await _database!.query(
        'users',
        where: 'username = ?', // WHERE username = 'admin'
        whereArgs: ['admin'], // Parameter untuk query
        limit: 1, // Hanya perlu 1 hasil
      );
      
      // Check if user exists
      // Query database untuk mencari user dengan username 'user'
      final userCheck = await _database!.query(
        'users',
        where: 'username = ?', // WHERE username = 'user'
        whereArgs: ['user'], // Parameter untuk query
        limit: 1, // Hanya perlu 1 hasil
      );
      
      print('Admin exists: ${adminCheck.isNotEmpty}');
      print('User exists: ${userCheck.isNotEmpty}');
      
      // Timestamp untuk created_at
      final now = DateTime.now().toIso8601String();
      
      // Insert admin if doesn't exist
      // Jika admin belum ada, insert admin baru
      if (adminCheck.isEmpty) {
        print('Inserting admin user...');
        await _database!.insert(
          'users', // Nama tabel
          {
            'username': 'admin',
            'email': 'admin@kiosk.com',
            'password': 'admin123',
            'phone': '',
            'created_at': now,
          },
          conflictAlgorithm: ConflictAlgorithm.ignore, // Ignore jika sudah ada
        );
        print('Admin user inserted');
      }
      
      // Insert user if doesn't exist
      // Jika user regular belum ada, insert user baru
      if (userCheck.isEmpty) {
        print('Inserting regular user...');
        await _database!.insert(
          'users', // Nama tabel
          {
            'username': 'user',
            'email': 'user@kiosk.com',
            'password': 'user123',
            'phone': '081234567890',
            'created_at': now,
          },
          conflictAlgorithm: ConflictAlgorithm.ignore, // Ignore jika sudah ada
        );
        print('Regular user inserted');
      }
      
      // Verify all users
      // Query semua user untuk verifikasi
      final allUsers = await _database!.query('users');
      print('Total users after ensuring defaults: ${allUsers.length}');
      for (var user in allUsers) {
        print('  - ${user['username']} (${user['email']})');
      }
    } catch (e) {
      print('Error ensuring default users: $e');
    }
  }

  /// Menginisialisasi database SQLite
  /// 
  /// Method ini membuat atau membuka database SQLite dengan nama file tertentu.
  /// Mengatur path database sesuai platform (mobile, desktop, web).
  /// 
  /// PARAMETER:
  /// - filePath: Nama file database (contoh: 'kiosk.db')
  /// 
  /// PROSES:
  /// 1. Mendapatkan path direktori database sesuai platform
  /// 2. Membuat direktori jika belum ada (untuk desktop)
  /// 3. Membuka database dengan version 2
  /// 4. Jika database baru, panggil _createDB()
  /// 5. Jika versi berubah, panggil _onUpgrade()
  /// 
  /// RETURN: Future<Database> - Instance database yang sudah dibuka
  Future<Database> _initDB(String filePath) async {
    try {
      // Mendapatkan path direktori database sesuai platform
      // - Mobile: /data/data/com.example.kiosk/databases/
      // - Desktop: {app_documents}/databases/
      // - Web: (tidak menggunakan file system)
      final dbPath = await getDatabasesPath();
      
      // Create databases directory if it doesn't exist (for desktop)
      // Skip for web platform (web tidak menggunakan file system)
      if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
        final dir = Directory(dbPath);
        if (!await dir.exists()) {
          await dir.create(recursive: true); // Buat direktori jika belum ada
        }
      }
      
      // Path lengkap file database
      // Web: hanya nama file (disimpan di IndexedDB)
      // Mobile/Desktop: path lengkap dengan direktori
      final path = kIsWeb ? filePath : join(dbPath, filePath);

      // Membuka database SQLite
      return await openDatabase(
        path, // Path file database
        version: 2, // Versi database (untuk migration)
        onCreate: _createDB, // Callback saat database pertama kali dibuat
        onUpgrade: _onUpgrade, // Callback saat versi database berubah
        singleInstance: true, // Hanya satu instance database
      );
    } catch (e) {
      print('Database init error: $e');
      rethrow;
    }
  }

  /// Membuat semua tabel database saat pertama kali dibuat
  /// 
  /// Method ini dipanggil otomatis saat database pertama kali dibuat.
  /// Membuat 5 tabel utama: users, products, orders, order_items, promos.
  /// Juga membuat index untuk performa query yang lebih cepat.
  /// 
  /// PARAMETER:
  /// - db: Instance database yang baru dibuat
  /// - version: Versi database (tidak digunakan di sini, tapi diperlukan)
  /// 
  /// TABEL YANG DIBUAT:
  /// 1. users: Data user (id, username, email, password, phone, created_at)
  /// 2. products: Data produk (id, name, price, rating, image_url, category, created_at, updated_at)
  /// 3. orders: Data order (id, user_id, table_number, notes, total_price, payment_method, status, created_at)
  /// 4. order_items: Item dalam order (id, order_id, product_id, quantity, price)
  /// 5. promos: Data promo (id, title, discount, description, is_active, created_at)
  /// 
  /// INDEX:
  /// - idx_users_email: Index untuk kolom email (mempercepat query login)
  /// - idx_users_username: Index untuk kolom username (mempercepat query login)
  /// - idx_orders_user_id: Index untuk kolom user_id (mempercepat query order user)
  /// - idx_order_items_order_id: Index untuk kolom order_id (mempercepat query item order)
  /// 
  /// DATA DEFAULT:
  /// Setelah membuat tabel, akan menyisipkan data default:
  /// - User admin dan user regular
  /// - Beberapa produk default
  /// - Beberapa promo default
  Future<void> _createDB(Database db, int version) async {
    // ============================================
    // TABEL: users
    // ============================================
    // Menyimpan data user yang bisa login ke aplikasi
    // - id: Primary key, auto increment
    // - username: Unique, tidak boleh null (untuk login)
    // - email: Unique, tidak boleh null (untuk login)
    // - password: Tidak boleh null (untuk autentikasi)
    // - phone: Boleh null (opsional)
    // - created_at: Timestamp saat user dibuat
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT UNIQUE NOT NULL,
        email TEXT UNIQUE NOT NULL,
        password TEXT NOT NULL,
        phone TEXT,
        created_at TEXT NOT NULL
      )
    ''');

    // ============================================
    // TABEL: products
    // ============================================
    // Menyimpan data produk minuman yang dijual
    // - id: Primary key, auto increment
    // - name: Nama produk, tidak boleh null
    // - price: Harga produk (integer, dalam rupiah)
    // - rating: Rating produk (real/float, default 4.0)
    // - image_url: URL atau path file gambar (boleh null)
    // - category: Kategori produk (default 'all')
    //   Kategori: all, recommended, discount, special_discount, 
    //             weekend_special, student_discount, buy2get1
    // - created_at: Timestamp saat produk dibuat
    // - updated_at: Timestamp saat produk terakhir diupdate
    await db.execute('''
      CREATE TABLE products (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        price INTEGER NOT NULL,
        rating REAL DEFAULT 4.0,
        image_url TEXT,
        category TEXT DEFAULT 'all',
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    // ============================================
    // TABEL: orders
    // ============================================
    // Menyimpan data order/pesanan dari user
    // - id: Primary key, auto increment
    // - user_id: Foreign key ke users.id (user yang membuat order)
    // - table_number: Nomor meja (boleh null)
    // - notes: Catatan/pesan khusus dari user (boleh null)
    // - total_price: Total harga order (integer, dalam rupiah)
    // - payment_method: Metode pembayaran ('Pay on counter' atau 'Pay online')
    // - status: Status order ('pending' atau 'completed')
    //   - pending: Order menunggu approval admin (Pay on counter)
    //   - completed: Order sudah selesai (Pay online atau sudah di-approve)
    // - created_at: Timestamp saat order dibuat
    await db.execute('''
      CREATE TABLE orders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        table_number TEXT,
        notes TEXT,
        total_price INTEGER NOT NULL,
        payment_method TEXT,
        status TEXT DEFAULT 'pending',
        created_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users (id)
      )
    ''');

    // ============================================
    // TABEL: order_items
    // ============================================
    // Menyimpan item-item produk dalam satu order
    // Satu order bisa memiliki banyak item (one-to-many relationship)
    // - id: Primary key, auto increment
    // - order_id: Foreign key ke orders.id (order yang memiliki item ini)
    // - product_id: Foreign key ke products.id (produk yang dipesan)
    // - quantity: Jumlah produk yang dipesan
    // - price: Harga per item (disimpan untuk historical data, karena harga produk bisa berubah)
    await db.execute('''
      CREATE TABLE order_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_id INTEGER NOT NULL,
        product_id INTEGER NOT NULL,
        quantity INTEGER NOT NULL,
        price INTEGER NOT NULL,
        FOREIGN KEY (order_id) REFERENCES orders (id),
        FOREIGN KEY (product_id) REFERENCES products (id)
      )
    ''');

    // ============================================
    // TABEL: promos
    // ============================================
    // Menyimpan data promo dan diskon
    // - id: Primary key, auto increment
    // - title: Judul promo (contoh: 'Special Discount')
    // - discount: Besar diskon (contoh: '30%' atau 'FREE')
    // - description: Deskripsi promo
    // - is_active: Status aktif promo (1 = aktif, 0 = tidak aktif)
    // - created_at: Timestamp saat promo dibuat
    await db.execute('''
      CREATE TABLE promos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        discount TEXT NOT NULL,
        description TEXT NOT NULL,
        is_active INTEGER DEFAULT 1,
        created_at TEXT NOT NULL
      )
    ''');

    // ============================================
    // INDEX UNTUK PERFORMA
    // ============================================
    // Index mempercepat query dengan kolom tertentu
    // - idx_users_email: Mempercepat query login dengan email
    // - idx_users_username: Mempercepat query login dengan username
    // - idx_orders_user_id: Mempercepat query order berdasarkan user_id
    // - idx_order_items_order_id: Mempercepat query item berdasarkan order_id
    await db.execute('CREATE INDEX IF NOT EXISTS idx_users_email ON users(email)');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_users_username ON users(username)');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_orders_user_id ON orders(user_id)');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_order_items_order_id ON order_items(order_id)');

    // ============================================
    // INSERT DATA DEFAULT
    // ============================================
    // Menggunakan batch untuk performa yang lebih baik
    // Batch memungkinkan multiple insert dalam satu transaksi
    final batch = db.batch();
    _insertDefaultProductsBatch(batch); // Insert produk default
    _insertDefaultPromosBatch(batch); // Insert promo default
    _insertDefaultAdminBatch(batch); // Insert user default
    await batch.commit(noResult: true); // Commit semua insert sekaligus
  }

  /// Menyisipkan user default ke database menggunakan batch
  /// 
  /// Method ini dipanggil saat database pertama kali dibuat.
  /// Menyisipkan 2 user default:
  /// 1. Admin: username='admin', password='admin123'
  /// 2. User: username='user', password='user123'
  /// 
  /// PARAMETER:
  /// - batch: Batch object untuk multiple insert dalam satu transaksi
  /// 
  /// CATATAN:
  /// - conflictAlgorithm.ignore: Jika user sudah ada, diabaikan (tidak error)
  /// - Menggunakan batch untuk performa yang lebih baik
  void _insertDefaultAdminBatch(Batch batch) {
    final now = DateTime.now().toIso8601String();
    
    // Insert default admin user
    // User ini digunakan untuk login ke halaman admin
    batch.insert(
      'users', // Nama tabel
      {
        'username': 'admin', // Username untuk login
        'email': 'admin@kiosk.com', // Email untuk login
        'password': 'admin123', // Password untuk login
        'phone': '', // Nomor HP (kosong)
        'created_at': now, // Timestamp
      },
      conflictAlgorithm: ConflictAlgorithm.ignore, // Ignore jika sudah ada
    );
    
    // Insert default regular user for testing
    // User ini digunakan untuk testing sebagai user biasa
    batch.insert(
      'users', // Nama tabel
      {
        'username': 'user', // Username untuk login
        'email': 'user@kiosk.com', // Email untuk login
        'password': 'user123', // Password untuk login
        'phone': '081234567890', // Nomor HP contoh
        'created_at': now, // Timestamp
      },
      conflictAlgorithm: ConflictAlgorithm.ignore, // Ignore jika sudah ada
    );
  }

  /// Menyisipkan produk default ke database menggunakan batch
  /// 
  /// Method ini dipanggil saat database pertama kali dibuat.
  /// Menyisipkan beberapa produk minuman default untuk demo.
  /// 
  /// PARAMETER:
  /// - batch: Batch object untuk multiple insert dalam satu transaksi
  /// 
  /// PRODUK DEFAULT:
  /// 1. Dark Korawa - Rp 20.000 - Rating 4.5 - Category: recommended
  /// 2. Merseyside - Rp 15.000 - Rating 4.0 - Category: recommended
  /// 3. Savaya - Rp 15.000 - Rating 4.2 - Category: all
  /// 4. Taro - Rp 15.000 - Rating 4.3 - Category: recommended
  void _insertDefaultProductsBatch(Batch batch) {
    // Daftar produk default yang akan diinsert
    final products = [
      {'name': 'Dark Korawa', 'price': 20000, 'rating': 4.5, 'category': 'recommended'},
      {'name': 'Merseyside', 'price': 15000, 'rating': 4.0, 'category': 'recommended'},
      {'name': 'Savaya', 'price': 15000, 'rating': 4.2, 'category': 'all'},
      {'name': 'Taro', 'price': 15000, 'rating': 4.3, 'category': 'recommended'},
    ];

    final now = DateTime.now().toIso8601String();
    
    // Loop untuk insert setiap produk
    for (var product in products) {
      batch.insert(
        'products', // Nama tabel
        {
          'name': product['name'], // Nama produk
          'price': product['price'], // Harga (dalam rupiah)
          'rating': product['rating'], // Rating produk
          'category': product['category'], // Kategori produk
          'created_at': now, // Timestamp dibuat
          'updated_at': now, // Timestamp update (sama dengan created_at)
        },
      );
    }
  }

  /// Menyisipkan promo default ke database menggunakan batch
  /// 
  /// Method ini dipanggil saat database pertama kali dibuat.
  /// Menyisipkan beberapa promo default untuk demo.
  /// 
  /// PARAMETER:
  /// - batch: Batch object untuk multiple insert dalam satu transaksi
  /// 
  /// PROMO DEFAULT:
  /// 1. Special Discount - 30% OFF
  /// 2. Buy 2 Get 1 Free - FREE
  /// 3. Weekend Special - 25% OFF
  /// 4. Student Discount - 15% OFF
  void _insertDefaultPromosBatch(Batch batch) {
    // Daftar promo default yang akan diinsert
    final promos = [
      {
        'title': 'Special Discount',
        'discount': '30%',
        'description': 'Get up to 30% off on all drinks',
      },
      {
        'title': 'Buy 2 Get 1 Free',
        'discount': 'FREE',
        'description': 'Buy any 2 drinks and get 1 free',
      },
      {
        'title': 'Weekend Special',
        'discount': '25%',
        'description': 'Enjoy 25% discount every weekend',
      },
      {
        'title': 'Student Discount',
        'discount': '15%',
        'description': 'Show your student ID and get 15% off',
      },
    ];

    final now = DateTime.now().toIso8601String();
    
    // Loop untuk insert setiap promo
    for (var promo in promos) {
      batch.insert(
        'promos', // Nama tabel
        {
          'title': promo['title'], // Judul promo
          'discount': promo['discount'], // Besar diskon
          'description': promo['description'], // Deskripsi promo
          'is_active': 1, // Status aktif (1 = aktif)
          'created_at': now, // Timestamp
        },
      );
    }
  }

  /// Menangani migrasi database saat versi berubah
  /// 
  /// Method ini dipanggil otomatis saat versi database berubah.
  /// Digunakan untuk menambahkan kolom baru, mengubah struktur tabel, dll.
  /// 
  /// PARAMETER:
  /// - db: Instance database
  /// - oldVersion: Versi database sebelumnya
  /// - newVersion: Versi database baru
  /// 
  /// MIGRASI SAAT INI:
  /// - Versi 1 → 2: Menambahkan kolom 'category' ke tabel products
  /// 
  /// CONTOH PENGGUNAAN:
  /// Jika ingin menambahkan kolom baru di versi 3:
  /// ```dart
  /// if (oldVersion < 3) {
  ///   await db.execute('ALTER TABLE products ADD COLUMN new_column TEXT');
  /// }
  /// ```
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Migrasi dari versi 1 ke versi 2
    if (oldVersion < 2) {
      // Add category column to products table
      // Kolom ini digunakan untuk mengkategorikan produk (recommended, discount, dll)
      try {
        await db.execute('ALTER TABLE products ADD COLUMN category TEXT DEFAULT \'all\'');
        print('Database upgraded: Added category column');
      } catch (e) {
        // Column might already exist
        // Jika kolom sudah ada, tidak perlu error
        print('Upgrade note: $e');
      }
    }
    // Tambahkan migrasi versi selanjutnya di sini jika diperlukan
  }

  /// Menutup koneksi database
  /// 
  /// Method ini menutup koneksi database. Biasanya dipanggil saat
  /// aplikasi ditutup atau saat tidak lagi memerlukan database.
  /// 
  /// CONTOH PENGGUNAAN:
  /// ```dart
  /// await DatabaseHelper.instance.close();
  /// ```
  Future<void> close() async {
    final db = await instance.database;
    await db.close();
  }
}

