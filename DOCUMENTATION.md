# Dokumentasi Lengkap Aplikasi Kiosk

## Daftar Isi
1. [Struktur Project](#struktur-project)
2. [File Utama](#file-utama)
3. [Core Components](#core-components)
4. [Features](#features)
5. [Database Schema](#database-schema)

---

## Struktur Project

```
lib/
├── main.dart                    # Entry point aplikasi
├── app.dart                     # Root widget aplikasi
├── core/                        # Komponen inti aplikasi
│   ├── database/               # Manajemen database
│   ├── services/               # Services (image storage)
│   ├── theme/                  # Tema dan styling
│   └── utils/                  # Utility functions
└── features/                    # Fitur-fitur aplikasi
    ├── admin/                  # Fitur admin
    ├── auth/                   # Autentikasi (login/signup)
    └── home/                   # Fitur user (home, cart, order)
```

---

## File Utama

### 1. `lib/main.dart`
**Fungsi:** Entry point aplikasi Flutter yang pertama kali dijalankan.

**Penjelasan:**
- File ini adalah titik masuk utama aplikasi
- Menginisialisasi Flutter binding sebelum menjalankan aplikasi
- Mengatur DevicePreview untuk development (preview di berbagai device)
- Menjalankan aplikasi dengan widget `CokoApp`
- Mengatur kondisi untuk platform web (database initialization)

**Input:** Tidak ada input dari user
**Output:** Menjalankan aplikasi Flutter

---

### 2. `lib/app.dart`
**Fungsi:** Root widget aplikasi yang mengatur tema dan routing awal.

**Penjelasan:**
- Mengatur MaterialApp sebagai root widget
- Mengonfigurasi tema aplikasi (AppTheme.light)
- Mengatur DevicePreview untuk development
- Menentukan halaman awal (LoginPage)
- Mengatur locale dan builder untuk DevicePreview

**Input:** Tidak ada input dari user
**Output:** MaterialApp dengan tema dan routing yang dikonfigurasi

---

## Core Components

### 3. `lib/core/database/database_helper.dart`
**Fungsi:** Singleton class untuk mengelola database SQLite aplikasi.

**Penjelasan:**
File ini adalah inti dari sistem database aplikasi. Menggunakan pattern Singleton untuk memastikan hanya ada satu instance database.

**Fungsi-fungsi utama:**
- `database` (getter): Mengembalikan instance database, membuat jika belum ada
- `_initDB()`: Menginisialisasi database dengan path yang sesuai platform
- `_createDB()`: Membuat semua tabel database (users, products, orders, order_items, promos)
- `_ensureDefaultUsers()`: Memastikan user default (admin dan user) selalu ada
- `_onUpgrade()`: Menangani migrasi database saat versi berubah
- `_insertDefaultProductsBatch()`: Menyisipkan produk default saat pertama kali dibuat
- `_insertDefaultPromosBatch()`: Menyisipkan promo default
- `_insertDefaultAdminBatch()`: Menyisipkan user default

**Tabel Database:**
1. **users**: Menyimpan data user (id, username, email, password, phone, created_at)
2. **products**: Menyimpan data produk (id, name, price, rating, image_url, category, created_at, updated_at)
3. **orders**: Menyimpan data order (id, user_id, table_number, notes, total_price, payment_method, status, created_at)
4. **order_items**: Menyimpan item-item dalam order (id, order_id, product_id, quantity, price)
5. **promos**: Menyimpan data promo (id, title, discount, description, is_active, created_at)

**Input:** Tidak ada input langsung dari user, dipanggil oleh repository
**Output:** Instance database SQLite yang siap digunakan

---

### 4. `lib/core/theme/app_theme.dart`
**Fungsi:** Mengatur tema dan warna aplikasi secara global.

**Penjelasan:**
File ini mendefinisikan warna brand dan tema aplikasi yang digunakan di seluruh aplikasi.

**Komponen:**
- `AppColors`: Class yang berisi warna-warna brand aplikasi
  - `brandBrown`: Warna utama aplikasi (#B27452)
  - `pageBackground`: Warna background halaman (#F7F3EE)
  - `textColor`: Warna teks utama (#4A3426)
- `AppTheme`: Class yang mengatur tema Material Design
  - `light`: Tema terang dengan warna-warna yang sudah didefinisikan

**Input:** Tidak ada input
**Output:** ThemeData yang digunakan oleh MaterialApp

---

### 5. `lib/core/utils/user_preferences.dart`
**Fungsi:** Mengelola penyimpanan data user session menggunakan SharedPreferences.

**Penjelasan:**
File ini menggunakan SharedPreferences untuk menyimpan data user yang sedang login secara lokal di device.

**Fungsi-fungsi:**
- `saveUser(userId, username)`: Menyimpan ID dan username user yang login
- `getUserId()`: Mengambil ID user yang sedang login
- `getUsername()`: Mengambil username user yang sedang login
- `clearUser()`: Menghapus data user (untuk logout)

**Input:** 
- `saveUser`: userId (int), username (String)
- `getUserId`: Tidak ada
- `getUsername`: Tidak ada
- `clearUser`: Tidak ada

**Output:**
- `saveUser`: void (menyimpan ke SharedPreferences)
- `getUserId`: int? (ID user atau null jika belum login)
- `getUsername`: String? (username atau null jika belum login)
- `clearUser`: void (menghapus data dari SharedPreferences)

**Gunakan:** Untuk menyimpan session user setelah login, dan mengambil data user di halaman lain

---

### 6. `lib/core/services/image_storage_service.dart`
**Fungsi:** Mengelola penyimpanan gambar produk yang di-upload oleh admin.

**Penjelasan:**
File ini menangani penyimpanan file gambar produk ke storage lokal device. Menggunakan path_provider untuk mendapatkan direktori aplikasi.

**Fungsi-fungsi:**
- `_getProductImagesDirectory()`: Mendapatkan direktori untuk menyimpan gambar produk
- `saveProductImage(imageFile, productName)`: Menyimpan file gambar dengan nama berdasarkan nama produk
- `deleteProductImage(imagePath)`: Menghapus file gambar dari storage
- `isLocalPath(imagePath)`: Mengecek apakah path adalah file lokal (bukan URL)

**Input:**
- `saveProductImage`: imageFile (File), productName (String)
- `deleteProductImage`: imagePath (String)
- `isLocalPath`: imagePath (String?)

**Output:**
- `saveProductImage`: String (path file yang disimpan)
- `deleteProductImage`: bool (true jika berhasil dihapus)
- `isLocalPath`: bool (true jika path lokal, false jika URL)

**Gunakan:** 
- Saat admin upload gambar produk, gambar disimpan ke folder `product_images` di direktori aplikasi
- Path file disimpan di database (kolom image_url)
- Saat produk dihapus, file gambar juga dihapus

---

## Features

### Authentication (Auth)

#### 7. `lib/features/auth/data/repositories/auth_repository.dart`
**Fungsi:** Repository untuk operasi autentikasi dan manajemen user.

**Penjelasan:**
File ini menangani semua operasi database terkait user: login, signup, mendapatkan data user, dan update profil.

**Fungsi-fungsi:**
- `login(emailOrUsername, password)`: Melakukan autentikasi user
  - Mencari user berdasarkan email atau username
  - Memverifikasi password
  - Mengembalikan data user jika berhasil
- `signUp(username, email, password, phone)`: Mendaftarkan user baru
  - Menyimpan data user baru ke database
  - Mengembalikan true jika berhasil
- `getUserById(userId)`: Mengambil data user berdasarkan ID
- `updateUser(userId, username, email, phone)`: Memperbarui data user
  - Dapat update username, email, atau phone secara terpisah
  - Mengembalikan true jika berhasil

**Input:**
- `login`: emailOrUsername (String), password (String)
- `signUp`: username (String), email (String), password (String), phone (String?)
- `getUserById`: userId (int)
- `updateUser`: userId (int), username (String?), email (String?), phone (String?)

**Output:**
- `login`: Map<String, dynamic>? (data user atau null jika gagal)
- `signUp`: bool (true jika berhasil)
- `getUserById`: Map<String, dynamic>? (data user atau null)
- `updateUser`: bool (true jika berhasil)

**Gunakan:**
- Login page memanggil `login()` untuk autentikasi
- Sign up page memanggil `signUp()` untuk registrasi
- Profile page memanggil `getUserById()` dan `updateUser()` untuk edit profil

---

#### 8. `lib/features/auth/presentation/pages/login_page.dart`
**Fungsi:** Halaman login untuk autentikasi user.

**Penjelasan:**
Halaman ini menampilkan form login dengan field email/username dan password. Setelah login berhasil, user diarahkan ke halaman home.

**Input dari User:**
- Email atau Username (TextField)
- Password (TextField dengan obscureText)

**Proses:**
1. User memasukkan email/username dan password
2. Klik tombol "Login"
3. Memanggil `AuthRepository.login()`
4. Jika berhasil, menyimpan user ID dan username ke UserPreferences
5. Navigate ke HomePage atau AdminPage (jika username = "admin")

**Output:** Navigate ke halaman home atau admin

---

#### 9. `lib/features/auth/presentation/pages/sign_up_page.dart`
**Fungsi:** Halaman registrasi untuk membuat akun baru.

**Penjelasan:**
Halaman ini menampilkan form registrasi dengan field username, email, password, dan nomor HP.

**Input dari User:**
- Username (TextField)
- Email (TextField dengan keyboardType emailAddress)
- Password (TextField dengan obscureText)
- Nomor HP (TextField dengan keyboardType phone, optional)

**Proses:**
1. User mengisi form registrasi
2. Klik tombol "Sign Up"
3. Memanggil `AuthRepository.signUp()`
4. Jika berhasil, kembali ke login page
5. Jika gagal (email/username sudah ada), tampilkan error

**Output:** Navigate kembali ke login page jika berhasil

---

### Home Features

#### 10. `lib/features/home/data/models/drink.dart`
**Fungsi:** Model data untuk produk minuman.

**Penjelasan:**
Class ini merepresentasikan data produk minuman dengan semua atributnya.

**Properties:**
- `id`: ID produk di database (int?)
- `name`: Nama produk (String)
- `price`: Harga produk (int)
- `imageUrl`: URL atau path file gambar (String?)
- `rating`: Rating produk (double, default 4.0)
- `category`: Kategori produk (String, default 'all')

**Input:** Data dari database (Map<String, dynamic>)
**Output:** Object Drink yang digunakan di UI

---

#### 11. `lib/features/home/data/models/cart_item.dart`
**Fungsi:** Model data untuk item dalam keranjang belanja.

**Penjelasan:**
Class ini merepresentasikan item produk yang ada di keranjang dengan jumlahnya.

**Properties:**
- `drink`: Produk minuman (Drink)
- `quantity`: Jumlah item (int)
- `totalPrice`: Total harga (getter, price * quantity)

**Methods:**
- `copyWith()`: Membuat copy dengan nilai yang diubah

**Input:** Drink dan quantity
**Output:** Object CartItem untuk dikelola di cart

---

#### 12. `lib/features/home/data/repositories/product_repository.dart`
**Fungsi:** Repository untuk operasi CRUD produk.

**Penjelasan:**
File ini menangani semua operasi database terkait produk: mengambil, menambah, mengupdate, dan menghapus produk.

**Fungsi-fungsi:**
- `getAllProducts()`: Mengambil semua produk dari database
- `getProductsByCategory(category)`: Mengambil produk berdasarkan kategori
  - Menggunakan query dengan WHERE category = ?
  - Case-insensitive dengan LOWER() dan TRIM()
- `getProductById(id)`: Mengambil satu produk berdasarkan ID
- `insertProduct(name, price, rating, imageUrl, category)`: Menambahkan produk baru
- `updateProduct(id, name, price, rating, imageUrl, category)`: Memperbarui produk
- `deleteProduct(id)`: Menghapus produk
- `mapToDrinks(maps)`: Mengkonversi List<Map> dari database ke List<Drink>

**Input:**
- `getAllProducts`: Tidak ada
- `getProductsByCategory`: category (String)
- `getProductById`: id (int)
- `insertProduct`: name, price, rating, imageUrl, category
- `updateProduct`: id, dan field-field yang ingin diupdate (optional)
- `deleteProduct`: id (int)

**Output:**
- `getAllProducts`: List<Map<String, dynamic>>
- `getProductsByCategory`: List<Map<String, dynamic>>
- `getProductById`: Map<String, dynamic>?
- `insertProduct`: int (ID produk yang baru dibuat)
- `updateProduct`: int (jumlah row yang diupdate)
- `deleteProduct`: int (jumlah row yang dihapus)
- `mapToDrinks`: List<Drink>

**Gunakan:**
- Home page memanggil `getAllProducts()` dan `getProductsByCategory()` untuk menampilkan produk
- Admin page memanggil semua fungsi untuk CRUD produk

---

#### 13. `lib/features/home/data/repositories/order_repository.dart`
**Fungsi:** Repository untuk operasi order/pesanan.

**Penjelasan:**
File ini menangani semua operasi database terkait order: membuat order, update status, dan mengambil data order.

**Fungsi-fungsi:**
- `createOrder(userId, totalPrice, tableNumber, notes, paymentMethod, status)`: Membuat order baru
- `updateOrderStatus(orderId, status)`: Mengupdate status order (pending -> completed)
- `createOrderItems(orderId, items)`: Menyimpan item-item dalam order
- `getOrdersByUserId(userId)`: Mengambil semua order milik user tertentu
- `getAllOrders()`: Mengambil semua order (untuk admin)
- `getOrderItems(orderId)`: Mengambil item-item dari suatu order

**Input:**
- `createOrder`: userId, totalPrice, tableNumber, notes, paymentMethod, status
- `updateOrderStatus`: orderId (int), status (String)
- `createOrderItems`: orderId (int), items (List<Map>)
- `getOrdersByUserId`: userId (int)
- `getAllOrders`: Tidak ada
- `getOrderItems`: orderId (int)

**Output:**
- `createOrder`: int (ID order yang baru dibuat)
- `updateOrderStatus`: int (jumlah row yang diupdate)
- `createOrderItems`: void
- `getOrdersByUserId`: List<Map<String, dynamic>>
- `getAllOrders`: List<Map<String, dynamic>>
- `getOrderItems`: List<Map<String, dynamic>>

**Gunakan:**
- Payment page memanggil `createOrder()` dan `createOrderItems()` saat checkout
- Admin orders page memanggil `getAllOrders()` dan `updateOrderStatus()`

---

#### 14. `lib/features/home/presentation/pages/home_page.dart`
**Fungsi:** Halaman beranda utama untuk user.

**Penjelasan:**
Halaman ini menampilkan produk-produk yang dikategorikan: Recommended di atas dan Categories di bawah. Setiap section bisa di-scroll horizontal dengan tombol navigasi.

**Komponen:**
- HomeHeader: Header dengan nama aplikasi dan tombol profile
- HomeSearchField: Field pencarian (belum diimplementasi)
- PromoCard: Card promo yang bisa diklik untuk melihat promo
- SectionHeader: Header untuk section Recommended dan Categories dengan tombol scroll
- HorizontalDrinkList: List produk horizontal yang bisa di-scroll

**Input dari User:**
- Klik tombol scroll < atau > untuk scroll horizontal
- Klik PromoCard untuk melihat halaman promo
- Klik tombol "Show more" untuk melihat semua produk

**Proses:**
1. `_loadProducts()`: Memuat semua produk dan produk recommended
2. Filter recommended dari categories untuk menghindari duplikasi
3. Menampilkan produk dalam horizontal list dengan scroll controller

**Output:** Menampilkan produk dan navigasi ke halaman lain

---

#### 15. `lib/features/home/presentation/pages/show_more_page.dart`
**Fungsi:** Halaman untuk menampilkan semua produk dengan search dan cart.

**Penjelasan:**
Halaman ini menampilkan semua produk dalam grid layout dengan fitur search, cart, dan checkout.

**Komponen:**
- Search field: Untuk mencari produk berdasarkan nama
- Recommended section: Menampilkan produk recommended (jika ada)
- All Products section: Menampilkan semua produk dalam grid
- Cart summary bar: Menampilkan jumlah item dan total harga di bagian bawah
- Cart modal: Modal untuk melihat detail cart dan checkout

**Input dari User:**
- Text di search field untuk filter produk
- Klik tombol add to cart pada produk
- Klik "View Cart" untuk melihat cart modal
- Edit quantity di cart modal
- Input nomor meja dan catatan di cart modal
- Klik "Continue to Payment" untuk checkout

**Proses:**
1. `_loadProducts()`: Memuat semua produk dan produk recommended
2. `_filterDrinks()`: Filter produk berdasarkan search query
3. `_addToCart()`: Menambahkan produk ke cart
4. `_showCartModal()`: Menampilkan modal cart dengan form nomor meja dan catatan
5. Navigate ke PaymentPage saat checkout

**Output:** Navigate ke PaymentPage dengan cart items

---

#### 16. `lib/features/home/presentation/pages/promo_page.dart`
**Fungsi:** Halaman yang menampilkan daftar semua promo dan diskon.

**Penjelasan:**
Halaman ini menampilkan card-card promo yang bisa diklik untuk melihat detail produk dengan promo tersebut.

**Input dari User:**
- Klik card promo untuk melihat detail promo

**Output:** Navigate ke PromoDetailPage dengan data promo

---

#### 17. `lib/features/home/presentation/pages/promo_detail_page.dart`
**Fungsi:** Halaman detail promo yang menampilkan produk dengan kategori sesuai promo.

**Penjelasan:**
Halaman ini menampilkan produk yang sesuai dengan kategori promo yang dipilih. Misalnya promo "Special Discount" hanya menampilkan produk dengan kategori "special_discount".

**Komponen:**
- Promo banner: Header dengan gradient dan icon promo
- Search field: Untuk mencari produk
- Products grid: Grid produk yang sesuai kategori promo
- Cart summary bar: Menampilkan cart di bagian bawah
- Cart modal: Modal untuk cart dan checkout

**Input dari User:**
- Text di search field
- Klik add to cart
- Edit cart di modal
- Input nomor meja dan catatan
- Checkout

**Proses:**
1. `_getCategoryFromPromoTitle()`: Memetakan promo title ke kategori database
2. `_loadProducts()`: Memuat produk berdasarkan kategori promo
3. Filter dan tampilkan produk

**Output:** Navigate ke PaymentPage saat checkout

---

#### 18. `lib/features/home/presentation/pages/payment_page.dart`
**Fungsi:** Halaman untuk memilih metode pembayaran dan menyelesaikan order.

**Penjelasan:**
Halaman ini menerima cart items, total price, table number, dan notes dari halaman sebelumnya. User memilih metode pembayaran (Pay on counter atau Pay online).

**Input dari User:**
- Pilih metode pembayaran (Pay on counter / Pay online)

**Proses:**
1. User memilih metode pembayaran
2. Jika "Pay on counter":
   - Order dibuat dengan status 'pending'
   - Navigate ke PaymentProcessPage
3. Jika "Pay online":
   - Order dibuat dengan status 'completed'
   - Navigate ke HomePage

**Output:** 
- Navigate ke PaymentProcessPage (Pay on counter)
- Navigate ke HomePage (Pay online)

---

#### 19. `lib/features/home/presentation/pages/payment_process_page.dart`
**Fungsi:** Halaman proses pembayaran untuk "Pay on counter" dengan countdown timer.

**Penjelasan:**
Halaman ini menampilkan informasi order yang menunggu approval admin. Ada countdown 10 detik sebelum otomatis kembali ke home.

**Input dari User:**
- Klik tombol "OK" untuk kembali ke home

**Proses:**
1. Menampilkan informasi order (nama, meja, order ID, total)
2. Countdown timer 10 detik
3. Otomatis kembali ke home setelah 10 detik atau saat klik OK

**Output:** Navigate kembali ke HomePage

---

#### 20. `lib/features/home/presentation/pages/profile_page.dart`
**Fungsi:** Halaman profil user untuk melihat dan mengedit data profil.

**Penjelasan:**
Halaman ini menampilkan data user (nama, email, nomor HP) dengan tombol edit untuk setiap field. Juga ada tombol logout.

**Input dari User:**
- Klik icon edit pada field untuk mengedit
- Input data baru di dialog edit
- Klik "Simpan" untuk menyimpan perubahan
- Klik "Logout" untuk keluar

**Proses:**
1. `_loadUserData()`: Memuat data user dari database
2. `_showEditDialog()`: Menampilkan dialog edit dengan TextField
3. `AuthRepository.updateUser()`: Memperbarui data di database
4. Reload data setelah update

**Output:** 
- Data profil terupdate
- Navigate ke LoginPage saat logout

---

### Admin Features

#### 21. `lib/features/admin/presentation/pages/admin_page.dart`
**Fungsi:** Halaman utama admin dengan tab untuk Products, Orders, dan Sales.

**Penjelasan:**
Halaman ini menggunakan TabBar untuk menampilkan tiga halaman admin: Products, Orders, dan Sales.

**Input dari User:**
- Klik tab untuk berpindah halaman
- Klik logo/logout untuk logout

**Output:** Menampilkan halaman admin sesuai tab yang dipilih

---

#### 22. `lib/features/admin/presentation/pages/admin_products_page.dart`
**Fungsi:** Halaman admin untuk mengelola produk (CRUD).

**Penjelasan:**
Halaman ini menampilkan daftar produk dan memungkinkan admin untuk menambah, mengedit, dan menghapus produk.

**Fitur:**
- Add Product: Dialog untuk menambah produk baru
  - Input: Nama, Harga, Rating, Upload Foto (Gallery/Camera), URL Gambar (opsional), Kategori
- Edit Product: Dialog untuk mengedit produk
  - Input: Semua field yang sama dengan Add Product
- Delete Product: Konfirmasi dialog untuk menghapus produk

**Input dari User:**
- Klik "Add Product" untuk menambah produk
- Klik icon edit untuk mengedit produk
- Klik icon delete untuk menghapus produk
- Upload foto dari gallery atau camera
- Input URL gambar (alternatif)
- Pilih kategori dari dropdown

**Proses:**
1. Upload foto: Menggunakan ImagePicker untuk memilih foto
2. Simpan foto: Menggunakan ImageStorageService untuk menyimpan ke storage lokal
3. Simpan ke database: Memanggil ProductRepository.insertProduct() atau updateProduct()
4. Hapus foto: Saat produk dihapus, file gambar juga dihapus

**Output:** 
- Produk baru ditambahkan
- Produk diupdate
- Produk dihapus (termasuk file gambar)

---

#### 23. `lib/features/admin/presentation/pages/admin_orders_page.dart`
**Fungsi:** Halaman admin untuk melihat dan mengelola order.

**Penjelasan:**
Halaman ini menampilkan daftar semua order dengan informasi lengkap. Admin bisa melihat detail order dan approve order yang pending.

**Fitur:**
- List semua order dengan status, meja, payment method
- Detail order: Modal dengan informasi lengkap order
- Approve order: Tombol untuk mengubah status dari 'pending' ke 'completed'

**Input dari User:**
- Klik order untuk melihat detail
- Klik "Approve Order" untuk approve order pending

**Proses:**
1. `_loadOrders()`: Memuat semua order dari database
2. `_showOrderDetails()`: Menampilkan modal dengan detail order
3. `OrderRepository.updateOrderStatus()`: Mengupdate status order

**Output:** Status order berubah dari pending ke completed

---

#### 24. `lib/features/admin/presentation/pages/admin_sales_page.dart`
**Fungsi:** Halaman admin untuk melihat statistik penjualan.

**Penjelasan:**
Halaman ini menampilkan ringkasan penjualan seperti total pendapatan, jumlah order, dll.

**Input:** Tidak ada input dari user
**Output:** Menampilkan statistik penjualan

---

### Widgets

#### 25. `lib/features/home/presentation/widgets/drink_list.dart`
**Fungsi:** Widget untuk menampilkan list produk dalam berbagai format.

**Penjelasan:**
File ini berisi widget-widget untuk menampilkan produk:
- `HorizontalDrinkList`: List horizontal yang bisa di-scroll
- `GridDrinkList`: Grid layout untuk produk
- `DrinkCard`: Card individual untuk satu produk

**Input:**
- `drinks`: List produk yang akan ditampilkan
- `scrollController`: Controller untuk scroll horizontal
- `onAddToCart`: Callback saat user klik add to cart

**Output:** Widget yang menampilkan produk

---

#### 26. `lib/features/home/presentation/widgets/section_header.dart`
**Fungsi:** Widget header untuk section dengan tombol navigasi.

**Penjelasan:**
Widget ini menampilkan judul section dengan tombol < dan > untuk navigasi scroll.

**Input:**
- `title`: Judul section
- `onNext`: Callback untuk tombol >
- `onPrevious`: Callback untuk tombol <

**Output:** Widget header dengan tombol navigasi

---

## Database Schema

### Tabel: users
- `id`: INTEGER PRIMARY KEY AUTOINCREMENT
- `username`: TEXT UNIQUE NOT NULL
- `email`: TEXT UNIQUE NOT NULL
- `password`: TEXT NOT NULL
- `phone`: TEXT
- `created_at`: TEXT NOT NULL

### Tabel: products
- `id`: INTEGER PRIMARY KEY AUTOINCREMENT
- `name`: TEXT NOT NULL
- `price`: INTEGER NOT NULL
- `rating`: REAL DEFAULT 4.0
- `image_url`: TEXT (URL atau path file lokal)
- `category`: TEXT DEFAULT 'all' (all, recommended, discount, special_discount, weekend_special, student_discount, buy2get1)
- `created_at`: TEXT NOT NULL
- `updated_at`: TEXT NOT NULL

### Tabel: orders
- `id`: INTEGER PRIMARY KEY AUTOINCREMENT
- `user_id`: INTEGER NOT NULL (Foreign Key ke users.id)
- `table_number`: TEXT
- `notes`: TEXT
- `total_price`: INTEGER NOT NULL
- `payment_method`: TEXT (Pay on counter / Pay online)
- `status`: TEXT DEFAULT 'pending' (pending / completed)
- `created_at`: TEXT NOT NULL

### Tabel: order_items
- `id`: INTEGER PRIMARY KEY AUTOINCREMENT
- `order_id`: INTEGER NOT NULL (Foreign Key ke orders.id)
- `product_id`: INTEGER NOT NULL (Foreign Key ke products.id)
- `quantity`: INTEGER NOT NULL
- `price`: INTEGER NOT NULL

### Tabel: promos
- `id`: INTEGER PRIMARY KEY AUTOINCREMENT
- `title`: TEXT NOT NULL
- `discount`: TEXT NOT NULL
- `description`: TEXT NOT NULL
- `is_active`: INTEGER DEFAULT 1
- `created_at`: TEXT NOT NULL

---

## Alur Data

### 1. Login Flow
```
User Input (email/username, password)
  ↓
LoginPage → AuthRepository.login()
  ↓
Database Query (users table)
  ↓
UserPreferences.saveUser() (simpan session)
  ↓
Navigate ke HomePage atau AdminPage
```

### 2. Add Product Flow (Admin)
```
Admin klik "Add Product"
  ↓
Dialog muncul dengan form
  ↓
Admin upload foto (ImagePicker)
  ↓
ImageStorageService.saveProductImage() (simpan ke storage lokal)
  ↓
ProductRepository.insertProduct() (simpan ke database dengan path file)
  ↓
Produk muncul di list
```

### 3. Order Flow (User)
```
User add to cart
  ↓
Cart items disimpan di state
  ↓
User klik "View Cart"
  ↓
Input nomor meja dan catatan
  ↓
User klik "Continue to Payment"
  ↓
PaymentPage: Pilih metode pembayaran
  ↓
OrderRepository.createOrder() (buat order di database)
  ↓
OrderRepository.createOrderItems() (simpan item-item)
  ↓
Jika "Pay on counter": Navigate ke PaymentProcessPage (status: pending)
Jika "Pay online": Navigate ke HomePage (status: completed)
```

### 4. Approve Order Flow (Admin)
```
Admin buka Orders page
  ↓
Lihat order dengan status "pending"
  ↓
Klik order untuk melihat detail
  ↓
Klik "Approve Order"
  ↓
OrderRepository.updateOrderStatus() (ubah status ke "completed")
  ↓
Order terupdate di database
```

---

## Platform Support

### Mobile (Android/iOS)
- Database: SQLite menggunakan sqflite
- Image Storage: File system menggunakan path_provider
- Image Picker: Menggunakan image_picker package

### Desktop (Windows/Mac/Linux)
- Database: SQLite menggunakan sqflite_common_ffi
- Image Storage: File system menggunakan path_provider
- Image Picker: Menggunakan image_picker package

### Web
- Database: SQLite menggunakan sqflite_common_ffi_web (IndexedDB)
- Image Storage: Tidak didukung (hanya URL)
- Image Picker: Menggunakan image_picker package

---

## Dependencies Penting

- `sqflite`: Database SQLite untuk mobile
- `sqflite_common_ffi`: Database SQLite untuk desktop
- `sqflite_common_ffi_web`: Database SQLite untuk web
- `path_provider`: Untuk mendapatkan path direktori aplikasi
- `shared_preferences`: Untuk menyimpan session user
- `image_picker`: Untuk memilih foto dari gallery/camera
- `intl`: Untuk format tanggal dan waktu
- `device_preview`: Untuk preview di berbagai device (development)

---

## Catatan Penting

1. **Database Migration**: Saat versi database berubah, method `_onUpgrade()` akan dipanggil untuk menambahkan kolom baru (seperti category).

2. **Image Storage**: 
   - Mobile/Desktop: File disimpan di `{app_documents}/product_images/`
   - Web: Hanya mendukung URL, tidak bisa upload file

3. **User Session**: 
   - Disimpan di SharedPreferences
   - Cleared saat logout
   - Digunakan untuk identifikasi user di seluruh aplikasi

4. **Order Status**:
   - "pending": Order menunggu approval admin (Pay on counter)
   - "completed": Order sudah selesai (Pay online atau sudah di-approve)

5. **Product Categories**:
   - "all": Semua produk
   - "recommended": Produk recommended
   - "discount": Produk dengan diskon
   - "special_discount": Produk dengan special discount
   - "weekend_special": Produk weekend special
   - "student_discount": Produk student discount
   - "buy2get1": Produk buy 2 get 1 free


ppp




