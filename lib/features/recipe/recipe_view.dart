import 'create_recipe_view.dart';
import 'media_gallery.dart';
import 'package:flutter/material.dart';
import '../../data/recipe.dart';
import '../../ui/kitchen_ui.dart';
import 'cooking_view_model.dart';
import 'recipe_notes.dart';

class RecipeView extends StatefulWidget {
  const RecipeView(this.recipe, {super.key});
  final Recipe recipe;
  @override
  State<RecipeView> createState() => _RecipeState();
}

class _RecipeState extends State<RecipeView> {
  int tab = 0;
  final selectedIngredients = <int>{};
  bool customized = false;
  void showPhoto(Recipe recipe) {
    if (recipe.media.isNotEmpty) {
      Navigator.push(
        context,
        MaterialPageRoute<void>(builder: (_) => MediaGallery(recipe)),
      );
      return;
    }
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog.fullscreen(
        child: Scaffold(
          appBar: AppBar(title: const Text('Gallery')),
          body: Center(
            child: InteractiveViewer(
              child: AspectRatio(
                aspectRatio: 1,
                child: DishPhoto(recipe, fit: BoxFit.contain),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void rate(Recipe recipe) => Navigator.push(
    context,
    MaterialPageRoute<void>(builder: (_) => RecipeNotes(recipe)),
  );
  @override
  Widget build(BuildContext context) {
    final vm = KitchenScope.of(context),
        r =
            vm.recipes.where((r) => r.id == widget.recipe.id).firstOrNull ??
            widget.recipe,
        theme = Theme.of(context);
    final stars = vm.review(r).stars;
    final similar = vm.recipes.where(
      (other) => other.id != r.id && other.category == r.category,
    );
    return Scaffold(
      appBar: AppBar(
        actions: [
          SaveButton(r),
          if (r.personal)
            PopupMenuButton<String>(
              tooltip: 'Manage recipe',
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'edit', child: Text('Edit recipe')),
                PopupMenuItem(value: 'delete', child: Text('Delete recipe')),
              ],
              onSelected: (action) async {
                if (action == 'edit') {
                  final saved = await Navigator.push(
                    context,
                    MaterialPageRoute<bool>(
                      builder: (_) => CreateRecipeView(recipe: r),
                    ),
                  );
                  if (saved == true && mounted) {
                    setState(() {
                      selectedIngredients.clear();
                      customized = false;
                    });
                  }
                  return;
                }
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Delete recipe?'),
                    content: Text(
                      'Remove "${r.name}" and its attachments from this device?',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text('Cancel'),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text('Delete'),
                      ),
                    ],
                  ),
                );
                if (confirm != true || !context.mounted) return;
                try {
                  await vm.revise(r, null);
                  if (context.mounted) Navigator.pop(context);
                } catch (_) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Could not delete this recipe.'),
                      ),
                    );
                  }
                }
              },
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(17, 0, 17, 14),
        children: [
          Text(r.name, style: theme.textTheme.headlineLarge),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () => rate(r),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 1; i <= 5; i++)
                    Icon(
                      i <= stars ? Icons.star : Icons.star_border,
                      color: theme.colorScheme.primary,
                      size: 17,
                    ),
                  const SizedBox(width: 7),
                  Text(stars == 0 ? 'Your rating' : '$stars / 5'),
                ],
              ),
            ),
          ),
          Row(
            children: [
              TextButton.icon(
                onPressed: () => vm.favorite(r),
                icon: Icon(
                  vm.favorites.contains(r.id)
                      ? Icons.bookmark
                      : Icons.bookmark_outline,
                  size: 17,
                ),
                label: const Text('Save'),
              ),
              TextButton.icon(
                onPressed: () => rate(r),
                icon: const Icon(Icons.chat_bubble_outline, size: 17),
                label: const Text('Feedback'),
              ),
            ],
          ),
          AspectRatio(
            aspectRatio: 1.55,
            child: Stack(
              fit: StackFit.expand,
              children: [
                DishPhoto(r),
                if (r.photo != null || r.media.isNotEmpty)
                  Center(
                    child: FilledButton(
                      onPressed: () => showPhoto(r),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 34),
                        backgroundColor: Colors.black87,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Go to Gallery'),
                    ),
                  ),
              ],
            ),
          ),
          Row(
            children: [
              for (final (i, label) in [
                'Need to buy',
                'Doing',
                'Similar recipes',
              ].indexed)
                Expanded(
                  child: InkWell(
                    onTap: () => setState(() => tab = i),
                    child: Container(
                      alignment: Alignment.center,
                      height: 52,
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: i == tab
                                ? theme.colorScheme.primary
                                : theme.dividerColor,
                            width: i == tab ? 2 : 1,
                          ),
                        ),
                      ),
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: i == tab ? theme.colorScheme.primary : null,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          if (tab != 2) ...[
            if (r.intro.isNotEmpty)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const CircleAvatar(child: Icon(Icons.restaurant_menu)),
                title: Text(r.intro, style: theme.textTheme.bodySmall),
              ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    tab == 0 ? 'Ingredients' : 'Directions',
                    style: theme.textTheme.headlineSmall,
                  ),
                ),
                Text(tab == 0 ? 'Serves ${r.serves}' : '${r.minutes} min'),
              ],
            ),
            if (tab == 0)
              for (final (i, ingredient) in r.ingredients.indexed)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  visualDensity: VisualDensity.compact,
                  checkboxShape: const CircleBorder(),
                  value: !customized || selectedIngredients.contains(i),
                  onChanged: (_) => setState(() {
                    if (!customized) {
                      selectedIngredients.addAll(
                        List.generate(r.ingredients.length, (j) => j),
                      );
                      customized = true;
                    }
                    if (!selectedIngredients.remove(i)) {
                      selectedIngredients.add(i);
                    }
                  }),
                  title: Text(ingredient),
                ),
            if (tab == 1)
              for (final (i, line) in r.steps.indexed)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Text(
                    '${i + 1}.   $line',
                    style: const TextStyle(height: 1.45),
                  ),
                ),
          ] else ...[
            if (similar.isEmpty)
              const Text('No other recipes in this category yet.'),
            for (final other in similar)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: SizedBox(width: 72, child: DishPhoto(other)),
                title: Text(other.name),
                subtitle: Text('${other.minutes} min'),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(builder: (_) => RecipeView(other)),
                ),
              ),
          ],
        ],
      ),
      bottomNavigationBar: tab == 2
          ? null
          : SafeArea(
              minimum: const EdgeInsets.fromLTRB(17, 6, 17, 10),
              child: FilledButton(
                onPressed: tab == 0 && customized && selectedIngredients.isEmpty
                    ? null
                    : () {
                        if (tab == 1) {
                          ScaffoldMessenger.of(context).removeCurrentSnackBar();
                          Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                              builder: (_) => CookingView(r),
                            ),
                          );
                        } else {
                          vm.addIngredients(
                            r,
                            indices: customized ? selectedIngredients : null,
                          );
                          ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Ingredients added to shopping list',
                                ),
                              ),
                            );
                        }
                      },
                child: Text(
                  tab == 0 ? 'Add to shopping list' : 'Start cooking',
                ),
              ),
            ),
    );
  }
}

