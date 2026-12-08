import 'package:flutter/material.dart';
import '../../data/recipe.dart';
import '../../ui/kitchen_ui.dart';

class RecipeNotes extends StatefulWidget {
  const RecipeNotes(this.recipe, {super.key});
  final Recipe recipe;
  @override
  State<RecipeNotes> createState() => _NotesState();
}

class _NotesState extends State<RecipeNotes> {
  int stars = 0;
  bool initialized = false, saving = false;
  String note = '';
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (initialized) return;
    final review = KitchenScope.of(context).review(widget.recipe);
    stars = review.stars;
    note = review.note;
    initialized = true;
  }

  Future<void> save() async {
    setState(() => saving = true);
    try {
      await KitchenScope.of(context).saveReview(widget.recipe, stars, note);
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        setState(() => saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not save your notes. Try again.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Rating & notes')),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 24),
          Text(
            'Your rating',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          Wrap(
            alignment: WrapAlignment.center,
            children: [
              for (var i = 1; i <= 5; i++)
                IconButton(
                  tooltip: '$i of 5 stars',
                  onPressed: () => setState(() => stars = i),
                  icon: Icon(
                    i <= stars ? Icons.star_rounded : Icons.star_border_rounded,
                    color: Theme.of(context).colorScheme.primary,
                    size: 32,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          TextFormField(
            initialValue: note,
            minLines: 3,
            maxLines: 8,
            maxLength: 900,
            onChanged: (v) => note = v,
            decoration: const InputDecoration(
              labelText: 'Kitchen notes',
              hintText: 'What would you change next time?',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: stars == 0 || saving ? null : save,
            child: const Text('Save rating'),
          ),
        ],
      ),
    ),
  );
}
