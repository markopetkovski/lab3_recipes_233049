import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/meal.dart';
import '../providers/favorites_provider.dart';

class FavoriteButton extends StatelessWidget {
  final Meal meal;

  const FavoriteButton({super.key, required this.meal});

  @override
  Widget build(BuildContext context) {
    final favoritesProvider = context.watch<FavoritesProvider>();
    final isFavorite = favoritesProvider.isFavorite(meal.id);

    return IconButton(
      tooltip: isFavorite ? 'Тргни од омилени' : 'Додади во омилени',
      icon: Icon(
        isFavorite ? Icons.favorite : Icons.favorite_border,
        color: Colors.red,
      ),
      onPressed: favoritesProvider.isLoading
          ? null
          : () => _toggleFavorite(context),
    );
  }

  Future<void> _toggleFavorite(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);

    try {
      await context.read<FavoritesProvider>().toggleFavorite(meal);
    } catch (e) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Промената не се зачува')),
      );
    }
  }
}
