/// File: lib/features/home/data/repositories/order_repository.dart
/// 
/// REPOSITORY UNTUK OPERASI ORDER/PESANAN
/// =======================================
/// File ini menangani semua operasi database terkait order:
/// membuat order, update status, mengambil data order, dan statistik penjualan.
/// 
/// FUNGSI UTAMA:
/// 1. createOrder(): Membuat order baru
/// 2. updateOrderStatus(): Mengupdate status order (pending -> completed)
/// 3. createOrderItems(): Menyimpan item-item dalam order
/// 4. getOrdersByUserId(): Mengambil semua order milik user tertentu
/// 5. getAllOrders(): Mengambil semua order (untuk admin)
/// 6. getOrderItems(): Mengambil item-item dari suatu order
/// 7. getWeeklySales(): Statistik penjualan mingguan
/// 8. getMonthlySales(): Statistik penjualan bulanan
/// 9. getTopProducts(): Produk terlaris
/// 
/// INPUT:
/// - createOrder: userId, totalPrice, tableNumber, notes, paymentMethod, status
/// - updateOrderStatus: orderId, status
/// - createOrderItems: orderId, items (List<Map>)
/// - getOrdersByUserId: userId
/// - getAllOrders: Tidak ada
/// - getOrderItems: orderId
/// 
/// OUTPUT:
/// - createOrder: int (ID order yang baru dibuat)
/// - updateOrderStatus: int (jumlah row yang diupdate)
/// - createOrderItems: void
/// - getOrdersByUserId: List<Map<String, dynamic>>
/// - getAllOrders: List<Map<String, dynamic>>
/// - getOrderItems: List<Map<String, dynamic>>
/// 
/// PENGGUNAAN:
/// - Payment page memanggil createOrder() dan createOrderItems() saat checkout
/// - Admin orders page memanggil getAllOrders() dan updateOrderStatus()
/// - Admin sales page memanggil getWeeklySales(), getMonthlySales(), getTopProducts()

import 'package:sqflite/sqflite.dart';
import 'package:kiosk/core/database/database_helper.dart';

/// Class OrderRepository - Repository untuk operasi order
/// 
/// Menggunakan DatabaseHelper untuk mengakses database.
/// Semua operasi database terkait order dilakukan di sini.
class OrderRepository {
  // Instance DatabaseHelper (singleton)
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  /// Membuat order baru di database
  /// 
  /// Method ini menyimpan data order ke tabel 'orders'.
  /// Setelah order dibuat, perlu memanggil createOrderItems() untuk menyimpan item-item.
  /// 
  /// PARAMETER:
  /// - userId: ID user yang membuat order (int, required)
  /// - totalPrice: Total harga order dalam rupiah (int, required)
  /// - tableNumber: Nomor meja (String?, optional)
  /// - notes: Catatan/pesan khusus dari user (String?, optional)
  /// - paymentMethod: Metode pembayaran ('Pay on counter' atau 'Pay online') (String?, optional)
  /// - status: Status order ('pending' atau 'completed') (String, default 'completed')
  /// 
  /// RETURN: Future<int> - ID order yang baru dibuat
  /// 
  /// CONTOH PENGGUNAAN:
  /// ```dart
  /// final orderId = await orderRepository.createOrder(
  ///   userId: 1,
  ///   totalPrice: 50000,
  ///   tableNumber: '5',
  ///   notes: 'Tidak pakai es',
  ///   paymentMethod: 'Pay on counter',
  ///   status: 'pending',
  /// );
  /// ```
  Future<int> createOrder({
    required int userId,
    required int totalPrice,
    String? tableNumber,
    String? notes,
    String? paymentMethod,
    String status = 'completed',
  }) async {
    final db = await _dbHelper.database;
    return await db.insert(
      'orders',
      {
        'user_id': userId,
        'table_number': tableNumber ?? '',
        'notes': notes ?? '',
        'total_price': totalPrice,
        'payment_method': paymentMethod ?? '',
        'status': status,
        'created_at': DateTime.now().toIso8601String(),
      },
    );
  }

