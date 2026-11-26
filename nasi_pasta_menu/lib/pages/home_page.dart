
import 'package:flutter/material.dart';

import '../models/meal_model.dart';
import '../services/meal_service.dart';
import '../services/favorite_service.dart';
import '../widgets/meal_card.dart';
import '/pages/detail_page.dart';
import '/pages/favorite_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final MealService mealService = MealService();
  final FavoriteService favoriteService = FavoriteService();

  final TextEditingController searchController =
      TextEditingController();

  List<Meal> meals = [];
  Set<String> favoriteIds = {};

  bool isLoading = true;
  String selectedMenu = 'rice';
  String? errorMessage;

  @override
  void initState() {
    super.initState();

    loadMeals('rice');
    loadFavoriteIds();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // Mengambil daftar makanan
  Future<void> loadMeals(String query) async {
    setState(() {
      isLoading = true;
      selectedMenu = query;
      errorMessage = null;
    });

    try {
      final result = await mealService.searchMeals(query);

      if (!mounted) return;

      setState(() {
        meals = result;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = 'Gagal mengambil data makanan.';
      });

      debugPrint('Error: $e');
    }
  }

  // Mencari makanan
  Future<void> searchMeals() async {
    final query = searchController.text.trim();

    if (query.isEmpty) {
      loadMeals(selectedMenu);
      return;
    }

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final result = await mealService.searchMeals(query);

      if (!mounted) return;

      setState(() {
        meals = result;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = 'Pencarian gagal. Periksa koneksi internet.';
      });

      debugPrint('Search Error: $e');
    }
  }

  // Mengambil ID makanan favorit
  Future<void> loadFavoriteIds() async {
    final ids = await favoriteService.getFavoriteIds();

    if (!mounted) return;

    setState(() {
      favoriteIds = ids;
    });
  }

  // Menambah atau menghapus favorit
  Future<void> toggleFavorite(String id) async {
    final ids = await favoriteService.toggleFavorite(id);

    if (!mounted) return;

    setState(() {
      favoriteIds = ids;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),

      // APP BAR
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,

        title: const Row(
          children: [
            Icon(
              Icons.restaurant_menu,
              color: Colors.orange,
              size: 27,
            ),
            SizedBox(width: 10),
            Text(
              'Nasi & Pasta',
              style: TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),

        actions: [
          IconButton(
            tooltip: 'Makanan Favorit',
            icon: const Icon(
              Icons.favorite,
              color: Colors.red,
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const FavoritePage(),
                ),
              );
            },
          ),
        ],
      ),

      body: SafeArea(
        child: Column(
          children: [
            // HEADER DAN SEARCH
            Container(
              width: double.infinity,
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(20, 15, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Temukan Menu Favoritmu',
                    style: TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    'Jelajahi berbagai pilihan hidangan lezat.',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 13,
                    ),
                  ),

                  const SizedBox(height: 18),

                  TextField(
                    controller: searchController,
                    textInputAction: TextInputAction.search,
                    onSubmitted: (_) => searchMeals(),
                    decoration: InputDecoration(
                      hintText: 'Cari makanan...',
                      prefixIcon: const Icon(
                        Icons.search,
                        color: Colors.orange,
                      ),
                      suffixIcon: IconButton(
                        onPressed: searchMeals,
                        icon: const Icon(Icons.arrow_forward),
                      ),
                      filled: true,
                      fillColor: const Color(0xFFF5F5F5),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 14,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            // NAVBAR KATEGORI HORIZONTAL
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  categoryButton(
                    title: 'Menu Nasi',
                    icon: Icons.rice_bowl,
                    query: 'rice',
                  ),

                  const SizedBox(width: 12),

                  categoryButton(
                    title: 'Menu Pasta',
                    icon: Icons.dinner_dining,
                    query: 'pasta',
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // JUDUL DAFTAR
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Daftar Makanan',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  Text(
                    '${meals.length} Menu',
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // GRID MAKANAN
            Expanded(
              child: isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Colors.orange,
                      ),
                    )
                  : errorMessage != null
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(errorMessage!),

                              const SizedBox(height: 10),

                              ElevatedButton(
                                onPressed: () {
                                  if (searchController.text.trim().isEmpty) {
                                    loadMeals(selectedMenu);
                                  } else {
                                    searchMeals();
                                  }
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
                          : LayoutBuilder(
                              builder: (context, constraints) {
                                int columns = 1;

                                if (constraints.maxWidth >= 1000) {
                                  columns = 3;
                                } else if (constraints.maxWidth >= 600) {
                                  columns = 2;
                                }

                                return GridView.builder(
                                  padding: const EdgeInsets.fromLTRB(
                                    20,
                                    5,
                                    20,
                                    20,
                                  ),
                                  itemCount: meals.length,
                                  gridDelegate:
                                      SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: columns,
                                    crossAxisSpacing: 18,
                                    mainAxisSpacing: 18,
                                    childAspectRatio: 0.82,
                                  ),
                                  itemBuilder: (context, index) {
                                    final meal = meals[index];

                                    return MealCard(
                                      meal: meal,

                                      isFavorite: favoriteIds.contains(
                                        meal.id,
                                      ),

                                      onFavoriteTap: () {
                                        toggleFavorite(meal.id);
                                      },

                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) {
                                              return DetailPage(
                                                meal: meal,
                                              );
                                            },
                                          ),
                                        );
                                      },
                                    );
                                  },
                                );
                              },
                            ),
            ),
          ],
        ),
      ),
    );
  }

  // TOMBOL KATEGORI
  Widget categoryButton({
    required String title,
    required IconData icon,
    required String query,
  }) {
    final bool active = selectedMenu == query;

    return ElevatedButton.icon(
      onPressed: () {
        searchController.clear();
        loadMeals(query);
      },
      icon: Icon(icon, size: 19),
      label: Text(title),
      style: ElevatedButton.styleFrom(
        elevation: 0,
        backgroundColor: active ? Colors.orange : Colors.white,
        foregroundColor: active ? Colors.white : Colors.orange,
        padding: const EdgeInsets.symmetric(
          horizontal: 25,
          vertical: 15,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: active ? Colors.orange : Colors.orange.shade200,
          ),
        ),
      ),
    );
  }
}
