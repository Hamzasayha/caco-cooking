import 'package:flutter/material.dart';
import '../../data/recipe.dart';

typedef RecipeFilters = ({String category, int maxMinutes});

Future<RecipeFilters?> showRecipeFilters(
  BuildContext context,
  RecipeFilters initial,
) => showModalBottomSheet<RecipeFilters>(
  context: context,
  useSafeArea: true,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => _RecipeFilterSheet(initial: initial),
);

class _RecipeFilterSheet extends StatefulWidget {
  const _RecipeFilterSheet({required this.initial});
  final RecipeFilters initial;
  @override
  State<_RecipeFilterSheet> createState() => _RecipeFilterSheetState();
}

class _RecipeFilterSheetState extends State<_RecipeFilterSheet> {
  late String category = widget.initial.category;
  late int maxMinutes = widget.initial.maxMinutes;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('Filter recipes', style: text.headlineSmall),
                ),
                TextButton(
                  onPressed: () => setState(() {
                    category = 'All';
                    maxMinutes = 60;
                  }),
                  child: const Text('Reset'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text('Category', style: text.titleSmall),
            Wrap(
              spacing: 8,
              children: [
                for (final group in ['All', ...categories])
                  ChoiceChip(
                    label: Text(group),
                    selected: category == group,
                    onSelected: (_) => setState(() => category = group),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(child: Text('Cooking time', style: text.titleSmall)),
                Text(maxMinutes == 60 ? 'Any time' : 'Up to $maxMinutes min'),
              ],
            ),
            Slider(
              value: maxMinutes.toDouble(),
              min: 15,
              max: 60,
              divisions: 9,
              semanticFormatterCallback: (value) =>
                  value == 60 ? 'Any time' : '${value.round()} minutes',
              onChanged: (value) => setState(() => maxMinutes = value.round()),
            ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: () => Navigator.pop(context, (
                category: category,
                maxMinutes: maxMinutes,
              )),
              child: const Text('Show recipes'),
            ),
          ],
        ),
      ),
    );
  }
}
