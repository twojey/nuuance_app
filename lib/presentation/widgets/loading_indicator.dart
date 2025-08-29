import 'package:flutter/material.dart';

class NuuanceLoadingIndicator extends StatelessWidget {
  final String message;
  final bool showMessage;
  final double size;
  final double strokeWidth;

  const NuuanceLoadingIndicator({
    Key? key,
    this.message = 'Chargement...',
    this.showMessage = true,
    this.size = 40.0,
    this.strokeWidth = 3.0,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              strokeWidth: strokeWidth,
              valueColor: AlwaysStoppedAnimation<Color>(
                Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
          if (showMessage) ...[
            const SizedBox(height: 16.0),
            Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}
