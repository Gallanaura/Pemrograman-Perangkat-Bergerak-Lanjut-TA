/// File: lib/features/home/data/models/cart_item.dart
/// 
/// MODEL DATA ITEM DALAM KERANJANG
/// ================================
/// File ini mendefinisikan model data untuk item produk yang ada di keranjang.
/// Setiap CartItem merepresentasikan satu produk dengan jumlah tertentu.
/// 
/// PROPERTI:
/// - drink: Produk minuman (Drink) - final, tidak bisa diubah
/// - quantity: Jumlah item (int) - bisa diubah
/// - totalPrice: Total harga (getter) - price * quantity
/// 
/// METHOD:
/// - copyWith(): Membuat salinan dengan nilai yang diubah
/// 
/// INPUT: Drink dan quantity
/// OUTPUT: Object CartItem untuk dikelola di cart
/// 
/// PENGGUNAAN:
/// - Digunakan di semua halaman yang memiliki cart (HomePage, ShowMorePage, PromoDetailPage)
/// - Disimpan dalam List<CartItem> untuk mengelola keranjang belanja
/// - Digunakan saat checkout untuk membuat order

import 'package:kiosk/features/home/data/models/drink.dart';

/// Class CartItem - Model data item dalam keranjang
/// 
/// Mencakup produk (Drink) dan jumlahnya (quantity).
/// Memiliki getter totalPrice untuk menghitung total harga.
class CartItem {
  /// Produk minuman (final, tidak bisa diubah setelah dibuat)
  final Drink drink;
  
  /// Jumlah item (bisa diubah untuk menambah/mengurangi quantity)
  int quantity;

  /// Constructor untuk membuat instance CartItem
  /// 
  /// PARAMETER:
  /// - drink: Produk minuman (Drink, wajib)
  /// - quantity: Jumlah item (int, opsional, default 1)
  /// 
  /// CONTOH PENGGUNAAN:
  /// ```dart
  /// final cartItem = CartItem(
  ///   drink: drink,
  ///   quantity: 2,
  /// );
  /// ```
  CartItem({
    required this.drink,
    this.quantity = 1,
  });

  /// Getter untuk menghitung total harga
  /// 
  /// RETURN: int - Total harga (price * quantity)
  /// 
  /// CONTOH:
  /// - drink.price = 20000
  /// - quantity = 2
  /// - totalPrice = 40000
  int get totalPrice => drink.price * quantity;

  /// Membuat salinan CartItem dengan nilai yang diubah
  /// 
  /// Method ini berguna untuk memperbarui quantity tanpa mengubah drink.
  /// 
  /// PARAMETER:
  /// - drink: Produk baru (Drink?, opsional)
  /// - quantity: Jumlah baru (int?, opsional)
  /// 
  /// RETURN: CartItem - Salinan baru dengan nilai yang diubah
  /// 
  /// CONTOH PENGGUNAAN:
  /// ```dart
  /// // Menambah quantity
  /// final updatedItem = cartItem.copyWith(quantity: cartItem.quantity + 1);
  /// 
  /// // Mengurangi quantity
  /// final updatedItem = cartItem.copyWith(quantity: cartItem.quantity - 1);
  /// ```
  CartItem copyWith({
    Drink? drink,
    int? quantity,
  }) {
    return CartItem(
      drink: drink ?? this.drink, // Gunakan drink baru jika diberikan, jika tidak gunakan yang lama
      quantity: quantity ?? this.quantity, // Gunakan quantity baru jika diberikan, jika tidak gunakan yang lama
    );
  }
}

