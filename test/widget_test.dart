import 'dart:io';
import 'package:caco_cooking/data/kitchen_repository.dart';
import 'package:caco_cooking/data/recipe.dart';
import 'package:caco_cooking/features/kitchen/kitchen_view_model.dart';
import 'package:caco_cooking/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late KitchenRepository repo;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    repo = KitchenRepository(await SharedPreferences.getInstance());
  });
  test('Reloads theme, custom recipes, favorites and shopping state', () async {
    final vm = KitchenViewModel(repo);
    const dish = Recipe(
      id: 'own-test',
      name: 'Slow stew',
      category: 'Main dishes',
      minutes: 100,
      serves: 4,
      intro: '',
      ingredients: ['1 onion'],
      steps: ['Chop onion', 'Simmer'],
    );
    await vm.create(dish);
    vm.changeTheme(false);
    vm.addIngredients(dish);
    vm.addIngredients(dish);
    vm.check(vm.itemKey(dish, 0));
    final restored = KitchenViewModel(repo);
    expect(restored.dark, false);
    expect(restored.saved.single.name, 'Slow stew');
    expect(restored.shopping, {'own-test/0'});
    expect(restored.bought, restored.shopping);
    restored.search('onion');
    expect(restored.results.map((r) => r.id), contains(dish.id));
    restored.filter('Main dishes', 35);
    expect(restored.results.map((r) => r.id), isNot(contains(dish.id)));
    restored.clearChecked();
    expect(KitchenViewModel(repo).shopping, isEmpty);
  });
  test(
    'Personal recipe attachments survive reload, update and deletion',
    () async {
      final workspace = await Directory.systemTemp.createTemp('caco_recipe_');
      addTearDown(() => workspace.delete(recursive: true));
      final store = await SharedPreferences.getInstance();
      final directory = Directory.fromUri(
        workspace.uri.resolve('attachments/'),
      );
      final repository = KitchenRepository(store, mediaDirectory: directory);
      final vm = KitchenViewModel(repository);
      final sourcePhoto = await File.fromUri(
        workspace.uri.resolve('dish.jpg'),
      ).writeAsBytes([1, 2]);
      final sourceVideo = await File.fromUri(
        workspace.uri.resolve('prep.mp4'),
      ).writeAsBytes([3, 4]);
      Future<void> save(File videoFile) => vm.savePersonalRecipe(
        name: 'Omelette',
        category: 'Breakfast',
        minutes: 5,
        serves: 1,
        intro: '',
        ingredients: ['Eggs', 'Salt'],
        steps: ['Whisk'],
        retained: [],
        picked: [
          (file: sourcePhoto, video: false),
          (file: videoFile, video: true),
        ],
      );
      await expectLater(
        save(File.fromUri(workspace.uri.resolve('missing.mp4'))),
        throwsA(isA<FileSystemException>()),
      );
      expect(await directory.list().isEmpty, isTrue);
      expect(vm.saved, isEmpty);
      await save(sourceVideo);
      final recipe = vm.saved.single;
      final photo = recipe.media.first, video = recipe.media.last;
      await sourcePhoto.delete();
      await sourceVideo.delete();
      vm.addIngredients(recipe, indices: {1});
      vm.check(vm.itemKey(recipe, 1));
      await vm.saveReview(recipe, 5, 'Delicious');
      await store.reload();
      final restored = KitchenViewModel(repository).saved.single;
      expect(restored.media.map((m) => m.video), [false, true]);
      expect(await repository.mediaFile(restored.media.first).readAsBytes(), [
        1,
        2,
      ]);
      expect(await repository.mediaFile(restored.media.last).readAsBytes(), [
        3,
        4,
      ]);
      final edited = Recipe.fromJson({
        ...restored.toJson(),
        'name': 'French omelette',
        'ingredients': ['Salt', 'Eggs'],
        'media': [video.toJson()],
      });
      await vm.revise(restored, edited);
      await store.reload();
      final updated = KitchenViewModel(repository);
      expect(updated.saved.single.name, 'French omelette');
      expect(updated.saved.single.media.single.video, isTrue);
      expect(updated.shopping, {updated.itemKey(recipe, 0)});
      expect(updated.bought, updated.shopping);
      expect(updated.review(edited).stars, 5);
      expect(await repository.mediaFile(photo).exists(), isFalse);
      expect(await repository.mediaFile(video).exists(), isTrue);
      await updated.revise(edited, null);
      await store.reload();
      final afterDelete = KitchenViewModel(repository);
      expect(afterDelete.recipes.any((r) => r.id == edited.id), isFalse);
      expect(afterDelete.favorites, isEmpty);
      expect(afterDelete.shopping, isEmpty);
      expect(afterDelete.bought, isEmpty);
      expect(afterDelete.review(edited).stars, 0);
      expect(await repository.mediaFile(video).exists(), isFalse);
      await expectLater(
        afterDelete.revise(recipeBook.first, null),
        throwsStateError,
      );
      final legacy = recipe.toJson()..remove('media');
      expect(Recipe.fromJson(legacy).media, isEmpty);
    },
  );

  testWidgets('Create, rate, edit and delete a personal recipe', (
    tester,
  ) async {
    await tester.pumpWidget(CacoApp(repository: repo));
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('My recipes'));
    await tester.pumpAndSettle();
    expect(find.text('No recipes yet'), findsOneWidget);
    await tester.tap(find.text('Create a recipe'));
    await tester.pumpAndSettle();
    Future<void> fill(String label, String text) async {
      final field = find.widgetWithText(TextFormField, label);
      await tester.ensureVisible(field);
      await tester.pumpAndSettle();
      await tester.enterText(field, text);
    }

    await fill('Recipe name', 'Garden toast');
    await fill('Ingredients (one per line)', '1 tomato\n1 slice of bread');
    await fill(
      'Directions (one step per line)',
      'Toast the bread\nTop with sliced tomato',
    );
    await tester.ensureVisible(find.text('Save recipe'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save recipe'));
    await tester.pumpAndSettle();
    expect(find.text('My recipes'), findsOneWidget);
    await tester.tap(find.text('Garden toast'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Remove from favorites'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(repo.readSet('favorites'), isEmpty);
    expect(find.text('Garden toast'), findsOneWidget);
    await tester.tap(find.text('Garden toast'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Feedback'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('4 of 5 stars'));
    await fill('Kitchen notes', 'Try sourdough');
    await tester.ensureVisible(find.text('Save rating'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save rating'));
    await tester.pumpAndSettle();
    expect(repo.review(repo.recipes.last.id), (
      stars: 4,
      note: 'Try sourdough',
    ));
    Future<void> manage(String action) async {
      await tester.tap(find.byTooltip('Manage recipe'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(action));
      await tester.pumpAndSettle();
    }

    await manage('Edit recipe');
    expect(find.text('Garden toast'), findsOneWidget);
    expect(find.text('Add photos'), findsOneWidget);
    expect(find.text('Add video'), findsOneWidget);
    await fill('Recipe name', 'Summer toast');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Save recipe'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save recipe'));
    await tester.pumpAndSettle();
    expect(find.text('Summer toast'), findsOneWidget);
    expect(repo.recipes.last.ingredients, ['1 tomato', '1 slice of bread']);
    await manage('Delete recipe');
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(repo.recipes.last.name, 'Summer toast');
    await manage('Delete recipe');
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('My recipes'), findsOneWidget);
    expect(find.text('No recipes yet'), findsOneWidget);
    expect(repo.recipes.any((r) => r.personal), isFalse);
  });
  testWidgets('Welcome tour opens local entry and continues as guest', (
    tester,
  ) async {
    await tester.pumpWidget(CacoApp(repository: repo));
    await tester.pumpAndSettle();
    expect(find.text('Welcome to Caco Cooking!'), findsOneWidget);
    for (var i = 1; i < 7; i++) {
      await tester.drag(find.byType(PageView), const Offset(-750, 0));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('Log in'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue as guest'));
    await tester.pumpAndSettle();
    expect(find.text('Recipes of the week'), findsOneWidget);
  });
  testWidgets('Signup validates credentials and opens the local kitchen', (
    tester,
  ) async {
    await tester.pumpWidget(CacoApp(repository: repo));
    Future<void> tap(String label) async {
      final target = find.text(label);
      await tester.ensureVisible(target);
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    await tap('Skip');
    await tap('Sign up');
    expect(find.text('Register'), findsOneWidget);
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'cook@example.org');
    await tester.enterText(fields.at(1), 'sample');
    await tester.enterText(fields.at(2), 'different');
    await tap('Signup');
    expect(find.text('Passwords must match.'), findsOneWidget);
    expect(find.text('Accept the terms to continue.'), findsOneWidget);
    await tester.enterText(fields.at(2), 'sample');
    await tap('Accept terms & conditions');
    await tap('Signup');
    expect(find.text('Recipes of the week'), findsOneWidget);
    expect(repo.chef, 'cook');
  });

  testWidgets(
    'Returning cooks reach login and password recovery from the tour',
    (tester) async {
      final store = await SharedPreferences.getInstance();
      await store.setBool('introduced', true);
      await repo.theme(false);
      await tester.pumpWidget(CacoApp(repository: repo));
      Future<void> tap(String label) async {
        final target = find.text(label);
        await tester.ensureVisible(target);
        await tester.tap(target);
        await tester.pumpAndSettle();
      }

      expect(find.text('Welcome to Caco Cooking!'), findsOneWidget);
      await tap('Skip');
      expect(
        Theme.of(tester.element(find.text('Login'))).brightness,
        Brightness.light,
      );
      await tester.enterText(
        find.byType(TextFormField).first,
        'chef@example.org',
      );
      await tap('Sign up');
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('chef@example.org'), findsOneWidget);
      await tap('Forgot password?');
      expect(find.text('chef@example.org'), findsOneWidget);
      await tap('Submit');
      await tester.enterText(find.byType(TextFormField), '9999');
      await tap('Back to login');
      expect(find.text('Enter the preview code.'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField), '1234');
      await tap('Back to login');
      expect(find.text('Login'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField).at(1), 'sample');
      await tap('Login');
      expect(find.text('Recipes of the week'), findsOneWidget);
      await tap('More');
      expect(find.text('Cook profile'), findsOneWidget);
      expect(find.text('Log in'), findsNothing);
      expect(find.text('Welcome tour'), findsNothing);
      expect(repo.chef, 'chef');

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(CacoApp(repository: repo));
      expect(find.text('Welcome to Caco Cooking!'), findsOneWidget);
      await tap('Skip');
      await tap('Login');
      expect(find.text('Recipes of the week'), findsOneWidget);
      expect(repo.chef, 'chef');
      expect(
        Navigator.canPop(tester.element(find.text('Recipes of the week'))),
        isFalse,
      );
    },
  );
  testWidgets('Search focuses the field and filters apply on confirmation', (
    tester,
  ) async {
    await tester.pumpWidget(CacoApp(repository: repo));
    Future<void> tap(Finder target) async {
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    await tap(find.text('Skip'));
    await tap(find.text('Login'));
    await tap(find.byTooltip('Search recipes'));
    expect(tester.testTextInput.isVisible, isTrue);
    await tester.enterText(find.byType(TextField), 'penne');
    await tester.pumpAndSettle();
    expect(find.text('Penne arrabbiata'), findsOneWidget);
    expect(find.text('Banana pancakes'), findsNothing);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tap(find.byTooltip('Filter recipes'));
    expect(find.byType(TextField), findsNothing);
    await tap(find.widgetWithText(ChoiceChip, 'Soup'));
    await tap(find.text('Show recipes'));
    expect(find.text('Turkish lentil soup'), findsOneWidget);
    expect(find.text('Banana pancakes'), findsNothing);
    expect(tester.testTextInput.isVisible, isFalse);
    await tap(find.byTooltip('Filter recipes'));
    await tap(find.text('Reset'));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Banana pancakes'), findsNothing);
    await tap(find.byTooltip('Filter recipes'));
    final slider = find.byType(Slider);
    await tester.tapAt(tester.getTopLeft(slider) + const Offset(32, 20));
    await tester.pumpAndSettle();
    await tap(find.text('Show recipes'));
    expect(find.text('No recipes found'), findsOneWidget);
    await tap(find.byTooltip('Filter recipes'));
    await tap(find.text('Reset'));
    await tap(find.text('Show recipes'));
    expect(find.text('Banana pancakes'), findsOneWidget);
  });

  testWidgets('Dark welcome, shopping, cooking and light mode', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(CacoApp(repository: repo));
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(find.text('Skip'))).brightness,
      Brightness.dark,
    );
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue as guest'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Penne arrabbiata').first);
    await tester.pumpAndSettle();
    expect(find.byTooltip('Manage recipe'), findsNothing);
    await tester.tap(find.byTooltip('Save to favorites'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add to shopping list'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Doing'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start cooking'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next step'));
    await tester.pumpAndSettle();
    expect(find.text('Step 2 of 3'), findsOneWidget);
    await tester.tap(find.text('Next step'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Finish'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Shopping'));
    await tester.pumpAndSettle();
    expect(find.text('180 g penne'), findsOneWidget);
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark mode'));
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(find.text('Dark mode'))).brightness,
      Brightness.light,
    );
  });
}
