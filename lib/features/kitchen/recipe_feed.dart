import 'package:flutter/material.dart';
import '../../data/recipe.dart';
import '../../ui/kitchen_ui.dart';
import '../recipe/recipe_view.dart';
import 'recipe_filters.dart';

void openRecipe(BuildContext context, Recipe recipe) => Navigator.push<void>(
  context,
  MaterialPageRoute(builder: (_) => RecipeView(recipe)),
);

class RecipeFeed extends StatelessWidget {
  const RecipeFeed({super.key});
  void search(
    BuildContext context, {
    String group = 'All',
    int maxMinutes = 60,
    bool focusSearch = false,
  }) {
    final vm = KitchenScope.of(context);
    vm.search('');
    vm.filter(group, maxMinutes);
    Navigator.push<void>(
      context,
      MaterialPageRoute(builder: (_) => SearchView(focusSearch: focusSearch)),
    );
  }

  Future<void> filter(BuildContext context) async {
    final selected = await showRecipeFilters(context, (
      category: 'All',
      maxMinutes: 60,
    ));
    if (selected != null && context.mounted) {
      search(
        context,
        group: selected.category,
        maxMinutes: selected.maxMinutes,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context), vm = KitchenScope.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(17, 4, 17, 14),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            IconButton(
              tooltip: 'Filter recipes',
              onPressed: () => filter(context),
              icon: const Icon(Icons.tune),
            ),
            IconButton(
              tooltip: 'Search recipes',
              onPressed: () => search(context, focusSearch: true),
              icon: const Icon(Icons.search),
            ),
          ],
        ),
        Text('All Recipes', style: theme.textTheme.headlineLarge),
        const SizedBox(height: 10),
        _SectionHeading('Recipes of the week', () => search(context)),
        _WeeklyRecipes(vm.recipes.take(4).toList()),
        for (final c in categories) ...[
          _SectionHeading(c, () => search(context, group: c)),
          SizedBox(
            height: 144 + MediaQuery.textScalerOf(context).scale(45),
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: vm.recipes.where((r) => r.category == c).length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (_, i) => RecipeCard(
                vm.recipes.where((r) => r.category == c).elementAt(i),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading(this.title, this.onOpen);
  final String title;
  final VoidCallback onOpen;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 2,
        height: 18,
        color: Theme.of(context).colorScheme.primary,
      ),
      const SizedBox(width: 8),
      Expanded(
        child: Text(title, style: Theme.of(context).textTheme.titleMedium),
      ),
      TextButton(onPressed: onOpen, child: const Text('See all')),
    ],
  );
}

class _WeeklyRecipes extends StatefulWidget {
  const _WeeklyRecipes(this.recipes);
  final List<Recipe> recipes;
  @override
  State<_WeeklyRecipes> createState() => _WeeklyState();
}

class _WeeklyState extends State<_WeeklyRecipes> {
  int page = 0;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      SizedBox(
        height: 145,
        child: PageView.builder(
          itemCount: widget.recipes.length,
          onPageChanged: (v) => setState(() => page = v),
          itemBuilder: (_, i) => RecipeRow(widget.recipes[i], featured: true),
        ),
      ),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < widget.recipes.length; i++)
            Padding(
              padding: const EdgeInsets.all(3),
              child: CircleAvatar(
                radius: 3,
                backgroundColor: i == page
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).dividerColor,
              ),
            ),
        ],
      ),
    ],
  );
}

class RecipeCard extends StatelessWidget {
  const RecipeCard(this.recipe, {super.key});
  final Recipe recipe;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: 163,
    child: Card(
      margin: const EdgeInsets.only(bottom: 4),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => openRecipe(context, recipe),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  DishPhoto(recipe),
                  Positioned(top: 0, right: 0, child: SaveButton(recipe)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(9, 8, 7, 0),
              child: Text(
                recipe.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(9, 4, 6, 9),
              child: Text(
                '${recipe.minutes} min  ·  Serves ${recipe.serves}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class RecipeRow extends StatelessWidget {
  const RecipeRow(this.recipe, {super.key, this.featured = false});
  final Recipe recipe;
  final bool featured;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context),
        rating = KitchenScope.of(context).review(recipe).stars;
    return SizedBox(
      height: featured ? 145 : 112,
      child: Card(
        margin: const EdgeInsets.fromLTRB(2, 2, 2, 7),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => openRecipe(context, recipe),
          child: Row(
            children: [
              Expanded(
                flex: 4,
                child: SizedBox.expand(child: DishPhoto(recipe)),
              ),
              Expanded(
                flex: 6,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        recipe.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium,
                      ),
                      Row(
                        children: [
                          for (var i = 0; i < 5; i++)
                            Icon(
                              i < rating ? Icons.star : Icons.star_border,
                              size: 13,
                              color: theme.colorScheme.primary,
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${recipe.minutes} min  ·  Serves ${recipe.serves}',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SearchView extends StatefulWidget {
  const SearchView({super.key, this.focusSearch = false});
  final bool focusSearch;
  @override
  State<SearchView> createState() => _SearchState();
}

class _SearchState extends State<SearchView> {
  TextEditingController? controller;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    controller ??= TextEditingController(text: KitchenScope.of(context).query);
  }

  @override
  void dispose() {
    controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = KitchenScope.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search recipes'),
        actions: [
          IconButton(
            tooltip: 'Filter recipes',
            icon: const Icon(Icons.tune),
            onPressed: () async {
              FocusScope.of(context).unfocus();
              final selected = await showRecipeFilters(context, (
                category: vm.category,
                maxMinutes: vm.maxMinutes,
              ));
              if (selected != null && context.mounted) {
                vm.filter(selected.category, selected.maxMinutes);
              }
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        children: [
          TextField(
            autofocus: widget.focusSearch,
            controller: controller,
            onChanged: vm.search,
            decoration: const InputDecoration(
              hintText: 'Recipe or ingredient',
              prefixIcon: Icon(Icons.search),
            ),
          ),
          const SizedBox(height: 12),
          if (vm.category != 'All' || vm.maxMinutes != 60)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                [
                  if (vm.category != 'All') vm.category,
                  if (vm.maxMinutes != 60) 'Up to ${vm.maxMinutes} min',
                ].join(' · '),
              ),
            ),
          for (final r in vm.results) RecipeRow(r),
          if (vm.results.isEmpty)
            const EmptyMessage(
              Icons.search_off,
              'No recipes found',
              'Try another ingredient or a longer cooking time.',
            ),
        ],
      ),
    );
  }
}
