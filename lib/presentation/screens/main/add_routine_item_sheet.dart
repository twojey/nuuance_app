import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nuuance/presentation/providers/app_model.dart';
import 'package:nuuance/domain/entities/routine_item.dart';
import '../../../core/theme/theme.dart';

class AddRoutineItemSheet extends StatefulWidget {
  final int? initialSelectedDay;

  const AddRoutineItemSheet({Key? key, this.initialSelectedDay}) : super(key: key);

  @override
  State<AddRoutineItemSheet> createState() => _AddRoutineItemSheetState();
}

class _AddRoutineItemSheetState extends State<AddRoutineItemSheet> {
  final _formKey = GlobalKey<FormState>();
  String _name = '';
  String _category = '';
  bool _morning = false;
  bool _evening = true;
  final _days = List<bool>.filled(7, false);

  @override
  void initState() {
    super.initState();
    if (widget.initialSelectedDay != null) {
      // DateTime.weekday returns 1 for Monday, 7 for Sunday.
      // Our _days list is 0-indexed (0 for Monday, 6 for Sunday).
      final index = widget.initialSelectedDay! - 1;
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
                Text('Ajouter un produit', style: AppTypography.h3()),
                const SizedBox(height: AppDimensions.paddingM),
                TextFormField(
                  decoration: const InputDecoration(labelText: 'Nom du produit'),
                  onSaved: (v) => _name = v ?? '',
                  validator: (v) => v == null || v.isEmpty ? 'Obligatoire' : null,
                ),
                TextFormField(
                  decoration: const InputDecoration(labelText: 'Catégorie'),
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
                      selectedColor: AppColors.completionBlue, // Couleur de fond quand sélectionné
                      checkmarkColor: Colors.white, // Couleur de la coche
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
                        final newItem = RoutineItem(
                          id: DateTime.now().millisecondsSinceEpoch.toString(), // Simple ID generation
                          productName: _name,
                          category: _category,
                          moment: moment,
                          order: 1, // Placeholder for now
                          daysOfWeek: daysOfWeek,
                        );
                        context.read<AppModel>().addRoutineItem(newItem);
                        Navigator.pop(context);
                      }
                    },
                    child: const Text('Ajouter'),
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
