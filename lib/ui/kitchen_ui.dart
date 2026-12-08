import 'package:flutter/material.dart';
import '../data/recipe.dart';
import '../features/kitchen/kitchen_view_model.dart';

class KitchenScope extends InheritedNotifier<KitchenViewModel> {
  const KitchenScope({
    super.key,
    required KitchenViewModel model,
    required super.child,
  }) : super(notifier: model);
  static KitchenViewModel of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<KitchenScope>()!.notifier!;
}

ThemeData kitchenTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final colors =
      ColorScheme.fromSeed(
        seedColor: const Color(0xffdf8d6e),
        brightness: brightness,
      ).copyWith(
        primary: dark ? const Color(0xfff1a286) : const Color(0xff974525),
        onPrimary: dark ? const Color(0xff34160f) : Colors.white,
        surface: dark ? const Color(0xff181918) : const Color(0xfffffbf4),
        surfaceContainer: dark
            ? const Color(0xff242523)
            : const Color(0xfff4eee5),
        onSurface: dark ? const Color(0xfff6f1e7) : const Color(0xff24251f),
      );
  final theme = ThemeData(
    useMaterial3: true,
    colorScheme: colors,
    scaffoldBackgroundColor: colors.surface,
  );
  return theme.copyWith(
    appBarTheme: AppBarTheme(
      backgroundColor: colors.surface,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      color: colors.surfaceContainer,
      margin: EdgeInsets.zero,
      elevation: 1.5,
      shadowColor: Colors.black26,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: colors.surfaceContainer,
      indicatorColor: Colors.transparent,
    ),
    textTheme: theme.textTheme.copyWith(
      headlineLarge: TextStyle(
        fontFamily: 'serif',
        fontSize: 36,
        height: 1.13,
        color: colors.onSurface,
        fontWeight: FontWeight.w600,
      ),
      headlineSmall: TextStyle(
        fontFamily: 'serif',
        fontSize: 25,
        height: 1.18,
        color: colors.onSurface,
        fontWeight: FontWeight.w600,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colors.surfaceContainer,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    ),
  );
}

class DishPhoto extends StatelessWidget {
  const DishPhoto(this.recipe, {super.key, this.fit = BoxFit.cover});
  final Recipe recipe;
  final BoxFit fit;
  @override
  Widget build(BuildContext context) {
    final cover = recipe.media.where((m) => !m.video).firstOrNull;
    if (cover != null) {
      return Image.file(
        KitchenScope.of(context).mediaFile(cover),
        fit: fit,
        excludeFromSemantics: true,
        errorBuilder: (_, _, _) =>
            const Center(child: Icon(Icons.broken_image_outlined)),
      );
    }
    return recipe.photo == null
        ? ColoredBox(
            color: Theme.of(context).colorScheme.surfaceContainer,
            child: Center(
              child: Icon(
                Icons.restaurant_menu,
                size: 44,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          )
        : Image.asset(
            'assets/recipes/${recipe.photo}.jpg',
            fit: fit,
            excludeFromSemantics: true,
          );
  }
}

class SaveButton extends StatelessWidget {
  const SaveButton(this.recipe, {super.key});
  final Recipe recipe;
  @override
  Widget build(BuildContext context) {
    final vm = KitchenScope.of(context),
        saved = vm.favorites.contains(recipe.id);
    return IconButton.filled(
      tooltip: saved ? 'Remove from favorites' : 'Save to favorites',
      onPressed: () => vm.favorite(recipe),
      style: IconButton.styleFrom(
        backgroundColor: const Color(0xb322211e),
        foregroundColor: Colors.white,
      ),
      icon: Icon(saved ? Icons.favorite : Icons.favorite_border, size: 19),
    );
  }
}

class EmptyMessage extends StatelessWidget {
  const EmptyMessage(this.icon, this.title, this.hint, {super.key});
  final IconData icon;
  final String title, hint;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 40, color: Theme.of(context).colorScheme.primary),
        const SizedBox(height: 16),
        Text(
          title,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 8),
        Text(hint, textAlign: TextAlign.center),
      ],
    ),
  );
}
