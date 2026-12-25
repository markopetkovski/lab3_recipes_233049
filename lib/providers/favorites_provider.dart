import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/meal.dart';
import '../services/favorites_service.dart';

class FavoritesProvider extends ChangeNotifier {
  final FavoritesService _favoritesService = FavoritesService();
  StreamSubscription<List<Meal>>? _subscription;
  List<Meal> _favorites = [];
  bool _isLoading = true;
  bool _hasError = false;

  FavoritesProvider() {
    _listenToFavorites();
  }

  List<Meal> get favorites => _favorites;
  bool get isLoading => _isLoading;
  bool get hasError => _hasError;

  bool isFavorite(String id) {
    return _favorites.any((meal) => meal.id == id);
  }

  void loadFavorites() {
    _isLoading = true;
    _hasError = false;
    notifyListeners();
    _listenToFavorites();
  }

  Future<void> toggleFavorite(Meal meal) async {
    if (_hasError) {
      loadFavorites();
    }

    if (isFavorite(meal.id)) {
      await _favoritesService.removeFavorite(meal.id);
    } else {
      await _favoritesService.addFavorite(meal);
    }
  }

  void _listenToFavorites() {
    _subscription?.cancel();
    _subscription = _favoritesService.loadFavorites().listen(
      (favorites) {
        _favorites = favorites;
        _isLoading = false;
        notifyListeners();
      },
      onError: (error) {
        _isLoading = false;
        _hasError = true;
        notifyListeners();
      },
    );
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
