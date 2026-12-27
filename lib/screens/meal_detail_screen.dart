import 'package:flutter/material.dart';

import '../models/meal_detail_model.dart';
import '../services/meal_api_service.dart';
import '../widgets/meal_detail_view.dart';

class MealDetailScreen extends StatefulWidget {
  final String? mealId;
  final MealDetail? initialMeal;
  final String title;

  const MealDetailScreen._({
    this.mealId,
    this.initialMeal,
    required this.title,
  });

  factory MealDetailScreen.fromId({required String mealId}) {
    return MealDetailScreen._(mealId: mealId, title: 'Детален рецепт');
  }

  factory MealDetailScreen.fromMeal({
    required MealDetail meal,
    String title = 'Детален рецепт',
  }) {
    return MealDetailScreen._(initialMeal: meal, title: title);
  }

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  final MealApiService _apiService = MealApiService();
  MealDetail? _meal;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.initialMeal != null) {
      _meal = widget.initialMeal;
      _isLoading = false;
    } else {
      _loadMeal();
    }
  }

  Future<void> _loadMeal() async {
    if (widget.mealId == null) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final meal = await _apiService.fetchMealById(widget.mealId!);
      if (!mounted) return;
      setState(() {
        _meal = meal;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_meal?.name ?? widget.title)),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(child: Text(_error!));
    }
    if (_meal == null) {
      return const Center(child: Text('Рецептот не е пронајден.'));
    }
    return MealDetailView(meal: _meal!);
  }
}
