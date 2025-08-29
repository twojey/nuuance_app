import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nuuance/presentation/providers/app_model.dart';
import 'package:nuuance/domain/entities/routine_item.dart';
import '../../../core/theme/theme.dart';

class EditRoutineItemSheet extends StatefulWidget {
  final RoutineItem item;

  const EditRoutineItemSheet({
    Key? key, 
    required this.item,
  }) : super(key: key);

  @override
  State<EditRoutineItemSheet> createState() => _EditRoutineItemSheetState();
}

class _EditRoutineItemSheetState extends State<EditRoutineItemSheet> {
  final _formKey = GlobalKey<FormState>();
  late String _name;
  late String _category;
  late bool _morning;
  late bool _evening;
  late List<bool> _days;

  @override
  void initState() {
    super.initState();
    // Initialiser avec les valeurs de l'item existant
    _name = widget.item.productName;
    _category = widget.item.category;
    
    // Configurer les moments (matin/soir)
    switch (widget.item.moment) {
      case ApplicationMoment.morning:
        _morning = true;
        _evening = false;
        break;
      case ApplicationMoment.evening:
        _morning = false;
        _evening = true;
        break;
      case ApplicationMoment.both:
        _morning = true;
        _evening = true;
        break;
    }
    
    // Configurer les jours
    _days = List<bool>.filled(7, false);
    for (int weekday in widget.item.daysOfWeek) {
      // weekday est 1-indexed (1=lundi, 7=dimanche)
      // notre _days est 0-indexed (0=lundi, 6=dimanche)
      final index = weekday - 1;
      if (index >= 0 && index < 7) {
        _days[index] = true;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.screenPadding),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Modifier un produit', style: AppTypography.h3()),
                const SizedBox(height: AppDimensions.paddingM),
                TextFormField(
                  decoration: const InputDecoration(labelText: 'Nom du produit'),
                  initialValue: _name,
                  onSaved: (v) => _name = v ?? '',
                  validator: (v) => v == null || v.isEmpty ? 'Obligatoire' : null,
                ),
                TextFormField(
                  decoration: const InputDecoration(labelText: 'Catégorie'),
                  initialValue: _category,
                  onSaved: (v) => _category = v ?? '',
                  validator: (v) => v == null || v.isEmpty ? 'Obligatoire' : null,
                ),
                const SizedBox(height: AppDimensions.paddingM),
                Row(
                  children: [
                    Expanded(
                      child: CheckboxListTile(
                        title: const Text('Matin'),
                        value: _morning,
                        onChanged: (v) => setState(() => _morning = v!),
                      ),
                    ),
                    Expanded(
                      child: CheckboxListTile(
                        title: const Text('Soir'),
                        value: _evening,
                        onChanged: (v) => setState(() => _evening = v!),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppDimensions.paddingM),
                Wrap(
                  spacing: AppDimensions.paddingM,
                  children: List.generate(7, (i) {
                    final label = ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'][i];
                    return FilterChip(
                      label: Text(label),
                      selected: _days[i],
                      selectedColor: AppColors.completionBlue,
                      checkmarkColor: Colors.white,
                      onSelected: (v) => setState(() => _days[i] = v),
                    );
                  }),
                ),
                const SizedBox(height: AppDimensions.paddingL),
                Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton(
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        _formKey.currentState!.save();
                        final daysOfWeek = <int>[];
                        for (var i = 0; i < 7; i++) {
                          if (_days[i]) daysOfWeek.add(i + 1);
                        }
                        final moment = (_morning && _evening)
                            ? ApplicationMoment.both
                            : (_morning ? ApplicationMoment.morning : ApplicationMoment.evening);
                        
                        // Créer un nouveau RoutineItem avec l'ID existant et les valeurs modifiées
                        final updatedItem = RoutineItem(
                          id: widget.item.id, // Conserver l'ID existant
                          productName: _name,
                          category: _category,
                          moment: moment,
                          order: widget.item.order, // Conserver l'ordre existant
                          daysOfWeek: daysOfWeek,
                          instructions: widget.item.instructions, // Conserver les instructions existantes
                        );
                        
                        // Mettre à jour via AppModel
                        context.read<AppModel>().updateRoutineItem(widget.item.id, updatedItem);
                        Navigator.pop(context);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.indigo,
                    ),
                    child: const Text('Enregistrer'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
