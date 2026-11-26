
import 'package:flutter/material.dart';
import '../models/meal_model.dart';

class DetailPage extends StatelessWidget {
  final Meal meal;

  const DetailPage({
    super.key,
    required this.meal,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],

      appBar: AppBar(
        title: const Text(
          'Detail Makanan',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),

      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Gambar makanan
            Image.network(
              meal.image,
              width: double.infinity,
              height: 250,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return const SizedBox(
                  height: 250,
                  child: Center(
                    child: Icon(
                      Icons.broken_image,
                      size: 50,
                    ),
                  ),
                );
              },
            ),

            // Informasi makanan
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    meal.name,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Row(
                    children: [
                      const Icon(
                        Icons.public,
                        color: Colors.orange,
                      ),
                      const SizedBox(width: 8),
                      Text('Asal: ${meal.area}'),
                    ],
                  ),

                  const SizedBox(height: 8),

                  Row(
                    children: [
                      const Icon(
                        Icons.restaurant,
                        color: Colors.orange,
                      ),
                      const SizedBox(width: 8),
                      Text('Kategori: ${meal.category}'),
                    ],
                  ),

                  const SizedBox(height: 25),

                  // Bahan makanan
                  const Text(
                    'Bahan-Bahan',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  if (meal.ingredients.isEmpty)
                    const Text('Informasi bahan tidak tersedia.')
                  else
                    ...meal.ingredients.map(
                      (ingredient) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.circle,
                              size: 8,
                              color: Colors.orange,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(ingredient),
                            ),
                          ],
                        ),
                      ),
                    ),

                  const SizedBox(height: 25),

                  // Cara memasak
                  const Text(
                    'Cara Memasak',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Text(
                    meal.instructions.isEmpty
                        ? 'Instruksi memasak tidak tersedia.'
                        : meal.instructions,
                    style: const TextStyle(
                      fontSize: 15,
                      height: 1.6,
                    ),
                    textAlign: TextAlign.justify,
                  ),

                  const SizedBox(height: 30),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
