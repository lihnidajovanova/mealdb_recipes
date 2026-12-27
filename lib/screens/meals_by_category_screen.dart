import 'package:flutter/material.dart';

import '../models/category_model.dart';
import '../models/meal_summary_model.dart';
import '../services/meal_api_service.dart';
import '../widgets/meal_grid_card.dart';
import 'meal_detail_screen.dart';

class MealsByCategoryScreen extends StatefulWidget {
  final Category category;

  const MealsByCategoryScreen({super.key, required this.category});

  @override
  State<MealsByCategoryScreen> createState() => _MealsByCategoryScreenState();
}

class _MealsByCategoryScreenState extends State<MealsByCategoryScreen> {
  final MealApiService _apiService = MealApiService();
  final TextEditingController _searchController = TextEditingController();

  List<MealSummary> _meals = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadCategoryMeals();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadCategoryMeals() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final meals = await _apiService.fetchMealsByCategory(
        widget.category.name,
      );
      if (!mounted) return;
      setState(() {
        _meals = meals;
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

  Future<void> _searchMeals(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      await _loadCategoryMeals();
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final results = await _apiService.searchMeals(trimmed);
      if (!mounted) return;

      final sameCategory = results
          .where(
            (m) =>
                m.category.toLowerCase() == widget.category.name.toLowerCase(),
          )
          .map(
            (m) => MealSummary(id: m.id, name: m.name, thumbnail: m.thumbnail),
          )
          .toList();

      setState(() {
        _meals = sameCategory.isNotEmpty
            ? sameCategory
            : results
                  .map(
                    (m) => MealSummary(
                      id: m.id,
                      name: m.name,
                      thumbnail: m.thumbnail,
                    ),
                  )
                  .toList();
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
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(widget.category.name)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: TextField(
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  onSubmitted: _searchMeals,
                  decoration: InputDecoration(
                    hintText: 'Пребарај јадење во ${widget.category.name}...',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: theme.colorScheme.surfaceContainerLow,
                    suffixIcon: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_searchController.text.isNotEmpty)
                          IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {});
                              _loadCategoryMeals();
                            },
                          ),
                        IconButton(
                          icon: const Icon(Icons.arrow_forward),
                          onPressed: () => _searchMeals(_searchController.text),
                        ),
                      ],
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              Expanded(child: _buildBody()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error!, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton.tonal(
              onPressed: _loadCategoryMeals,
              child: const Text('Обиди се повторно'),
            ),
          ],
        ),
      );
    }
    if (_meals.isEmpty) {
      return const Center(child: Text('Нема пронајдени јадења.'));
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth >= 820
            ? 4
            : (constraints.maxWidth >= 540 ? 3 : 2);

        return GridView.builder(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.86,
          ),
          itemCount: _meals.length,
          itemBuilder: (context, index) {
            final meal = _meals[index];
            return MealGridCard(
              meal: meal,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MealDetailScreen.fromId(mealId: meal.id),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}