  /// Mengupdate status order
  /// 
  /// Method ini mengubah status order, biasanya dari 'pending' ke 'completed'
  /// saat admin approve order.
  /// 
  /// PARAMETER:
  /// - orderId: ID order yang akan diupdate (int)
  /// - status: Status baru ('pending' atau 'completed') (String)
  /// 
  /// RETURN: Future<int> - Jumlah row yang diupdate
  /// 
  /// CONTOH PENGGUNAAN:
  /// ```dart
  /// await orderRepository.updateOrderStatus(1, 'completed');
  /// ```
  Future<int> updateOrderStatus(int orderId, String status) async {
    final db = await _dbHelper.database;
    return await db.update(
      'orders',
      {'status': status},
      where: 'id = ?',
      whereArgs: [orderId],
    );
  }

  /// Menyimpan item-item dalam order
  /// 
  /// Method ini menyimpan semua item produk yang ada dalam satu order.
  /// Menggunakan batch insert untuk performa yang lebih baik.
  /// 
  /// PARAMETER:
  /// - orderId: ID order yang memiliki item-item ini (int, required)
  /// - items: List item produk (List<Map<String, dynamic>>, required)
  ///   Setiap item harus memiliki:
  ///   - product_id: ID produk (int)
  ///   - quantity: Jumlah item (int)
  ///   - price: Harga per item (int)
  /// 
  /// RETURN: Future<void>
  /// 
  /// CONTOH PENGGUNAAN:
  /// ```dart
  /// await orderRepository.createOrderItems(
  ///   orderId: 1,
  ///   items: [
  ///     {'product_id': 1, 'quantity': 2, 'price': 20000},
  ///     {'product_id': 2, 'quantity': 1, 'price': 15000},
  ///   ],
  /// );
  /// ```
  Future<void> createOrderItems({
    required int orderId,
    required List<Map<String, dynamic>> items,
  }) async {
    final db = await _dbHelper.database;
    final batch = db.batch(); // Batch untuk multiple insert dalam satu transaksi

    // Loop untuk insert setiap item
    for (var item in items) {
      batch.insert(
        'order_items',
        {
          'order_id': orderId,
          'product_id': item['product_id'],
          'quantity': item['quantity'],
          'price': item['price'],
        },
      );
    }

    // Commit semua insert sekaligus
    await batch.commit(noResult: true);
  }

  /// Mengambil semua order milik user tertentu
  /// 
  /// Method ini mengambil semua order yang dibuat oleh user tertentu,
  /// diurutkan dari yang terbaru (DESC).
  /// 
  /// PARAMETER:
  /// - userId: ID user yang order-nya ingin diambil (int)
  /// 
  /// RETURN: Future<List<Map<String, dynamic>>> - List order user
  /// 
  /// CONTOH PENGGUNAAN:
  /// ```dart
  /// final orders = await orderRepository.getOrdersByUserId(1);
  /// ```
  Future<List<Map<String, dynamic>>> getOrdersByUserId(int userId) async {
    final db = await _dbHelper.database;
    return await db.query(
      'orders',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'created_at DESC', // Terbaru di atas
    );
  }

  /// Mengambil semua order (untuk admin)
  /// 
  /// Method ini mengambil semua order dari semua user,
  /// diurutkan dari yang terbaru (DESC).
  /// 
  /// RETURN: Future<List<Map<String, dynamic>>> - List semua order
  /// 
  /// CONTOH PENGGUNAAN:
  /// ```dart
  /// final allOrders = await orderRepository.getAllOrders();
  /// ```
  Future<List<Map<String, dynamic>>> getAllOrders() async {
    final db = await _dbHelper.database;
    return await db.query(
      'orders',
      orderBy: 'created_at DESC', // Terbaru di atas
    );
  }

  /// Mengambil item-item dari suatu order
  /// 
  /// Method ini mengambil semua item produk yang ada dalam satu order.
  /// 
  /// PARAMETER:
  /// - orderId: ID order yang item-nya ingin diambil (int)
  /// 
  /// RETURN: Future<List<Map<String, dynamic>>> - List item order
  /// 
  /// CONTOH PENGGUNAAN:
  /// ```dart
  /// final items = await orderRepository.getOrderItems(1);
  /// ```
  Future<List<Map<String, dynamic>>> getOrderItems(int orderId) async {
    final db = await _dbHelper.database;
    return await db.query(
      'order_items',
      where: 'order_id = ?',
      whereArgs: [orderId],
    );
  }

