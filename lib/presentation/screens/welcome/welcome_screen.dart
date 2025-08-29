import 'package:flutter/material.dart';


class WelcomeScreen extends StatelessWidget {
  final VoidCallback onStart;

  WelcomeScreen({super.key, required this.onStart}) {

  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              flex: 5,
              child: _buildIllustration(),
            ),
            Expanded(
              flex: 2,
              child: _buildWelcomeMessage(),
            ),
            Expanded(
              flex: 3,
              child: _buildNavigationButtons(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIllustration() {

    return Center(
      child: Image.asset(
        'assets/logo/logo.png',
        width: 150, // Ajustez la taille selon vos besoins
        height: 150,
      ),
    );
  }

  Widget _buildWelcomeMessage() {

    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.0),
      child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Bienvenue chez Nuuance !',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 10),
        Text(
          'Votre guide personnalisé pour une peau saine et éclatante.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16, color: Colors.grey),
        ),
      ],
    ),
  ); // Fermeture du Padding
}

  Widget _buildNavigationButtons(BuildContext context) {

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onStart,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.0),
                ),
              ),
              child: const Text(
                'Commencer',
                style: TextStyle(fontSize: 16),
              ),
            ),
          ),


        ],
      ),
    );
  }
}
