import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nuuance/presentation/providers/app_model.dart';
import 'package:nuuance/presentation/screens/scan/product_detail_screen.dart';
import 'package:nuuance/presentation/widgets/common/nuuance_button.dart';
import 'package:nuuance/presentation/widgets/error_message.dart';
import 'package:nuuance/presentation/widgets/loading_indicator.dart';
import 'package:image_picker/image_picker.dart';

class ScanTabScreen extends StatefulWidget {
  const ScanTabScreen({super.key});

  @override
  State<ScanTabScreen> createState() => _ScanTabScreenState();
}

class _ScanTabScreenState extends State<ScanTabScreen> {
  bool _isScanning = false;
  String? _scanError;

  @override
  void initState() {
    super.initState();
    _loadScannedProducts();
  }

  Future<void> _loadScannedProducts() async {
    // Cette méthode peut être utilisée pour charger des données supplémentaires si nécessaire
  }

  Future<void> _scanProduct() async {
    if (_isScanning) return;
    
    setState(() {
      _isScanning = true;
      _scanError = null;
    });
    
    try {
      final success = await context.read<AppModel>().scanProduct(ImageSource.camera);
      if (!success) {
        // Si le scan n'a pas réussi, récupérer l'erreur depuis AppModel
        setState(() {
          _scanError = context.read<AppModel>().scanError;
        });
      }
    } catch (e) {
      // Cette partie ne devrait normalement pas être atteinte si les erreurs sont gérées dans AppModel
      setState(() {
        _scanError = 'Erreur inattendue lors du scan: ${e.toString()}';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isScanning = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
    return Consumer<AppModel>(
      builder: (context, model, _) {
        final hasScannedProducts = model.scannedProducts.isNotEmpty;
        
        return Scaffold(
          body: RefreshIndicator(
            onRefresh: _loadScannedProducts,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                if (_isScanning)
                  const SliverFillRemaining(
                    child: NuuanceLoadingIndicator(
                      message: 'Analyse du code-barres...',
                    ),
                  )
                else if (_scanError != null)
                  SliverFillRemaining(
                    child: ErrorMessage(
                      message: _scanError!,
                      onRetry: _scanProduct,
                    ),
                  )
                else if (hasScannedProducts)
                  SliverPadding(
                    padding: const EdgeInsets.all(16.0),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final product = model.scannedProducts[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 12.0),
                            elevation: 2.0,
                            child: InkWell(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => ProductDetailScreen(
                                      product: product,
                                    ),
                                  ),
                                );
                              },
                              child: Padding(
                                padding: const EdgeInsets.all(12.0),
                                child: Row(
                                  children: [
                                    if (product.imageUrl != null)
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(8.0),
                                        child: Image.network(
                                          product.imageUrl!,
                                          width: 80,
                                          height: 80,
                                          fit: BoxFit.cover,
                                          errorBuilder: (context, error, stackTrace) => 
                                              const Icon(Icons.image_not_supported, size: 40),
                                        ),
                                      )
                                    else
                                      Container(
                                        width: 80,
                                        height: 80,
                                        decoration: BoxDecoration(
                                          color: colorScheme.surfaceVariant,
                                          borderRadius: BorderRadius.circular(8.0),
                                        ),
                                        child: Icon(
                                          Icons.image_not_supported,
                                          size: 40,
                                          color: colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                    const SizedBox(width: 16.0),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            product.productName ?? 'Produit inconnu',
                                            style: theme.textTheme.titleMedium,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          if (product.brand != null && product.brand!.isNotEmpty)
                                            Padding(
                                              padding: const EdgeInsets.only(top: 4.0),
                                              child: Text(
                                                product.brand!,
                                                style: theme.textTheme.bodyMedium?.copyWith(
                                                  color: colorScheme.onSurfaceVariant,
                                                ),
                                              ),
                                            ),
                                          if (product.categories != null && product.categories!.isNotEmpty)
                                            Padding(
                                              padding: const EdgeInsets.only(top: 4.0),
                                              child: Text(
                                                product.categories!.first,
                                                style: theme.textTheme.bodySmall,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                    const Icon(Icons.chevron_right),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                        childCount: model.scannedProducts.length,
                      ),
                    ),
                  )
                else
                  SliverFillRemaining(
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.qr_code_scanner_outlined,
                              size: 100,
                              color: colorScheme.primary.withOpacity(0.2),
                            ),
                            const SizedBox(height: 24),
                            Text(
                              'Aucun produit scanné',
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Scannez le code-barres d\'un produit cosmétique pour en connaître la composition et les alternatives plus saines.',
                              style: theme.textTheme.bodyLarge?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 32),
                            NuuanceButton(
                              onPressed: _scanProduct,
                              text: 'Scanner un produit',
                              leadingIcon: Icons.qr_code_scanner,
                              variant: NuuanceButtonVariant.primary,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          floatingActionButton: hasScannedProducts
              ? FloatingActionButton.extended(
                  onPressed: _isScanning ? null : _scanProduct,
                  label: const Text('Nouveau scan'),
                  icon: const Icon(Icons.qr_code_scanner),
                )
              : null,
        );
      },
    );
  }
}
