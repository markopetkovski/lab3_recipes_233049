import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/category.dart';
import '../models/meal.dart';
import '../services/api_service.dart';
import '../widgets/meal_grid.dart';
import '../widgets/message_view.dart';
import '../widgets/search_field.dart';

class MealsScreen extends StatefulWidget {
  const MealsScreen({super.key});

  @override
  State<MealsScreen> createState() => _MealsScreenState();
}

class _MealsScreenState extends State<MealsScreen> {
  final ApiService _apiService = ApiService();
  Category? _category;
  List<Meal> _meals = [];
  List<Meal> _filteredMeals = [];
  bool _isLoading = true;
  bool _hasError = false;
  bool _isSearching = false;
  String _searchQuery = '';
  Timer? _searchTimer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_category == null) {
      _category = ModalRoute.of(context)!.settings.arguments as Category;
      _loadMeals();
    }
  }

  @override
  void dispose() {
    _searchTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(_category!.name),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_hasError) {
      return MessageView(
        icon: Icons.wifi_off,
        message: 'Јадењата не се вчитаа',
        onRetry: _loadMeals,
      );
    }

    return Column(
      children: [
        SearchField(hint: 'Пребарај јадење...', onChanged: _onSearchChanged),
        Expanded(child: _buildMeals()),
      ],
    );
  }

  Widget _buildMeals() {
    if (_filteredMeals.isNotEmpty) {
      return MealGrid(meals: _filteredMeals);
    }

    if (_isSearching) {
      return const Center(child: CircularProgressIndicator());
    }

    return const MessageView(
      icon: Icons.search_off,
      message: 'Нема такво јадење',
    );
  }

  Future<void> _loadMeals() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      final meals = await _apiService.loadMealsByCategory(_category!.name);
      if (!mounted) return;

      setState(() {
        _meals = meals;
        _filteredMeals = meals;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _hasError = true;
        _isLoading = false;
      });
    }
  }

  void _onSearchChanged(String value) {
    final query = value.trim();
    _searchTimer?.cancel();

    setState(() {
      _searchQuery = query;
      _isSearching = query.isNotEmpty;
      _filteredMeals = _meals
          .where(
            (meal) => meal.name.toLowerCase().contains(query.toLowerCase()),
          )
          .toList();
    });

    if (query.isNotEmpty) {
      _searchTimer = Timer(const Duration(milliseconds: 400), () {
        _searchMeals(query);
      });
    }
  }

  Future<void> _searchMeals(String query) async {
    List<Meal> results = [];

    try {
      results = await _apiService.searchMeals(
        query: query,
        category: _category!.name,
      );
    } catch (e) {
      results = [];
    }

    if (!mounted || query != _searchQuery) return;

    setState(() {
      final ids = _filteredMeals.map((meal) => meal.id).toSet();
      _filteredMeals = [
        ..._filteredMeals,
        ...results.where((meal) => !ids.contains(meal.id)),
      ];
      _isSearching = false;
    });
  }
}
