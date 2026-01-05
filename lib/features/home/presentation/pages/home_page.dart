/// File: lib/features/home/presentation/pages/home_page.dart
/// 
/// HALAMAN BERANDA UTAMA
/// ======================
/// File ini menampilkan halaman beranda utama untuk user.
/// Menampilkan produk-produk yang dikategorikan: Recommended di atas dan Categories di bawah.
/// Setiap section bisa di-scroll horizontal dengan tombol navigasi.
/// 
/// FUNGSI UTAMA:
/// 1. Menampilkan produk recommended dalam horizontal list
/// 2. Menampilkan produk berdasarkan kategori dalam horizontal list
/// 3. Menampilkan promo card yang bisa diklik
/// 4. Scroll horizontal dengan tombol navigasi (< dan >)
/// 5. Navigate ke ShowMorePage saat klik "Show more"
/// 6. Navigate ke PromoPage saat klik promo card
/// 
/// KOMPONEN:
/// - HomeHeader: Header dengan nama aplikasi dan tombol profile
/// - HomeSearchField: Field pencarian (belum diimplementasi)
/// - PromoCard: Card promo yang bisa diklik untuk melihat promo
/// - SectionHeader: Header untuk section Recommended dan Categories dengan tombol scroll
/// - HorizontalDrinkList: List produk horizontal yang bisa di-scroll
/// 
/// INPUT DARI USER:
/// - Klik tombol scroll < atau > untuk scroll horizontal
/// - Klik PromoCard untuk melihat halaman promo
/// - Klik tombol "Show more" untuk melihat semua produk
/// 
/// PROSES:
/// 1. _loadProducts(): Memuat semua produk dan produk recommended
/// 2. Filter recommended dari categories untuk menghindari duplikasi
/// 3. Menampilkan produk dalam horizontal list dengan scroll controller
/// 
/// OUTPUT: Menampilkan produk dan navigasi ke halaman lain

import 'package:flutter/material.dart';
import 'package:kiosk/core/theme/app_theme.dart';
import 'package:kiosk/features/home/data/models/drink.dart';
import 'package:kiosk/features/home/data/repositories/product_repository.dart';
import 'package:kiosk/features/home/presentation/pages/show_more_page.dart';
import 'package:kiosk/features/home/presentation/widgets/drink_list.dart';
import 'package:kiosk/features/home/presentation/widgets/header.dart';
import 'package:kiosk/features/home/presentation/widgets/promo_card.dart';
import 'package:kiosk/features/home/presentation/widgets/search_field.dart';
import 'package:kiosk/features/home/presentation/widgets/section_header.dart';

import 'package:kiosk/features/home/presentation/widgets/app_drawer.dart';

// ... (imports lainnya)

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Key untuk mengontrol Scaffold (membuka drawer)
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  final ProductRepository _productRepository = ProductRepository();
  
  // List semua produk
  List<Drink> allDrinks = [];
  
  // List produk rekomendasi
  List<Drink> recommendedDrinks = [];
  
  // List produk berdasarkan kategori (selain recommended)
  List<Drink> categoryDrinks = [];
  
  // State untuk loading indicator
  bool _isLoading = true;
  
  // Scroll controllers untuk list horizontal
  // Controller untuk scroll list recommended
  late final ScrollController _recommendedScrollController;
  
  // Controller untuk scroll list categories
  late final ScrollController _categoryScrollController;

  @override
  void initState() {
    super.initState();
    _recommendedScrollController = ScrollController();
    _categoryScrollController = ScrollController();
    _loadProducts();
  }

  void _scrollRecommendedLeft() {
    if (_recommendedScrollController.hasClients) {
      _recommendedScrollController.animateTo(
        (_recommendedScrollController.offset - 200).clamp(0.0, _recommendedScrollController.position.maxScrollExtent),
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _scrollRecommendedRight() {
    if (_recommendedScrollController.hasClients) {
      _recommendedScrollController.animateTo(
        (_recommendedScrollController.offset + 200).clamp(0.0, _recommendedScrollController.position.maxScrollExtent),
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _scrollCategoryLeft() {
    if (_categoryScrollController.hasClients) {
      _categoryScrollController.animateTo(
        (_categoryScrollController.offset - 200).clamp(0.0, _categoryScrollController.position.maxScrollExtent),
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _scrollCategoryRight() {
    if (_categoryScrollController.hasClients) {
      _categoryScrollController.animateTo(
        (_categoryScrollController.offset + 200).clamp(0.0, _categoryScrollController.position.maxScrollExtent),
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  void dispose() {
    _recommendedScrollController.dispose();
    _categoryScrollController.dispose();
    super.dispose();
  }


  Future<void> _loadProducts() async {
    // Load all products
    final allProducts = await _productRepository.getAllProducts();
    allDrinks = _productRepository.mapToDrinks(allProducts);
    
    // Load recommended products
    final recommendedProducts = await _productRepository.getProductsByCategory('recommended');
    recommendedDrinks = _productRepository.mapToDrinks(recommendedProducts);
    
    // For Categories section, show all products (not just 'all' category)
    // Filter out recommended products to avoid duplication
    final recommendedIds = recommendedDrinks.map((d) => d.id).toSet();
    categoryDrinks = allDrinks.where((drink) => !recommendedIds.contains(drink.id)).toList();
    
    // If no products after filtering, show all products
    if (categoryDrinks.isEmpty) {
      categoryDrinks = allDrinks;
    }
    
    setState(() {
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      key: _scaffoldKey, // Pasang key di sini
      drawer: const AppDrawer(), // Pasang Drawer di sini
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HomeHeader(
                onMenuPressed: () => _scaffoldKey.currentState?.openDrawer(),
              ),
              const SizedBox(height: 24),
              const HomeSearchField(),
              const SizedBox(height: 24),
              const PromoCard(),
              const SizedBox(height: 24),
              SectionHeader(
                title: 'Recommended',
                onNext: _scrollRecommendedRight,
                onPrevious: _scrollRecommendedLeft,
              ),
              const SizedBox(height: 16),
              HorizontalDrinkList(
                drinks: recommendedDrinks,
                cardColor: AppColors.brandBrown.withValues(alpha: 0.2),
                scrollController: _recommendedScrollController,
              ),
              const SizedBox(height: 24),
              SectionHeader(
                title: 'Categories',
                onNext: _scrollCategoryRight,
                onPrevious: _scrollCategoryLeft,
              ),
              const SizedBox(height: 16),
              HorizontalDrinkList(
                drinks: categoryDrinks,
                cardColor: AppColors.brandBrown.withValues(alpha: 0.2),
                scrollController: _categoryScrollController,
              ),
              const SizedBox(height: 32),
              Center(
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.brandBrown,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 48,
                      vertical: 16,
                    ),
                    shape: const StadiumBorder(),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ShowMorePage(),
                      ),
                    );
                  },
                  child: const Text('Show more'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

