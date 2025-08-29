import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// Import AppModel to get user data
import 'package:nuuance/presentation/providers/app_model.dart';

// Import the refactored ProfileScreen that we want to display
import 'package:nuuance/presentation/screens/profile/profile_screen.dart';

/// Widget container for the Profile Tab.
///
/// This widget's sole responsibility is to fetch the application state (AppModel)
/// and pass the necessary data (like the user profile) to the main
/// profile screen (ProfileScreen). This acts as a bridge between the
/// main navigation and the actual UI of the profile page.
class ProfileTabScreen extends StatelessWidget {
  const ProfileTabScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Use a Consumer to listen for changes on AppModel
    return Consumer<AppModel>(
      builder: (context, appModel, child) {
        // Show a loading indicator if data is not ready yet
        if (appModel.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        // Once data is loaded, display the refactored ProfileScreen
        return ProfileScreen(
          profile: appModel.userProfile,
        );
      },
    );
  }
}