class CookingView extends StatefulWidget {
  const CookingView(this.recipe, {super.key});
  final Recipe recipe;
  @override
  State<CookingView> createState() => _CookingState();
}

class _CookingState extends State<CookingView> {
  late final vm = CookingViewModel(widget.recipe);
  @override
  void dispose() {
    vm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: vm,
    builder: (context, _) => Scaffold(
      appBar: AppBar(title: const Text('Cooking mode')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: AspectRatio(
                      aspectRatio: 1.75,
                      child: DishPhoto(vm.recipe),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    vm.recipe.name,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 20),
                  LinearProgressIndicator(
                    value: (vm.index + 1) / vm.recipe.steps.length,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Step ${vm.index + 1} of ${vm.recipe.steps.length}',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    vm.recipe.steps[vm.index],
                    style: Theme.of(
                      context,
                    ).textTheme.titleLarge?.copyWith(height: 1.5),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  OutlinedButton(
                    onPressed: vm.index > 0 ? vm.back : null,
                    child: const Text('Previous'),
                  ),
                  const Spacer(),
                  FilledButton(
                    onPressed: () {
                      if (vm.last) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Recipe complete. Enjoy your meal!'),
                          ),
                        );
                      } else {
                        vm.next();
                      }
                    },
                    child: Text(vm.last ? 'Finish' : 'Next step'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
