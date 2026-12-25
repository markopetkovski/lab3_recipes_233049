import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'providers/favorites_provider.dart';
import 'screens/details.dart';
import 'screens/favorites.dart';
import 'screens/home.dart';
import 'screens/meals.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => FavoritesProvider())],
      child: MaterialApp(
        title: 'Рецепти',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.orange),
        ),
        initialRoute: '/',
        routes: {
          '/': (context) => const HomeScreen(title: 'Рецепти'),
          '/meals': (context) => const MealsScreen(),
          '/details': (context) => const DetailsScreen(title: 'Рецепт'),
          '/random': (context) =>
              const DetailsScreen(title: 'Рандом рецепт', isRandom: true),
          '/favorites': (context) => const FavoritesScreen(),
        },
      ),
    );
  }
}
