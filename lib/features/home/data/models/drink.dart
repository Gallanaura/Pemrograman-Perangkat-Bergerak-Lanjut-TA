/// File: lib/features/home/data/models/drink.dart
/// 
/// MODEL DATA PRODUK MINUMAN
/// ==========================
/// File ini mendefinisikan model data untuk produk minuman (Drink).
/// Model ini digunakan di seluruh aplikasi untuk merepresentasikan produk.
/// 
/// PROPERTI:
/// - id: ID produk di database (int?, opsional)
/// - name: Nama produk (String, wajib)
/// - price: Harga produk dalam rupiah (int, default 0)
/// - imageUrl: URL atau path file gambar (String?, opsional)
/// - rating: Rating produk (double, default 4.0)
/// - category: Kategori produk (String, default 'all')
///   Kategori yang tersedia:
///   - 'all': Semua produk
///   - 'recommended': Produk rekomendasi
///   - 'discount': Produk dengan diskon
///   - 'special_discount': Produk dengan diskon khusus
///   - 'weekend_special': Produk khusus akhir pekan
///   - 'student_discount': Produk diskon pelajar
///   - 'buy2get1': Produk beli 2 gratis 1
/// 
/// INPUT: Data dari database (Map<String, dynamic>) atau parameter constructor
/// OUTPUT: Object Drink yang digunakan di UI
/// 
/// PENGGUNAAN:
/// - Digunakan di ProductRepository.mapToDrinks() untuk konversi data database
/// - Digunakan di semua halaman yang menampilkan produk (HomePage, ShowMorePage, dll)
/// - Digunakan di CartItem untuk menyimpan produk dalam keranjang

/// Class Drink - Model data produk minuman
/// 
/// Menggunakan const constructor untuk performa yang lebih baik.
/// Semua properti adalah final (tidak bisa diubah).
class Drink {
  /// ID produk di database (opsional, null jika produk baru)
  final int? id;
  
  /// Nama produk (wajib)
  final String name;
  
  /// Harga produk dalam rupiah (default 0)
  final int price;
  
  /// URL atau path file gambar (opsional)
  /// Bisa berupa:
  /// - URL: 'https://example.com/image.jpg'
  /// - Path lokal: '/path/to/image.jpg'
  final String? imageUrl;
  
  /// Rating produk (default 4.0)
  /// Rentang: 0.0 - 5.0
  final double rating;
  
  /// Kategori produk (default 'all')
  /// Digunakan untuk mengelompokkan produk di halaman yang berbeda
  final String category;

  /// Constructor untuk membuat instance Drink
  /// 
  /// PARAMETER:
  /// - name: Nama produk (String, wajib, parameter posisional)
  /// - id: ID produk (int?, opsional, named parameter)
  /// - price: Harga produk (int, opsional, default 0)
  /// - imageUrl: URL/path gambar (String?, opsional)
  /// - rating: Rating produk (double, opsional, default 4.0)
  /// - category: Kategori produk (String, opsional, default 'all')
  /// 
  /// CONTOH PENGGUNAAN:
  /// ```dart
  /// final drink = Drink(
  ///   'Dark Korawa',
  ///   id: 1,
  ///   price: 20000,
  ///   rating: 4.5,
  ///   category: 'recommended',
  /// );
  /// ```
  const Drink(
    this.name, {
    this.id,
    this.price = 0,
    this.imageUrl,
    this.rating = 4.0,
    this.category = 'all',
  });
}

