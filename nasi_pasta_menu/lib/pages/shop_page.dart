
import 'package:flutter/material.dart';

import '../models/meal_model.dart';
import '../services/meal_service.dart';
import '../services/favorite_service.dart';
import '../widgets/meal_card.dart';

import 'profile_page.dart';
import 'detail_page.dart';
import 'cart_page.dart';
import 'chat_page.dart';

class ShopPage extends StatefulWidget {
  const ShopPage({super.key});

  @override
  State<ShopPage> createState() => _ShopPageState();
}

class _ShopPageState extends State<ShopPage> {
  final MealService mealService = MealService();
  final FavoriteService favoriteService = FavoriteService();

  List<Meal> meals = [];
  Set<String> favoriteIds = {};

  bool loading = true;
  String? error;

  final TextEditingController searchController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    loadMeals();
  }

  Future<void> loadMeals({String search = ''}) async {
    setState(() {
      loading = true;
      error = null;
    });

    try {
      final result = await mealService.searchMeals(search);
      final favorites = await favoriteService.getFavoriteIds();

      if (!mounted) return;

      setState(() {
        meals = result;
        favoriteIds = favorites;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        error = e.toString();
        loading = false;
      });
    }
  }

  Future<void> toggleFavorite(String id) async {
    try {
      final updatedIds =
          await favoriteService.toggleFavorite(id);

      if (!mounted) return;

      setState(() {
        favoriteIds = updatedIds;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memperbarui favorit: $e')),
      );
    }
  }

  void openMealDetail(Meal meal) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailPage(meal: meal),
      ),
    );
  }

  void openCart() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const CartPage(),
      ),
    );
  }

  void openChat() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const ChatPage(),
      ),
    );
  }

  void openProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const ProfilePage(),
      ),
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        title: const Text(
          'Nasi & Pasta',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: () {
              loadMeals(search: searchController.text);
            },
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'Keranjang',
            onPressed: openCart,
            icon: const Icon(Icons.shopping_cart_outlined),
          ),
          IconButton(
            tooltip: 'Chat Admin',
            onPressed: openChat,
            icon: const Icon(Icons.chat_bubble_outline),
          ),
          IconButton(
            tooltip: 'Profil dan logout',
            onPressed: openProfile,
            icon: const Icon(Icons.person_outline),
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Selamat Datang!',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Temukan nasi dan pasta favoritmu.',
                  style: TextStyle(color: Colors.grey.shade600),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: searchController,
                  onSubmitted: (value) {
                    loadMeals(search: value);
                  },
                  decoration: InputDecoration(
                    hintText: 'Cari makanan...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: IconButton(
                      onPressed: () {
                        searchController.clear();
                        loadMeals();
                      },
                      icon: const Icon(Icons.close),
                    ),
                    filled: true,
                    fillColor: const Color(0xFFF5F6F5),
                    contentPadding:
                        const EdgeInsets.symmetric(vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: loading
                ? const Center(
                    child: CircularProgressIndicator(),
                  )
                : error != null
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.error_outline,
                              color: Colors.red,
                              size: 40,
                            ),
                            const SizedBox(height: 10),
                            Text(error!),
                            const SizedBox(height: 10),
                            ElevatedButton(
                              onPressed: () {
                                loadMeals(
                                  search: searchController.text,
                                );
                              },
                              child: const Text('Coba Lagi'),
                            ),
                          ],
                        ),
                      )
                    : meals.isEmpty
                        ? const Center(
                            child: Text('Makanan tidak ditemukan'),
                          )
                        : GridView.builder(
                            padding: const EdgeInsets.all(20),
                            gridDelegate:
                                const SliverGridDelegateWithMaxCrossAxisExtent(
                              maxCrossAxisExtent: 280,
                              mainAxisExtent: 285,
                              crossAxisSpacing: 16,
                              mainAxisSpacing: 16,
                            ),
                            itemCount: meals.length,
                            itemBuilder: (context, index) {
                              final meal = meals[index];

                              return MealCard(
                                meal: meal,
                                isFavorite:
                                    favoriteIds.contains(meal.id),
                                onFavoriteTap: () {
                                  toggleFavorite(meal.id);
                                },
                                onTap: () {
                                  openMealDetail(meal);
                                },
                              );
                            },
                          ),
          ),
        ],
      ),
    );
  }
}
