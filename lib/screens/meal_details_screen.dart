import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/meal_details.dart';
import '../services/api_services.dart';

class MealDetailsScreen extends StatefulWidget {
  final String? mealId;

  const MealDetailsScreen({
    super.key,
    this.mealId,
  });

  @override
  State<MealDetailsScreen> createState() =>
      _MealDetailsScreenState();
}

class _MealDetailsScreenState extends State<MealDetailsScreen> {
  late Future<MealDetails> mealDetails;

  @override
  void initState() {
    super.initState();
    mealDetails = widget.mealId == null
        ? ApiService.getRandomMeal()
        : ApiService.getMealDetails(widget.mealId!);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.mealId == null
              ? 'Random Recipe'
              : 'Recipe Details',
        ),
        backgroundColor: Colors.orange,
      ),
      body: FutureBuilder<MealDetails>(
        future: mealDetails,
        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError || !snapshot.hasData) {
            return const Center(
              child: Text('Error loading recipe'),
            );
          }

          final meal = snapshot.data!;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    meal.image,
                    width: double.infinity,
                    height: 250,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  meal.name,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Ingredients',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                ...meal.ingredients.map(
                      (ingredient) => Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 4,
                    ),
                    child: Text('• $ingredient'),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Instructions',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  meal.instructions,
                  style: const TextStyle(
                    fontSize: 16,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 20),
                if (meal.youtube.trim().isNotEmpty)
                  ElevatedButton.icon(
                    onPressed: () async {
                      final opened = await launchUrl(
                        Uri.parse(meal.youtube),
                        mode: LaunchMode.externalApplication,
                      );

                      if (!opened && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Cannot open YouTube link'),
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.play_circle),
                    label: const Text('Watch on YouTube'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}