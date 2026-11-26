
import 'package:flutter/material.dart';

import '../models/meal_model.dart';
import '../services/meal_service.dart';
import '../services/favorite_service.dart';
import '../widgets/meal_card.dart';
import 'detail_page.dart';

class FavoritePage extends StatefulWidget {
  const FavoritePage({super.key});

  @override
  State<FavoritePage> createState() => _FavoritePageState();
}

class _FavoritePageState extends State<FavoritePage> {
  final MealService mealService = MealService();
  final FavoriteService favoriteService = FavoriteService();

  List<Meal> favorites = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadFavorites();
  }

  Future<void> loadFavorites() async {
    setState(() {
      isLoading = true;
    });

    try {
      final ids = await favoriteService.getFavoriteIds();

      final results = await Future.wait(
        ids.map((id) => mealService.getMealById(id)),
      );

      if (!mounted) return;

      setState(() {
        favorites = results.whereType<Meal>().toList();
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      debugPrint('Favorite Error: $e');
    }
  }

  Future<void> removeFavorite(String id) async {
    await favoriteService.toggleFavorite(id);
    await loadFavorites();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),

      appBar: AppBar(
        title: const Text(
          'Makanan Favorit',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
      ),

      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: Colors.orange,
              ),
            )
          : favorites.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.favorite_border,
                        size: 65,
                        color: Colors.grey,
                      ),
                      SizedBox(height: 12),
                      Text(
                        'Belum ada makanan favorit',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                )
              : GridView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: favorites.length,
                  gridDelegate:
                      const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 350,
                    crossAxisSpacing: 18,
                    mainAxisSpacing: 18,
                    childAspectRatio: 0.82,
                  ),
                  itemBuilder: (context, index) {
                    final meal = favorites[index];

                    return MealCard(
                      meal: meal,
                      isFavorite: true,
                      onFavoriteTap: () => removeFavorite(meal.id),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => DetailPage(meal: meal),
                          ),
                        );
                      },
                    );
                  },
                ),
    );
  }
}
