import 'package:flutter/material.dart';

import '../models/category_model.dart';
import '../routes/app_routes.dart';
import '../services/meal_api_service.dart';
import '../widgets/category_card.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final MealApiService _apiService = MealApiService();
  final TextEditingController _searchController = TextEditingController();

  List<Category> _allCategories = [];
  List<Category> _filteredCategories = [];
  String? _selectedChipCategory;
  bool _isLoading = true;
  bool _isLoadingRandom = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadCategories();
    _searchController.addListener(_applyFilters);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadCategories() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final categories = await _apiService.fetchCategories();
      if (!mounted) return;
      setState(() {
        _allCategories = categories;
        _filteredCategories = categories;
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

  void _applyFilters() {
    final query = _searchController.text.trim().toLowerCase();
    setState(() {
      _filteredCategories = _allCategories.where((c) {
        final matchesChip =
            _selectedChipCategory == null ||
            c.name.toLowerCase() == _selectedChipCategory!.toLowerCase();
        final matchesQuery =
            query.isEmpty || c.name.toLowerCase().contains(query);
        return matchesChip && matchesQuery;
      }).toList();
    });
  }

  void _toggleChip(String categoryName) {
    setState(() {
      if (_selectedChipCategory == categoryName) {
        _selectedChipCategory = null;
      } else {
        _selectedChipCategory = categoryName;
      }
    });
    _applyFilters();
  }

  Future<void> _openRandomMeal() async {
    if (_isLoadingRandom) return;
    setState(() => _isLoadingRandom = true);

    try {
      final meal = await _apiService.fetchRandomMeal();
      if (!mounted) return;
      if (meal == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Не е пронајден рандом рецепт.')),
        );
        return;
      }
      Navigator.pushNamed(
        context,
        AppRoutes.mealDetail,
        arguments: MealDetailArgs.fromMeal(meal, title: 'Рецепт на денот'),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Грешка: $e')));
      }
    } finally {
      if (mounted) setState(() => _isLoadingRandom = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: const Text('Категории на јадења'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton.tonalIcon(
              onPressed: _isLoadingRandom ? null : _openRandomMeal,
              icon: _isLoadingRandom
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.shuffle, size: 18),
              label: const Text('Рандом'),
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Пребарај категорија...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () => _searchController.clear(),
                          ),
                    filled: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              if (_allCategories.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Сите категории (${_allCategories.length})',
                        style: Theme.of(context).textTheme.labelLarge
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      if (_selectedChipCategory != null)
                        TextButton(
                          onPressed: () {
                            setState(() => _selectedChipCategory = null);
                            _applyFilters();
                          },
                          child: const Text('Прикажи ги сите'),
                        ),
                    ],
                  ),
                ),
                SizedBox(
                  height: 44,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    scrollDirection: Axis.horizontal,
                    itemCount: _allCategories.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final cat = _allCategories[index];
                      final isSelected = _selectedChipCategory == cat.name;
                      return FilterChip(
                        label: Text(cat.name),
                        selected: isSelected,
                        onSelected: (_) => _toggleChip(cat.name),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 8),
              ],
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
            ElevatedButton(
              onPressed: _loadCategories,
              child: const Text('Обиди се повторно'),
            ),
          ],
        ),
      );
    }
    if (_filteredCategories.isEmpty) {
      return const Center(child: Text('Нема пронајдени категории.'));
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 700;
        if (!isWide) {
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
            itemCount: _filteredCategories.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final category = _filteredCategories[index];
              return CategoryCard(
                category: category,
                onTap: () => _openCategory(category),
              );
            },
          );
        }

        final cardWidth = (constraints.maxWidth - 32 - 12) / 2;
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: _filteredCategories.map((category) {
              return SizedBox(
                width: cardWidth,
                child: CategoryCard(
                  category: category,
                  onTap: () => _openCategory(category),
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }

  void _openCategory(Category category) {
    Navigator.pushNamed(context, AppRoutes.categoryMeals, arguments: category);
  }
}
