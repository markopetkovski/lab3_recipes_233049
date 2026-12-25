import 'package:material_ui/material_ui.dart';

import '../models/meal.dart';
import '../models/meal_detail.dart';
import '../services/api_service.dart';
import '../widgets/detail_ingredients.dart';
import '../widgets/detail_instructions.dart';
import '../widgets/favorite_button.dart';
import '../widgets/message_view.dart';
import '../widgets/youtube_button.dart';

class DetailsScreen extends StatefulWidget {
  final String title;
  final bool isRandom;

  const DetailsScreen({super.key, required this.title, this.isRandom = false});

  @override
  State<DetailsScreen> createState() => _DetailsScreenState();
}

class _DetailsScreenState extends State<DetailsScreen> {
  final ApiService _apiService = ApiService();
  MealDetail? _meal;
  bool _isStarted = false;
  bool _hasError = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!_isStarted) {
      _isStarted = true;
      _loadMeal();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.orange.shade50,
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
        actions: [
          if (_meal != null)
            FavoriteButton(
              meal: Meal(id: _meal!.id, name: _meal!.name, img: _meal!.img),
            ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_hasError) {
      return MessageView(
        icon: Icons.wifi_off,
        message: 'Рецептот не се вчита',
        onRetry: _loadMeal,
      );
    }

    if (_meal == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return _buildRecipe(_meal!);
  }

  Widget _buildRecipe(MealDetail meal) {
    return SingleChildScrollView(
      child: Column(
        children: [
          Image.network(
            meal.img,
            height: 280,
            width: double.infinity,
            fit: BoxFit.cover,
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              meal.name,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),
          ),
          Wrap(
            spacing: 8,
            children: [
              if (meal.category.isNotEmpty)
                Chip(
                  avatar: const Icon(Icons.restaurant),
                  label: Text(meal.category),
                ),
              if (meal.area.isNotEmpty)
                Chip(avatar: const Icon(Icons.public), label: Text(meal.area)),
            ],
          ),
          const SizedBox(height: 16),
          DetailIngredients(ingredients: meal.ingredients),
          const SizedBox(height: 16),
          DetailInstructions(instructions: meal.instructions),
          const SizedBox(height: 16),
          if (meal.youtube.isNotEmpty) YoutubeButton(url: meal.youtube),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Future<void> _loadMeal() async {
    setState(() {
      _hasError = false;
    });

    try {
      final MealDetail meal;

      if (widget.isRandom) {
        meal = await _apiService.loadRandomMeal();
      } else {
        final id = ModalRoute.of(context)!.settings.arguments as String;
        meal = await _apiService.loadMealDetail(id);
      }

      if (!mounted) return;

      setState(() {
        _meal = meal;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _hasError = true;
      });
    }
  }
}
