import 'dart:convert';

import 'package:equatable/equatable.dart';

class Product extends Equatable {
  final String barcode;
  final String? productName;
  final String? brand;
  final String? imageUrl;
  final List<String>? categories;
  final Map<String, dynamic>? ingredientsAnalysis;
  final Map<String, dynamic>? nutriments;
  final String? quantity;
  final String? packaging;
  final String? manufacturingPlaces;
  final String? labels;
  final String? ecoScoreGrade;
  final String? novaGroup;
  final bool? isVegan;
  final bool? isVegetarian;
  final bool? isGlutenFree;
  final String? servingSize;
  final String? allergens;
  final String? allergensTags;
  final String? traces;
  final String? tracesTags;
  final String? nutritionGradeFr;
  final String? ingredientsText;
  final List<dynamic>? ingredients;
  final Map<String, dynamic>? nutrientLevels;
  final String? states;
  final String? statesTags;
  final String? origins;
  final String? originsTags;
  final String? manufacturingPlacesTags;
  final String? labelsTags;
  final String? categoriesTags;
  final String? categoriesFr;
  final String? productNameFr;
  final String? genericNameFr;
  final String? ingredientsTextFr;
  final String? tracesFr;
  final String? statesFr;
  final String? originsFr;
  final String? manufacturingPlacesFr;
  final String? labelsFr;
  final String? categoriesHierarchy;
  final String? ingredientsThatMayBeFromPalmOilTags;
  final String? ingredientsFromPalmOilTags;
  final String? ingredientsThatMayBeFromPalmOilNestedTags;
  final String? ingredientsFromPalmOilNestedTags;
  final String? ingredientsFromOrThatMayBeFromPalmOilNestedTags;
  final String? ingredientsFromOrThatMayBeFromPalmOilTags;
  final String? ingredientsFromPalmOilAndPalmOilDerivativesNestedTags;
  final String? ingredientsFromPalmOilAndPalmOilDerivativesTags;
  final String? ingredientsFromOrThatMayBeFromPalmOilAndPalmOilDerivativesNestedTags;
  final String? ingredientsFromOrThatMayBeFromPalmOilAndPalmOilDerivativesTags;

  const Product({
    required this.barcode,
    this.productName,
    this.brand,
    this.imageUrl,
    this.categories,
    this.ingredientsAnalysis,
    this.nutriments,
    this.quantity,
    this.packaging,
    this.manufacturingPlaces,
    this.labels,
    this.ecoScoreGrade,
    this.novaGroup,
    this.isVegan,
    this.isVegetarian,
    this.isGlutenFree,
    this.servingSize,
    this.allergens,
    this.allergensTags,
    this.traces,
    this.tracesTags,
    this.nutritionGradeFr,
    this.ingredientsText,
    this.ingredients,
    this.nutrientLevels,
    this.states,
    this.statesTags,
    this.origins,
    this.originsTags,
    this.manufacturingPlacesTags,
    this.labelsTags,
    this.categoriesTags,
    this.categoriesFr,
    this.productNameFr,
    this.genericNameFr,
    this.ingredientsTextFr,
    this.tracesFr,
    this.statesFr,
    this.originsFr,
    this.manufacturingPlacesFr,
    this.labelsFr,
    this.categoriesHierarchy,
    this.ingredientsThatMayBeFromPalmOilTags,
    this.ingredientsFromPalmOilTags,
    this.ingredientsThatMayBeFromPalmOilNestedTags,
    this.ingredientsFromPalmOilNestedTags,
    this.ingredientsFromOrThatMayBeFromPalmOilNestedTags,
    this.ingredientsFromOrThatMayBeFromPalmOilTags,
    this.ingredientsFromPalmOilAndPalmOilDerivativesNestedTags,
    this.ingredientsFromPalmOilAndPalmOilDerivativesTags,
    this.ingredientsFromOrThatMayBeFromPalmOilAndPalmOilDerivativesNestedTags,
    this.ingredientsFromOrThatMayBeFromPalmOilAndPalmOilDerivativesTags,
  });

