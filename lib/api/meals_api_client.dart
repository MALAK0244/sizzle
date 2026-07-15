import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import 'package:sizzle/data/models/categories_response.dart';
import 'package:sizzle/data/models/meal_details_response.dart';
import 'package:sizzle/data/models/meals_by_category_response.dart';

part 'meals_api_client.g.dart';

@RestApi(baseUrl: "https://www.themealdb.com/api/json/v1/1")
abstract class MealsApiClient {
  factory MealsApiClient(Dio dio) = _MealsApiClient;

  @GET("/categories.php")
  Future<CategoriesResponse> getCategories();

  @GET("/filter.php")
  Future<MealsByCategoryResponse> getMealsByCategory(
    @Query('c') String category,
  );

  @GET("/lookup.php")
  Future<MealDetailsResponse> getMealDetails(@Query('i') String id);
}
