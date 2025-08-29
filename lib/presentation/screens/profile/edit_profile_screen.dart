import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nuuance/presentation/providers/app_model.dart';
import 'package:nuuance/domain/entities/user_profile.dart';
import 'package:nuuance/core/theme/app_colors.dart';
import 'package:nuuance/core/theme/app_typography.dart';
import 'package:nuuance/presentation/widgets/common/nuuance_button.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late UserProfile _editableProfile;

  @override
  void initState() {
    super.initState();
    // Initialize _editableProfile with a copy of the current user profile
    final appModel = Provider.of<AppModel>(context, listen: false);
    _editableProfile = appModel.userProfile.copyWith();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Modifier le profil'),
        backgroundColor: AppColors.graySoft,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: AppColors.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Consumer<AppModel>(
        builder: (context, appModel, child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Tranche d\'âge', style: AppTypography.bodyMedium()),
                DropdownButtonFormField<String>(
                  value: _editableProfile.ageRange,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  items: <String>['18-25', '26-35', '36-45', '46-55', '56+']
                      .map<DropdownMenuItem<String>>((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
                  onChanged: (String? newValue) {
                    setState(() {
                      _editableProfile = _editableProfile.copyWith(ageRange: newValue);
                    });
                  },
                ),
                const SizedBox(height: 16),
                Text('Genre', style: AppTypography.bodyMedium()),
                DropdownButtonFormField<String>(
                  value: _editableProfile.gender,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  items: <String>['Homme', 'Femme', 'Autre']
                      .map<DropdownMenuItem<String>>((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
                  onChanged: (String? newValue) {
                    setState(() {
                      _editableProfile = _editableProfile.copyWith(gender: newValue);
                    });
                  },
                ),
                const SizedBox(height: 32),
                NuuanceButton(
                  text: 'Sauvegarder les modifications',
                  onPressed: () {
                    appModel.updateUserProfile(_editableProfile);
                    Navigator.of(context).pop(); // Revenir à l'écran précédent
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
