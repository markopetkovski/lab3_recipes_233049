import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:material_ui/material_ui.dart';

import '../models/category.dart';
import '../services/api_service.dart';
import '../services/notification_service.dart';
import '../widgets/category_list.dart';
import '../widgets/message_view.dart';
import '../widgets/search_field.dart';

class HomeScreen extends StatefulWidget {
  final String title;

  const HomeScreen({super.key, required this.title});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService _apiService = ApiService();
  final NotificationService _notificationService = NotificationService();
  StreamSubscription<RemoteMessage>? _messageSubscription;
  StreamSubscription<RemoteMessage>? _openedSubscription;
  List<Category> _categories = [];
  List<Category> _filteredCategories = [];
  bool _isLoading = true;
  bool _hasError = false;
  bool _notificationsEnabled = false;

  @override
  void initState() {
    super.initState();
    _loadCategories();
    _startNotifications();
  }

  @override
  void dispose() {
    _messageSubscription?.cancel();
    _openedSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
        actions: [
          IconButton(
            tooltip: 'Нотификации',
            icon: Icon(
              _notificationsEnabled
                  ? Icons.notifications_active
                  : Icons.notifications_none,
            ),
            onPressed: _enableNotifications,
          ),
          IconButton(
            tooltip: 'Омилени рецепти',
            icon: const Icon(Icons.favorite),
            onPressed: () {
              Navigator.pushNamed(context, '/favorites');
            },
          ),
          IconButton(
            tooltip: 'Рандом рецепт',
            icon: const Icon(Icons.shuffle),
            onPressed: () {
              Navigator.pushNamed(context, '/random');
            },
          ),
        ],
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
        message: 'Категориите не се вчитаа',
        onRetry: _loadCategories,
      );
    }

    return Column(
      children: [
        SearchField(
          hint: 'Пребарај категорија...',
          onChanged: _filterCategories,
        ),
        Expanded(
          child: _filteredCategories.isEmpty
              ? const MessageView(
                  icon: Icons.search_off,
                  message: 'Нема таква категорија',
                )
              : CategoryList(categories: _filteredCategories),
        ),
      ],
    );
  }

  Future<void> _loadCategories() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      final categories = await _apiService.loadCategories();
      if (!mounted) return;

      setState(() {
        _categories = categories;
        _filteredCategories = categories;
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

  Future<void> _startNotifications() async {
    _messageSubscription = _notificationService.onMessage.listen(_showMessage);
    _openedSubscription = _notificationService.onMessageOpenedApp.listen(
      (message) => _openRandomRecipe(),
    );

    try {
      final initialMessage = await _notificationService.getInitialMessage();

      if (initialMessage != null) {
        _openRandomRecipe();
      }

      final isEnabled = await _notificationService.isEnabled();

      if (isEnabled) {
        await _notificationService.register();
      }

      if (!mounted) return;

      setState(() {
        _notificationsEnabled = isEnabled;
      });
    } catch (e) {
      debugPrint('Нотификациите не се вклучија: $e');
    }
  }

  Future<void> _enableNotifications() async {
    bool isEnabled = false;

    try {
      isEnabled = await _notificationService.enable();
    } catch (e) {
      debugPrint('Нотификациите не се вклучија: $e');
    }

    if (!mounted) return;

    setState(() {
      _notificationsEnabled = isEnabled;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isEnabled
              ? 'Нотификациите се вклучени'
              : 'Нотификациите не се вклучија',
        ),
      ),
    );
  }

  void _showMessage(RemoteMessage message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message.notification?.body ?? 'Види го рецептот на денот',
        ),
        action: SnackBarAction(label: 'Отвори', onPressed: _openRandomRecipe),
      ),
    );
  }

  void _openRandomRecipe() {
    if (!mounted) return;

    Navigator.pushNamed(context, '/random');
  }

  void _filterCategories(String query) {
    setState(() {
      _filteredCategories = _categories
          .where(
            (category) => category.name.toLowerCase().contains(
              query.trim().toLowerCase(),
            ),
          )
          .toList();
    });
  }
}