  static String? _convertToStringOrList(dynamic value) {
    try {
      if (value == null) return null;
      if (value is String) return value;
      if (value is List) return value.join(', ');
      if (value is Map) return jsonEncode(value);
      return value.toString();
    } catch (e) {
      print('Erreur dans _convertToStringOrList avec la valeur $value: $e');
      return value?.toString();
    }
  }

  static bool _isIngredientAnalysisTagEnabled(
      dynamic analysisTags, String tag) {
    if (analysisTags == null) return false;
    if (analysisTags is Map) {
      return analysisTags[tag] == 'yes';
    }
    return false;
  }

  factory Product.fromJson(Map<String, dynamic> json) {
    try {
      print('=== Début de la désérialisation du produit ===');
      final product = json['product'] ?? {};
      print('Produit brut reçu: ${jsonEncode(product)}');
      
      // Convertir ingredients_analysis_tags en Map si c'est une liste
      final ingredientsAnalysisTags = product['ingredients_analysis_tags'] is List
          ? {
              for (var tag in product['ingredients_analysis_tags'])
                tag.toString(): true
            }
          : product['ingredients_analysis_tags'];
      
      print('ingredients_analysis_tags traité: $ingredientsAnalysisTags');

      // Créer le produit avec des logs pour chaque champ
      final productInstance = Product(
        barcode: json['code'] ?? '',
        productName: product['product_name'] ?? product['product_name_fr'],
        brand: product['brands'],
        imageUrl: product['image_url'],
        categories: _safeGetAndPrint(product, 'categories', (value) => value?.toString().split(',').map((e) => e.trim()).toList()),
        ingredientsAnalysis: ingredientsAnalysisTags,
        nutriments: _safeGetAndPrint(product, 'nutriments', (value) => value),
        quantity: _safeGetAndPrint(product, 'quantity', (value) => value),
        packaging: _safeGetAndPrint(product, 'packaging', (value) => value),
        manufacturingPlaces: _safeGetAndPrint(product, 'manufacturing_places', (value) => Product._convertToStringOrList(value)),
        labels: _safeGetAndPrint(product, 'labels', (value) => Product._convertToStringOrList(value)),
        ecoScoreGrade: _safeGetAndPrint(product, 'ecoscore_grade', (value) => value),
        novaGroup: _safeGetAndPrint(product, 'nova_group', (value) => value),
        isVegan: _safeGetAndPrint(
          product, 
          'ingredients_analysis_tags', 
          (value) => Product._isIngredientAnalysisTagEnabled(value, 'en:vegan')
        ),
        isVegetarian: _safeGetAndPrint(
          product, 
          'ingredients_analysis_tags', 
          (value) => Product._isIngredientAnalysisTagEnabled(value, 'en:vegetarian')
        ),
        isGlutenFree: _safeGetAndPrint(
          product, 
          'ingredients_analysis_tags', 
          (value) => Product._isIngredientAnalysisTagEnabled(value, 'en:gluten-free')
        ),
        servingSize: _safeGetAndPrint(product, 'serving_size', (value) => value?.toString()),
        allergens: _safeGetAndPrint(product, 'allergens', (value) => Product._convertToStringOrList(value)),
        allergensTags: _safeGetAndPrint(product, 'allergens_tags', (value) => Product._convertToStringOrList(value)),
        traces: _safeGetAndPrint(product, 'traces', (value) => Product._convertToStringOrList(value)),
        tracesTags: _safeGetAndPrint(product, 'traces_tags', (value) => Product._convertToStringOrList(value)),
        nutritionGradeFr: _safeGetAndPrint(product, 'nutrition_grade_fr', (value) => value),
        ingredientsText: _safeGetAndPrint(product, 'ingredients_text', (value) => value ?? product['ingredients_text_fr']),
        ingredients: _safeGetAndPrint(product, 'ingredients', (value) => value),
        nutrientLevels: _safeGetAndPrint(product, 'nutrient_levels', (value) => value),
        states: _safeGetAndPrint(product, 'states', (value) => value),
        statesTags: _safeGetAndPrint(product, 'states_tags', (value) => Product._convertToStringOrList(value)),
        origins: _safeGetAndPrint(product, 'origins', (value) => value),
        originsTags: _safeGetAndPrint(product, 'origins_tags', (value) => value),
        manufacturingPlacesTags: _safeGetAndPrint(product, 'manufacturing_places_tags', (value) => value),
        labelsTags: _safeGetAndPrint(product, 'labels_tags', (value) => value),
        categoriesTags: _safeGetAndPrint(product, 'categories_tags', (value) => Product._convertToStringOrList(value)),
        categoriesFr: _safeGetAndPrint(product, 'categories_fr', (value) => value),
        productNameFr: _safeGetAndPrint(product, 'product_name_fr', (value) => value),
        genericNameFr: _safeGetAndPrint(product, 'generic_name_fr', (value) => value),
        ingredientsTextFr: _safeGetAndPrint(product, 'ingredients_text_fr', (value) => value),
        tracesFr: _safeGetAndPrint(product, 'traces_fr', (value) => value),
        statesFr: _safeGetAndPrint(product, 'states_fr', (value) => value),
        originsFr: _safeGetAndPrint(product, 'origins_fr', (value) => value),
        manufacturingPlacesFr: _safeGetAndPrint(product, 'manufacturing_places_fr', (value) => value),
        labelsFr: _safeGetAndPrint(product, 'labels_fr', (value) => value),
        categoriesHierarchy: _safeGetAndPrint(product, 'categories_hierarchy', (value) => Product._convertToStringOrList(value)),
        ingredientsThatMayBeFromPalmOilTags: _safeGetAndPrint(product, 'ingredients_that_may_be_from_palm_oil_tags', (value) => value),
        ingredientsFromPalmOilTags: _safeGetAndPrint(product, 'ingredients_from_palm_oil_tags', (value) => value),
        ingredientsThatMayBeFromPalmOilNestedTags: _safeGetAndPrint(product, 'ingredients_that_may_be_from_palm_oil_nested_tags', (value) => value),
        ingredientsFromPalmOilNestedTags: _safeGetAndPrint(product, 'ingredients_from_palm_oil_nested_tags', (value) => value),
        ingredientsFromOrThatMayBeFromPalmOilNestedTags: _safeGetAndPrint(product, 'ingredients_from_or_that_may_be_from_palm_oil_nested_tags', (value) => value),
        ingredientsFromOrThatMayBeFromPalmOilTags: _safeGetAndPrint(product, 'ingredients_from_or_that_may_be_from_palm_oil_tags', (value) => value),
        ingredientsFromPalmOilAndPalmOilDerivativesNestedTags: _safeGetAndPrint(product, 'ingredients_from_palm_oil_and_palm_oil_derivatives_nested_tags', (value) => value),
        ingredientsFromPalmOilAndPalmOilDerivativesTags: _safeGetAndPrint(product, 'ingredients_from_palm_oil_and_palm_oil_derivatives_tags', (value) => value),
        ingredientsFromOrThatMayBeFromPalmOilAndPalmOilDerivativesNestedTags: _safeGetAndPrint(product, 'ingredients_from_or_that_may_be_from_palm_oil_and_palm_oil_derivatives_nested_tags', (value) => value),
        ingredientsFromOrThatMayBeFromPalmOilAndPalmOilDerivativesTags: _safeGetAndPrint(product, 'ingredients_from_or_that_may_be_from_palm_oil_and_palm_oil_derivatives_tags', (value) => value),
      );
      
      print('=== Produit désérialisé avec succès ===');
      return productInstance;
    } catch (e, stackTrace) {
      print('=== ERREUR lors de la désérialisation du produit ===');
      print('Erreur: $e');
      print('Stack trace: $stackTrace');
      rethrow;
    }
  }
  
  // Méthode utilitaire pour obtenir une valeur de manière sécurisée avec des logs
  static T? _safeGetAndPrint<T>(Map<String, dynamic> map, String key, T? Function(dynamic) converter) {
    try {
      final value = map[key];
      final convertedValue = converter(value);
      print('Champ [$key]: $value (type: ${value?.runtimeType}) -> $convertedValue (type: ${convertedValue?.runtimeType})');
      return convertedValue;
    } catch (e) {
      print('ERREUR sur le champ [$key]: $e');
      rethrow;
    }
  }

  @override
  List<Object?> get props => [barcode];
}
