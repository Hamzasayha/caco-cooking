import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/material.dart';
import '../../data/recipe.dart';
import '../../ui/kitchen_ui.dart';

class CreateRecipeView extends StatefulWidget {
  const CreateRecipeView({super.key, this.recipe});
  final Recipe? recipe;
  @override
  State<CreateRecipeView> createState() => _CreateState();
}

class _CreateState extends State<CreateRecipeView> {
  final form = GlobalKey<FormState>();
  String name = '',
      category = categories.first,
      description = '',
      ingredients = '',
      steps = '';
  int minutes = 20, servings = 2;
  bool saving = false, picking = false;
  late final retained = [...?widget.recipe?.media];
  final picked = <({File file, bool video})>[];
  @override
  void initState() {
    super.initState();
    final r = widget.recipe;
    if (r != null) {
      name = r.name;
      category = r.category;
      description = r.intro;
      ingredients = r.ingredients.join('\n');
      steps = r.steps.join('\n');
      minutes = r.minutes;
      servings = r.serves;
    }
  }

  Future<void> pick(bool video) async {
    if (picking || saving) return;
    setState(() => picking = true);
    try {
      final picker = ImagePicker();
      final files = <XFile>[];
      if (video) {
        final f = await picker.pickVideo(source: ImageSource.gallery);
        if (f != null) files.add(f);
      } else {
        files.addAll(await picker.pickMultiImage(requestFullMetadata: false));
      }
      if (mounted) {
        setState(
          () => picked.addAll(
            files.map((f) => (file: File(f.path), video: video)),
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open the media library.')),
        );
      }
    } finally {
      if (mounted) setState(() => picking = false);
    }
  }

  Widget thumbnail(File file, bool video, VoidCallback remove) => SizedBox(
    width: 90,
    height: 84,
    child: Stack(
      fit: StackFit.expand,
      children: [
        video
            ? const Center(child: Icon(Icons.movie_outlined, size: 38))
            : Image.file(
                file,
                fit: BoxFit.cover,
                cacheWidth: 220,
                errorBuilder: (_, _, _) =>
                    const Icon(Icons.broken_image_outlined),
              ),
        Positioned(
          top: 0,
          right: 0,
          child: IconButton.filled(
            tooltip: 'Remove attachment',
            onPressed: saving ? null : remove,
            icon: const Icon(Icons.close, size: 16),
          ),
        ),
      ],
    ),
  );
  List<String> lines(String value) => value
      .split('\n')
      .map((line) => line.trim())
      .where((line) => line.isNotEmpty)
      .toList();
  Widget field(
    String label,
    ValueChanged<String> save, {
    String? initial,
    int rows = 1,
    bool required = true,
    int? limit,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        initialValue: initial,
        maxLength: limit,
        minLines: rows,
        maxLines: rows == 1 ? 1 : null,
        decoration: InputDecoration(labelText: label, alignLabelWithHint: true),
        validator: (v) => required && (v == null || v.trim().isEmpty)
            ? 'Enter ${label.toLowerCase()}'
            : null,
        onSaved: (v) => save(v!.trim()),
      ),
    );
  }

  Future<void> submit() async {
    if (saving || picking || !form.currentState!.validate()) return;
    form.currentState!.save();
    setState(() => saving = true);
    final vm = KitchenScope.of(context);
    try {
      await vm.savePersonalRecipe(
        original: widget.recipe,
        name: name,
        category: category,
        minutes: minutes,
        serves: servings,
        intro: description,
        ingredients: lines(ingredients),
        steps: lines(steps),
        retained: retained,
        picked: picked,
      );
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (mounted) {
        setState(() => saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not save your recipe. Try again.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.recipe == null ? 'Create a recipe' : 'Edit recipe'),
    ),
    body: SafeArea(
      child: Form(
        key: form,
        canPop: !saving,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              field('Recipe name', (v) => name = v, limit: 80, initial: name),
              field(
                'Description',
                (v) => description = v,
                rows: 2,
                required: false,
                initial: description,
              ),
              DropdownButtonFormField<String>(
                initialValue: category,
                decoration: const InputDecoration(labelText: 'Category'),
                items: [
                  for (final c in categories)
                    DropdownMenuItem(value: c, child: Text(c)),
                ],
                onChanged: (v) => setState(() => category = v!),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: number('Minutes', minutes, (v) => minutes = v),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: number('Servings', servings, (v) => servings = v),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              field(
                'Ingredients (one per line)',
                (v) => ingredients = v,
                initial: ingredients,
                rows: 3,
              ),
              field(
                'Directions (one step per line)',
                (v) => steps = v,
                rows: 3,
                initial: steps,
              ),
              Wrap(
                spacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: saving || picking ? null : () => pick(false),
                    icon: const Icon(Icons.add_photo_alternate_outlined),
                    label: const Text('Add photos'),
                  ),
                  OutlinedButton.icon(
                    onPressed: saving || picking ? null : () => pick(true),
                    icon: const Icon(Icons.video_library_outlined),
                    label: const Text('Add video'),
                  ),
                ],
              ),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final m in retained)
                    thumbnail(
                      KitchenScope.of(context).mediaFile(m),
                      m.video,
                      () => setState(() => retained.remove(m)),
                    ),
                  for (final m in picked)
                    thumbnail(
                      m.file,
                      m.video,
                      () => setState(() => picked.remove(m)),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: saving || picking ? null : submit,
                child: Text(saving ? 'Saving…' : 'Save recipe'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
  Widget number(String label, int initial, ValueChanged<int> save) =>
      TextFormField(
        initialValue: '$initial',
        keyboardType: TextInputType.number,
        decoration: InputDecoration(labelText: label),
        validator: (v) {
          final n = int.tryParse(v ?? '');
          return n == null || n < 1 || n > 999 ? 'Use 1–999' : null;
        },
        onSaved: (v) => save(int.parse(v!)),
      );
}
