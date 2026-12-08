import 'dart:io';
import 'package:flutter/foundation.dart';
import '../../data/kitchen_repository.dart';
import '../../data/recipe.dart';

class KitchenViewModel extends ChangeNotifier {
  KitchenViewModel(this.repo)
    : dark = repo.dark,
      chef = repo.chef,
      recipes = repo.recipes,
      favorites = repo.readSet('favorites'),
      shopping = repo.readSet('shopping'),
      bought = repo.readSet('bought');
  final KitchenRepository repo;
  bool dark;
  String chef;
  final List<Recipe> recipes;
  final Set<String> favorites, shopping, bought;
  String query = '', category = 'All';
  int maxMinutes = 60;

  List<Recipe> get results => recipes
      .where(
        (r) =>
            (category == 'All' || r.category == category) &&
            (maxMinutes == 60 || r.minutes <= maxMinutes) &&
            ('${r.name} ${r.ingredients.join(' ')}').toLowerCase().contains(
              query.trim().toLowerCase(),
            ),
      )
      .toList();
  ({int stars, String note}) review(Recipe r) => repo.review(r.id);
  Future<void> saveReview(Recipe r, int stars, String note) async {
    if (!await repo.saveReview(r.id, stars, note.trim())) {
      throw StateError('Could not save your notes');
    }
    notifyListeners();
  }

  List<Recipe> get myRecipes =>
      recipes.reversed.where((recipe) => recipe.personal).toList();

  List<Recipe> get saved =>
      recipes.where((r) => favorites.contains(r.id)).toList();
  void search(String text) {
    query = text;
    notifyListeners();
  }

  void filter(String group, int time) {
    category = group;
    maxMinutes = time;
    notifyListeners();
  }

  void changeTheme(bool value) {
    dark = value;
    repo.theme(value);
    notifyListeners();
  }

  void changeName(String value) {
    chef = value.trim();
    repo.rename(chef);
    notifyListeners();
  }

  void favorite(Recipe r) {
    if (!favorites.remove(r.id)) favorites.add(r.id);
    repo.writeSet('favorites', favorites);
    notifyListeners();
  }

  String itemKey(Recipe r, int index) => '${r.id}/$index';
  Map<String, List<({String key, String label})>> shoppingGroups({
    required bool byRecipe,
  }) {
    final groups = <String, List<({String key, String label})>>{};
    for (final recipe in recipes) {
      for (final (i, ingredient) in recipe.ingredients.indexed) {
        final key = itemKey(recipe, i);
        if (!shopping.contains(key)) continue;
        final group = byRecipe ? recipe.name : _aisle(ingredient.toLowerCase());
        (groups[group] ??= []).add((key: key, label: ingredient));
      }
    }
    return groups;
  }

  String _aisle(String ingredient) {
    if (RegExp(r'fish|salmon|chicken breast').hasMatch(ingredient)) {
      return 'Meat & seafood';
    }
    if (RegExp(r'milk|egg|yogurt|butter').hasMatch(ingredient)) {
      return 'Dairy & eggs';
    }
    if (RegExp(
      r'garlic|basil|banana|carrot|onion|lemon|fennel|cherry tomatoes|cabbage|lime|broccoli|ginger',
    ).hasMatch(ingredient)) {
      return 'Produce';
    }
    return 'Pantry';
  }

  void addIngredients(Recipe r, {Set<int>? indices}) {
    for (var i = 0; i < r.ingredients.length; i++) {
      if (indices == null || indices.contains(i)) shopping.add(itemKey(r, i));
    }
    repo.writeSet('shopping', shopping);
    notifyListeners();
  }

  void check(String key) {
    if (!bought.remove(key)) bought.add(key);
    repo.writeSet('bought', bought);
    notifyListeners();
  }

  void clearChecked() {
    shopping.removeAll(bought);
    bought.clear();
    repo.writeSet('shopping', shopping);
    repo.writeSet('bought', bought);
    notifyListeners();
  }

  File mediaFile(RecipeMedia item) => repo.mediaFile(item);

  Future<void> savePersonalRecipe({
    Recipe? original,
    required String name,
    required String category,
    required int minutes,
    required int serves,
    required String intro,
    required List<String> ingredients,
    required List<String> steps,
    required List<RecipeMedia> retained,
    required List<({File file, bool video})> picked,
  }) async {
    final imported = <RecipeMedia>[];
    try {
      for (final item in picked) {
        imported.add(await repo.importFile(item.file, video: item.video));
      }
      final recipe = Recipe(
        id: original?.id ?? 'own-${DateTime.now().microsecondsSinceEpoch}',
        name: name,
        category: category,
        minutes: minutes,
        serves: serves,
        intro: intro,
        ingredients: ingredients,
        steps: steps,
        photo: original?.photo,
        media: [...retained, ...imported],
      );
      if (original == null) {
        await create(recipe);
      } else {
        await revise(original, recipe);
      }
    } catch (_) {
      for (final item in imported) {
        if (!recipes.any((r) => r.media.contains(item))) {
          await repo.discard(item);
        }
      }
      rethrow;
    }
  }

  Future<void> revise(Recipe original, Recipe? replacement) async {
    if (!original.personal ||
        (replacement != null && replacement.id != original.id)) {
      throw StateError('Cannot change this recipe');
    }
    final index = recipes.indexWhere((r) => r.id == original.id);
    if (index < 0 || !await repo.replacePersonal(original.id, replacement)) {
      throw StateError('Could not save changes');
    }
    final old = recipes[index];
    void updateItems(Set<String> items) {
      final oldKeys = {...items};
      items.removeWhere((k) => k.startsWith('${old.id}/'));
      if (replacement == null) return;
      final used = <int>{};
      for (var i = 0; i < replacement.ingredients.length; i++) {
        for (var j = 0; j < old.ingredients.length; j++) {
          if (!used.contains(j) &&
              old.ingredients[j] == replacement.ingredients[i]) {
            used.add(j);
            if (oldKeys.contains(itemKey(old, j))) {
              items.add(itemKey(replacement, i));
            }
            break;
          }
        }
      }
    }

    updateItems(shopping);
    updateItems(bought);
    if (replacement == null) {
      recipes.removeAt(index);
      favorites.remove(old.id);
    } else {
      recipes[index] = replacement;
    }
    notifyListeners();
    await Future.wait([
      repo.writeSet('shopping', shopping),
      repo.writeSet('bought', bought),
      repo.writeSet('favorites', favorites),
      if (replacement == null) repo.removeReview(old.id),
    ]);
    for (final item in old.media) {
      if (!(replacement?.media.any((m) => m.fileName == item.fileName) ??
          false)) {
        await repo.discard(item);
      }
    }
  }

  Future<void> create(Recipe r) async {
    if (!await repo.addRecipe(r)) throw StateError('Could not save recipe');
    recipes.add(r);
    favorites.add(r.id);
    await repo.writeSet('favorites', favorites);
    notifyListeners();
  }
}
