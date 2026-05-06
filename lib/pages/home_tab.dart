import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/meal.dart';
import '../services/api_service.dart';
import '../widgets/meal_card.dart';
import '../widgets/category_chip.dart';
import '../widgets/loading_indicator.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  List<Map<String, String>> _categories = [];
  List<Meal> _meals = [];
  String _selectedCategory = '';
  bool _isLoadingCategories = true;
  bool _isLoadingMeals = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    try {
      final categories = await ApiService.getCategories();
      if (!mounted) return;
      setState(() {
        _categories = categories;
        _isLoadingCategories = false;
        if (categories.isNotEmpty) {
          _selectedCategory = categories[0]['name']!;
        }
      });
      if (_selectedCategory.isNotEmpty) {
        _loadMeals(_selectedCategory);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoadingCategories = false;
        _error = 'Gagal memuat kategori: $e';
      });
    }
  }

  Future<void> _loadMeals(String category) async {
    setState(() {
      _isLoadingMeals = true;
      _error = null;
    });

    try {
      final meals = await ApiService.getMealsByCategory(category);
      if (!mounted) return;
      setState(() {
        _meals = meals;
        _isLoadingMeals = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoadingMeals = false;
        _error = 'Gagal memuat resep: $e';
      });
    }
  }

  void _onCategorySelected(String category) {
    if (category == _selectedCategory) return;
    setState(() {
      _selectedCategory = category;
    });
    _loadMeals(category);
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoadingCategories) {
      return const LoadingIndicator(message: 'Memuat kategori...');
    }

    if (_error != null && _meals.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                color: Colors.grey.shade500,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _loadCategories,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF5A623),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Greeting
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
          child: Text(
            'Mau masak apa hari ini?',
            style: GoogleFonts.poppins(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF2D2D2D),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          child: Text(
            'Jelajahi berbagai resep masakan lezat',
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: Colors.grey.shade500,
            ),
          ),
        ),

        // Category Chips
        SizedBox(
          height: 56,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: _categories.length,
            itemBuilder: (context, index) {
              final cat = _categories[index];
              return CategoryChip(
                name: cat['name']!,
                thumbUrl: cat['thumb']!,
                isSelected: cat['name'] == _selectedCategory,
                onTap: () => _onCategorySelected(cat['name']!),
              );
            },
          ),
        ),
        const SizedBox(height: 16),

        // Category Title
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Text(
                _selectedCategory,
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF2D2D2D),
                ),
              ),
              const Spacer(),
              if (!_isLoadingMeals)
                Text(
                  '${_meals.length} resep',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: Colors.grey.shade400,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Meals Grid
        Expanded(
          child: _isLoadingMeals
              ? const LoadingIndicator(message: 'Memuat resep...')
              : RefreshIndicator(
                  color: const Color(0xFFF5A623),
                  onRefresh: () => _loadMeals(_selectedCategory),
                  child: GridView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 0.8,
                    ),
                    itemCount: _meals.length,
                    itemBuilder: (context, index) {
                      final meal = _meals[index];
                      return MealCard(
                        idMeal: meal.idMeal,
                        strMeal: meal.strMeal,
                        strMealThumb: meal.strMealThumb,
                        onTap: () {
                          Navigator.pushNamed(
                            context,
                            '/detail',
                            arguments: meal.idMeal,
                          );
                        },
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }
}
