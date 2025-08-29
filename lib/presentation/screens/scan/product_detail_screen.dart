import 'package:flutter/material.dart';
import 'package:nuuance/domain/entities/product.dart';
import 'package:nuuance/core/theme/theme.dart';

class ProductDetailScreen extends StatelessWidget {
  final Product product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Détails du produit'),
        backgroundColor: AppColors.indigo,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (product.imageUrl != null)
              Center(
                child: Image.network(
                  product.imageUrl!,
                  height: 200,
                  fit: BoxFit.contain,
                ),
              ),
            const SizedBox(height: 16),
            Text(
              product.productName ?? 'Produit inconnu',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: Colors.black87,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (product.brand != null) ...[
              const SizedBox(height: 8),
              Text(
                'Marque: ${product.brand}',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ],
            if (product.quantity != null) ...[
              const SizedBox(height: 8),
              Text(
                'Quantité: ${product.quantity}',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ],
            if (product.ingredientsText != null) ...[
              const SizedBox(height: 16),
              Text(
                'Ingrédients:',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                product.ingredientsText!,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
            if (product.nutritionGradeFr != null && product.nutritionGradeFr!.toLowerCase() != 'unknown') ...[
              const SizedBox(height: 16),
              Text(
                'Note nutritionnelle: ${product.nutritionGradeFr!.toUpperCase()}',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ] else if (product.nutritionGradeFr == null || product.nutritionGradeFr!.toLowerCase() == 'unknown') ...[
              const SizedBox(height: 16),
              Text(
                'Note nutritionnelle: Non disponible',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ],
            if (product.ecoScoreGrade != null && product.ecoScoreGrade!.toLowerCase() != 'unknown') ...[
              const SizedBox(height: 8),
              Text(
                'Score environnemental: ${product.ecoScoreGrade!.toUpperCase()}',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ] else if (product.ecoScoreGrade == null || product.ecoScoreGrade!.toLowerCase() == 'unknown') ...[
              const SizedBox(height: 8),
              Text(
                'Score environnemental: Non disponible',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ],
            if (product.labels != null) ...[
              const SizedBox(height: 16),
              Text(
                'Labels:',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                product.labels!,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
