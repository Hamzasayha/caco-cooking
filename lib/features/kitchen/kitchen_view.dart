import 'package:flutter/material.dart';
import '../../ui/kitchen_ui.dart';
import 'recipe_feed.dart';
import 'kitchen_lists.dart';

class KitchenView extends StatefulWidget {
  const KitchenView({super.key});
  @override
  State<KitchenView> createState() => _KitchenState();
}

class _KitchenState extends State<KitchenView> {
  int selected = 0;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: IndexedStack(
        index: selected,
        children: [
          const RecipeFeed(),
          const FavoritesView(),
          const ShoppingView(),
          MoreView(
            openSaved: () => setState(() => selected = 1),
            openShopping: () => setState(() => selected = 2),
          ),
        ],
      ),
    ),
    bottomNavigationBar: NavigationBar(
      height: 64,
      selectedIndex: selected,
      onDestinationSelected: (i) => setState(() => selected = i),
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home_rounded),
          label: 'My feed',
        ),
        NavigationDestination(
          icon: Icon(Icons.favorite_border),
          selectedIcon: Icon(Icons.favorite),
          label: 'Favorites',
        ),
        NavigationDestination(
          icon: Icon(Icons.shopping_basket_outlined),
          selectedIcon: Icon(Icons.shopping_basket),
          label: 'Shopping',
        ),
        NavigationDestination(
          icon: Icon(Icons.settings_outlined),
          selectedIcon: Icon(Icons.settings),
          label: 'More',
        ),
      ],
    ),
  );
}

class FavoritesView extends StatelessWidget {
  const FavoritesView({super.key});
  @override
  Widget build(BuildContext context) {
    final saved = KitchenScope.of(context).saved;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('Saved recipes', style: Theme.of(context).textTheme.headlineLarge),
        const SizedBox(height: 18),
        if (saved.isEmpty)
          const EmptyMessage(
            Icons.favorite_border,
            'Your cookbook starts here',
            'Tap the heart on a recipe to keep it here.',
          ),
        for (final r in saved) RecipeRow(r),
      ],
    );
  }
}
