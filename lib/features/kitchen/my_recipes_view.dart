import 'package:flutter/material.dart';
import '../../ui/kitchen_ui.dart';
import '../recipe/create_recipe_view.dart';
import 'recipe_feed.dart';

class MyRecipesView extends StatelessWidget {
  const MyRecipesView({super.key});

  @override
  Widget build(BuildContext context) {
    final recipes = KitchenScope.of(context).myRecipes;
    return Scaffold(
      appBar: AppBar(title: const Text('My recipes')),
      body: SafeArea(
        child: recipes.isEmpty
            ? const Center(
                child: EmptyMessage(
                  Icons.menu_book_outlined,
                  'No recipes yet',
                  'Create your first recipe to keep it here.',
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(18, 10, 18, 88),
                itemCount: recipes.length,
                itemBuilder: (_, index) => RecipeRow(recipes[index]),
              ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push<bool>(
          context,
          MaterialPageRoute(builder: (_) => const CreateRecipeView()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Create a recipe'),
      ),
    );
  }
}
