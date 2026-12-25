import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/favorites_provider.dart';
import '../widgets/meal_grid.dart';
import '../widgets/message_view.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Омилени рецепти'),
      ),
      body: Consumer<FavoritesProvider>(
        builder: (context, favoritesProvider, child) {
          if (favoritesProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (favoritesProvider.hasError) {
            return MessageView(
              icon: Icons.wifi_off,
              message: 'Омилените не се вчитаа',
              onRetry: favoritesProvider.loadFavorites,
            );
          }

          if (favoritesProvider.favorites.isEmpty) {
            return const MessageView(
              icon: Icons.favorite_border,
              message: 'Немаш омилени рецепти',
            );
          }

          return Padding(
            padding: const EdgeInsets.only(top: 12),
            child: MealGrid(meals: favoritesProvider.favorites),
          );
        },
      ),
    );
  }
}
