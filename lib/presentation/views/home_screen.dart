import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:sizzle/api/meals_api_client.dart';
import 'package:sizzle/data/models/categories_response.dart';
import 'package:sizzle/data/models/meals_by_category_response.dart';
import 'package:sizzle/presentation/views/meal_details_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late MealsApiClient _apiClient;

  List<Categories> _categories = [];
  List<Meals> _meals = [];

  String _selectedCategory = "Beef";
  bool _isLoadingCategories = true;
  bool _isLoadingMeals = true;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    final dio = Dio();
    _apiClient = MealsApiClient(dio);
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final categoriesData = await _apiClient.getCategories();
      setState(() {
        _categories = categoriesData.categories ?? [];
        _isLoadingCategories = false;
        if (_categories.isNotEmpty) {
          _selectedCategory = _categories.first.strCategory ?? "Beef";
        }
      });
      _loadMeals(_selectedCategory);
    } catch (e) {
      setState(() {
        _isLoadingCategories = false;
      });
    }
  }

  Future<void> _loadMeals(String categoryName) async {
    setState(() {
      _isLoadingMeals = true;
      _selectedCategory = categoryName;
    });
    try {
      final mealsData = await _apiClient.getMealsByCategory(categoryName);
      setState(() {
        _meals = mealsData.meals ?? [];
        _isLoadingMeals = false;
      });
    } catch (e) {
      setState(() {
        _isLoadingMeals = false;
      });
    }
  }

  // Future<void> _fetchMealDetails() async {
  //   try {
  //     final response = await _apiClient.getMealDetails(meal.idMeal);
  //     setState(() {
  //       if (response.meals != null && response.meals!.isNotEmpty) {
  //         _mealDetails = response.meals!.first;
  //       }
  //     });
  //   } catch (e) {
  //     setState(() {
  //     });
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDFBF7),
      appBar: AppBar(
        toolbarHeight: 100,
        backgroundColor: const Color(0xFFD35400),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
        ),
        elevation: 0,
        title: const Padding(
          padding: EdgeInsets.only(left: 8, top: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Sizzle",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 4),
              Text(
                "What's cooking today?",
                style: TextStyle(fontSize: 14, color: Colors.white70),
              ),
            ],
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(80),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
            child: SizedBox(
              height: 48,
              child: TextField(
                decoration: InputDecoration(
                  hintText: "Search meals, e.g. arrabiata...",
                  hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
                  prefixIcon: const Icon(
                    Icons.search,
                    color: Color(0xFFD35400),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 0),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: Container(
        height: 80,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
          boxShadow: [
            BoxShadow(color: Colors.black12, blurRadius: 10, spreadRadius: 1),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            IconButton(
              icon: Icon(
                _currentIndex == 0 ? Icons.home : Icons.home_outlined,
                color: const Color(0xFFD35400),
                size: 28,
              ),
              onPressed: () => setState(() => _currentIndex = 0),
            ),
            Container(
              width: 100,
              height: 50,
              decoration: BoxDecoration(
                color: const Color(0xFFD35400),
                borderRadius: BorderRadius.circular(25),
              ),
              child: const Icon(Icons.grid_view_rounded, color: Colors.white),
            ),
            IconButton(
              icon: Icon(
                _currentIndex == 1 ? Icons.favorite : Icons.favorite_border,
                color: const Color(0xFFD35400),
                size: 28,
              ),
              onPressed: () => setState(() => _currentIndex = 1),
            ),
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Categories",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2C2C2C),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 55,
              child: _isLoadingCategories
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFFD35400),
                      ),
                    )
                  : ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _categories.length,
                      itemBuilder: (context, index) {
                        final category = _categories[index];
                        final isSelected =
                            category.strCategory == _selectedCategory;
                        return GestureDetector(
                          onTap: () => _loadMeals(category.strCategory ?? ""),
                          child: buildCategoryItem(category, isSelected),
                        );
                      },
                    ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _selectedCategory,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2C2C2C),
                  ),
                ),
                Text(
                  "${_meals.length} meals",
                  style: const TextStyle(fontSize: 14, color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: _isLoadingMeals
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFFD35400),
                      ),
                    )
                  : _meals.isEmpty
                  ? const Center(child: Text("No meals found"))
                  : GridView.builder(
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 0.78,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                          ),
                      itemCount: _meals.length,
                      itemBuilder: (context, index) {
                        return buildMealCard(_meals[index]);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildCategoryItem(Categories category, bool isSelected) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: isSelected ? const Color(0xFFD35400) : Colors.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: isSelected ? Colors.transparent : Colors.grey.shade200,
          width: 1,
        ),
        boxShadow: isSelected
            ? [
                BoxShadow(
                  color: const Color(0xFFD35400).withValues(alpha: 0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ]
            : [],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Image.network(
              category.strCategoryThumb ?? "",
              width: 35,
              height: 35,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
                  const Icon(Icons.fastfood, size: 20),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            category.strCategory ?? "",
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: isSelected ? Colors.white : const Color(0xFF2C2C2C),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildMealCard(Meals meal) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    MealDetailsScreen(mealId: meal.idMeal ?? ""),
              ),
            );
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(24),
                        ),
                        child: Image.network(
                          meal.strMealThumb ?? "",
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              const Center(child: Icon(Icons.broken_image)),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 12,
                      right: 12,
                      child: GestureDetector(
                        onTap: () {},
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.favorite_border,
                            color: Color(0xFFD35400),
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      meal.strMeal ?? "Meal Name",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2C2C2C),
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      "Area",
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
