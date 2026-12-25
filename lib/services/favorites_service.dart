import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/meal.dart';
import 'auth_service.dart';

class FavoritesService {
  final AuthService _authService = AuthService();

  Stream<List<Meal>> loadFavorites() async* {
    final favorites = await _getFavorites();

    yield* favorites
        .orderBy('strMeal')
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => Meal.fromJson(doc.data())).toList(),
        );
  }

  Future<void> addFavorite(Meal meal) async {
    final favorites = await _getFavorites();
    await favorites.doc(meal.id).set(meal.toJson());
  }

  Future<void> removeFavorite(String id) async {
    final favorites = await _getFavorites();
    await favorites.doc(id).delete();
  }

  Future<CollectionReference<Map<String, dynamic>>> _getFavorites() async {
    final userId = await _authService.signIn();

    return FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('favorites');
  }
}
