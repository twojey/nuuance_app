import 'package:flutter/material.dart';
import '../../../core/theme/theme.dart';
import '../../../domain/entities/profil_dermatologique.dart';
import '../../widgets/common/nuuance_app_bar.dart';
import '../../widgets/common/nuuance_button.dart';
import '../../widgets/common/nuuance_card.dart';

class ProfilDermatologiqueScreen extends StatefulWidget {
  static const routeName = '/profil-dermatologique';
  final ProfilDermatologique profil;

  const ProfilDermatologiqueScreen({
    super.key,
    required this.profil,
  });

  @override
  State<ProfilDermatologiqueScreen> createState() => _ProfilDermatologiqueScreenState();
}

class _ProfilDermatologiqueScreenState extends State<ProfilDermatologiqueScreen> {
  late final ProfilDermatologique _profil;

  @override
  void initState() {
    super.initState();
    _profil = widget.profil;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: NuuanceAppBar(
        title: 'Votre Profil Dermatologique',
        showBackButton: true,
        onBackPressed: () => Navigator.of(context).pop(),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // En-tête avec informations personnelles
                _buildHeaderSection(),

                const SizedBox(height: 16),

                // Section caractéristiques cutanées
                _buildSection(
                  title: 'Caractéristiques Cutanées',
                  children: [
                    _buildInfoRow('Phototype', _formatPhototype(_profil.phototype)),
                    _buildInfoRow('Type de peau', _formatTypePeau(_profil.typePeau)),
                    _buildInfoRow('Sensibilité', _formatSensibilite(_profil.sensibilite)),
                  ],
                ),

                const SizedBox(height: 16),

                // Section problèmes et objectifs
                _buildSection(
                  title: 'Problèmes et Objectifs',
                  children: [
                    _buildListItem('Problèmes cutanés', _profil.problemesCutanes),
                    _buildListItem('Objectifs principaux', _profil.objectifsPrincipaux),
                    _buildInfoRow('Niveau d\'urgence', _formatUrgence(_profil.urgence)),
                  ],
                ),

                const SizedBox(height: 16),

                // Section évaluation des risques
                _buildSection(
                  title: 'Évaluation des Risques',
                  children: [
                    _buildRiskScore(_profil.scoreRisque),
                    _buildListItem('Facteurs de risque identifiés', _profil.facteursRisque),
                  ],
                ),

                const SizedBox(height: 16),

                // Section recommandations
                _buildSection(
                  title: 'Recommandations Personnalisées',
                  children: [
                    _buildListItem('Conseils dermatologiques', _profil.recommandations),
                  ],
                ),

                const SizedBox(height: 16),

                // Section routine suggérée
                _buildSection(
                  title: 'Routine Suggérée',
                  icon: Icons.spa_outlined,
                  children: [
                    _buildRoutineSuggestion(_profil.routineSuggeree),
                  ],
                ),

                const SizedBox(height: 24),

                // Bouton d'action
                Center(
                  child: NuuanceButton.primary(
                    label: 'Mettre à jour mon profil',
                    onPressed: () {
                      Navigator.pushNamed(context, '/qcm-dermatologique');
                    },
                  ),
                ),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // En-tête avec informations personnelles
  Widget _buildHeaderSection() {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  radius: 30,
                  backgroundColor: AppColors.secondary,
                  child: Icon(Icons.person, color: Colors.white, size: 30),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${_profil.prenom ?? ''} ${_profil.nom ?? ''}',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      Text(
                        _profil.age != null ? '${_profil.age} ans' : '',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Budget mensuel: ${_profil.budgetMensuel}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }

  // Construction d'une section
  Widget _buildSection({
    required String title,
    IconData? icon,
    required List<Widget> children,
  }) {
    return NuuanceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, color: AppColors.primary),
                const SizedBox(width: 8),
              ],
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const Divider(),
          ...children,
        ],
      ),
    );
  }

  // Construction d'une ligne d'information
  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              '$label:',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }

  // Construction d'un élément de liste
  Widget _buildListItem(String label, List<String> items) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$label:',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          if (items.isEmpty)
            const Text('Aucun élément')
          else
            ...items.map((item) => Padding(
              padding: const EdgeInsets.only(left: 16.0, top: 4.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('• '),
                  Expanded(child: Text(item)),
                ],
              ),
            )).toList(),
        ],
      ),
    );
  }

  // Construction du score de risque
  Widget _buildRiskScore(double score) {
    final riskLevel = _getRiskLevel(score);
    final color = _getRiskColor(score);
    
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Score de risque:',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: score / 100,
                    minHeight: 20,
                    backgroundColor: Colors.grey.shade300,
                    valueColor: AlwaysStoppedAnimation<Color>(color),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '${score.toInt()}%',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Niveau: $riskLevel',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // Construction de la suggestion de routine
  Widget _buildRoutineSuggestion(List<String> routine) {
    if (routine.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(8.0),
        child: Text('Aucune routine suggérée'),
      );
    }

    final matin = <String>[];
    final soir = <String>[];
    final occasionnel = <String>[];

    for (final item in routine) {
      if (item.toLowerCase().contains('nuit') || 
          item.toLowerCase().contains('soir')) {
        soir.add(item);
      } else if (item.toLowerCase().contains('masque') || 
                item.toLowerCase().contains('exfoliant')) {
        occasionnel.add(item);
      } else {
        matin.add(item);
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (matin.isNotEmpty) ...[
          _buildRoutineSection('Matin', matin, Icons.wb_sunny_outlined),
          const SizedBox(height: 16),
        ],
        if (soir.isNotEmpty) ...[
          _buildRoutineSection('Soir', soir, Icons.nightlight_outlined),
          const SizedBox(height: 16),
        ],
        if (occasionnel.isNotEmpty)
          _buildRoutineSection('Occasionnel', occasionnel, Icons.calendar_today_outlined),
      ],
    );
  }

  // Construction d'une section de routine
  Widget _buildRoutineSection(String title, List<String> items, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 18, color: AppColors.secondary),
            const SizedBox(width: 8),
            Text(
              title,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ...items.asMap().entries.map((entry) {
          final index = entry.key;
          final item = entry.value;
          return Padding(
            padding: const EdgeInsets.only(left: 26.0, bottom: 4.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${index + 1}. '),
                Expanded(child: Text(item)),
              ],
            ),
          );
        }).toList(),
      ],
    );
  }

  // Formatage du phototype
  String _formatPhototype(Phototype phototype) {
    switch (phototype) {
      case Phototype.i:
        return 'Type I - Peau très claire, brûle facilement';
      case Phototype.ii:
        return 'Type II - Peau claire, brûle souvent';
      case Phototype.iii:
        return 'Type III - Peau claire à mate, bronze progressivement';
      case Phototype.iv:
        return 'Type IV - Peau mate, bronze bien';
      case Phototype.v:
        return 'Type V - Peau foncée, bronze facilement';
      case Phototype.vi:
        return 'Type VI - Peau très foncée à noire, ne brûle jamais';
    }
  }

  // Formatage du type de peau
  String _formatTypePeau(TypePeau typePeau) {
    switch (typePeau) {
      case TypePeau.normale:
        return 'Normale';
      case TypePeau.seche:
        return 'Sèche';
      case TypePeau.grasse:
        return 'Grasse';
      case TypePeau.mixte:
        return 'Mixte';
      case TypePeau.sensible:
        return 'Sensible';
      case TypePeau.reactive:
        return 'Réactive';
      case TypePeau.acneique:
        return 'Acnéique';
    }
  }

  // Formatage du niveau de sensibilité
  String _formatSensibilite(NiveauSensibilite sensibilite) {
    switch (sensibilite) {
      case NiveauSensibilite.faible:
        return 'Faible';
      case NiveauSensibilite.modere:
        return 'Modérée';
      case NiveauSensibilite.eleve:
        return 'Élevée';
      case NiveauSensibilite.tres_eleve:
        return 'Très élevée';
    }
  }

  // Formatage du niveau d'urgence
  String _formatUrgence(NiveauUrgence urgence) {
    switch (urgence) {
      case NiveauUrgence.faible:
        return 'Faible';
      case NiveauUrgence.modere:
        return 'Modérée';
      case NiveauUrgence.eleve:
        return 'Élevée';
      case NiveauUrgence.consultation:
        return 'Consultation recommandée';
    }
  }

  // Détermination du niveau de risque textuel
  String _getRiskLevel(double score) {
    if (score < 30) return 'Faible';
    if (score < 60) return 'Modéré';
    if (score < 80) return 'Élevé';
    return 'Très élevé';
  }

  // Détermination de la couleur selon le niveau de risque
  Color _getRiskColor(double score) {
    if (score < 30) return Colors.green;
    if (score < 60) return Colors.orange;
    if (score < 80) return Colors.deepOrange;
    return Colors.red;
  }
}