  /// Mengambil statistik penjualan mingguan
  /// 
  /// Method ini menghitung total penjualan dan jumlah order
  /// dalam 7 hari terakhir (hanya order dengan status 'completed').
  /// 
  /// RETURN: Future<Map<String, dynamic>> - Statistik penjualan
  ///   - total_sales: Total penjualan dalam rupiah (int?)
  ///   - total_orders: Jumlah order (int)
  /// 
  /// CONTOH PENGGUNAAN:
  /// ```dart
  /// final weeklySales = await orderRepository.getWeeklySales();
  /// print('Total sales: ${weeklySales['total_sales']}');
  /// print('Total orders: ${weeklySales['total_orders']}');
  /// ```
  Future<Map<String, dynamic>> getWeeklySales() async {
    final db = await _dbHelper.database;
    final now = DateTime.now();
    final weekAgo = now.subtract(const Duration(days: 7)); // 7 hari yang lalu

    // Query untuk menghitung total penjualan dan jumlah order
    final result = await db.rawQuery('''
      SELECT 
        SUM(total_price) as total_sales,
        COUNT(*) as total_orders
      FROM orders
      WHERE created_at >= ? AND status = 'completed'
    ''', [weekAgo.toIso8601String()]);

    return result.first;
  }

  /// Mengambil statistik penjualan bulanan
  /// 
  /// Method ini menghitung total penjualan dan jumlah order
  /// dalam 30 hari terakhir (hanya order dengan status 'completed').
  /// 
  /// RETURN: Future<Map<String, dynamic>> - Statistik penjualan
  ///   - total_sales: Total penjualan dalam rupiah (int?)
  ///   - total_orders: Jumlah order (int)
  /// 
  /// CONTOH PENGGUNAAN:
  /// ```dart
  /// final monthlySales = await orderRepository.getMonthlySales();
  /// print('Total sales: ${monthlySales['total_sales']}');
  /// print('Total orders: ${monthlySales['total_orders']}');
  /// ```
  Future<Map<String, dynamic>> getMonthlySales() async {
    final db = await _dbHelper.database;
    final now = DateTime.now();
    final monthAgo = now.subtract(const Duration(days: 30)); // 30 hari yang lalu

    // Query untuk menghitung total penjualan dan jumlah order
    final result = await db.rawQuery('''
      SELECT 
        SUM(total_price) as total_sales,
        COUNT(*) as total_orders
      FROM orders
      WHERE created_at >= ? AND status = 'completed'
    ''', [monthAgo.toIso8601String()]);

    return result.first;
  }

  /// Mengambil produk terlaris
  /// 
  /// Method ini mengambil produk yang paling banyak terjual,
  /// diurutkan berdasarkan total quantity yang terjual.
  /// 
  /// PARAMETER:
  /// - limit: Jumlah produk yang ingin diambil (int, default 10)
  /// 
  /// RETURN: Future<List<Map<String, dynamic>>> - List produk terlaris
  ///   Setiap Map berisi:
  ///   - id: ID produk
  ///   - name: Nama produk
  ///   - total_quantity: Total jumlah yang terjual
  ///   - total_revenue: Total pendapatan dari produk ini
  /// 
  /// CONTOH PENGGUNAAN:
  /// ```dart
  /// final topProducts = await orderRepository.getTopProducts(limit: 5);
  /// ```
  Future<List<Map<String, dynamic>>> getTopProducts({int limit = 10}) async {
    final db = await _dbHelper.database;
    // Query dengan JOIN untuk mendapatkan data produk
    // GROUP BY untuk mengelompokkan per produk
    // ORDER BY total_quantity DESC untuk urutkan dari yang paling banyak
    return await db.rawQuery('''
      SELECT 
        p.id,
        p.name,
        SUM(oi.quantity) as total_quantity,
        SUM(oi.price * oi.quantity) as total_revenue
      FROM order_items oi
      JOIN products p ON oi.product_id = p.id
      JOIN orders o ON oi.order_id = o.id
      WHERE o.status = 'completed'
      GROUP BY p.id, p.name
      ORDER BY total_quantity DESC
      LIMIT ?
    ''', [limit]);
  }
}

