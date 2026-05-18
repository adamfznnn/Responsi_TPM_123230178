import 'package:hive/hive.dart';
part 'meal_model.g.dart'; 

@HiveType(typeId: 0)
class MealModel extends HiveObject {
  @HiveField(0)
  final String idMeal;

  @HiveField(1)
  final String strMeal;

  @HiveField(2)
  final String strMealThumb;

  @HiveField(3)
  final String? strArea;

  MealModel({
    required this.idMeal,
    required this.strMeal,
    required this.strMealThumb,
    this.strArea,
  });

  factory MealModel.fromJson(Map<String, dynamic> json) {
    return MealModel(
      idMeal: json['idMeal'] ?? '',
      strMeal: json['strMeal'] ?? '',
      strMealThumb: json['strMealThumb'] ?? '',
      strArea: json['strArea'], 
    );
  }
}