import 'package:flutter/material.dart';
import '../../ui/kitchen_ui.dart';
import '../recipe/create_recipe_view.dart';
import 'my_recipes_view.dart';

class ShoppingView extends StatefulWidget {
  const ShoppingView({super.key});
  @override
  State<ShoppingView> createState() => _ShoppingState();
}

class _ShoppingState extends State<ShoppingView> {
  bool byRecipe = false;
  @override
  Widget build(BuildContext context) {
    final vm = KitchenScope.of(context), theme = Theme.of(context);
    final grouped = vm.shoppingGroups(byRecipe: byRecipe);
    return ListView(
      padding: const EdgeInsets.fromLTRB(17, 18, 17, 14),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Shopping List',
                style: theme.textTheme.headlineSmall,
              ),
            ),
            TextButton(
              onPressed: vm.bought.isEmpty ? null : vm.clearChecked,
              child: const Text('Clear checked'),
            ),
          ],
        ),
        Text(
          '${vm.shopping.length - vm.bought.intersection(vm.shopping).length} items to buy',
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            for (final (i, title) in ['Aisles', 'Recipes'].indexed)
              InkWell(
                onTap: () => setState(() => byRecipe = i == 1),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        width: 2,
                        color: byRecipe == (i == 1)
                            ? theme.colorScheme.primary
                            : Colors.transparent,
                      ),
                    ),
                  ),
                  child: Text(title),
                ),
              ),
          ],
        ),
        if (grouped.isEmpty)
          const EmptyMessage(
            Icons.shopping_basket_outlined,
            'Your list is empty',
            'Add ingredients from a recipe to start your list.',
          ),
        for (final section in grouped.entries) ...[
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(section.key, style: theme.textTheme.titleMedium),
          ),
          for (final item in section.value)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              visualDensity: VisualDensity.compact,
              checkboxShape: const CircleBorder(),
              value: vm.bought.contains(item.key),
              onChanged: (_) => vm.check(item.key),
              title: Text(
                item.label,
                style: TextStyle(
                  decoration: vm.bought.contains(item.key)
                      ? TextDecoration.lineThrough
                      : null,
                ),
              ),
            ),
          const Divider(height: 1),
        ],
      ],
    );
  }
}

class MoreView extends StatelessWidget {
  const MoreView({
    super.key,
    required this.openSaved,
    required this.openShopping,
  });
  final VoidCallback openSaved, openShopping;
  @override
  Widget build(BuildContext context) {
    final vm = KitchenScope.of(context), theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Material(
          color: theme.colorScheme.surfaceContainer,
          borderRadius: BorderRadius.circular(18),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 12,
            ),
            leading: CircleAvatar(
              backgroundColor: theme.colorScheme.primaryContainer,
              child: const Icon(Icons.restaurant),
            ),
            title: Text(vm.chef),
            subtitle: const Text('Cook profile'),
            trailing: const Icon(Icons.edit_outlined),
            onTap: () async {
              final value = await showDialog<String>(
                context: context,
                builder: (_) => NameDialog(name: vm.chef),
              );
              if (value != null) vm.changeName(value);
            },
          ),
        ),
        const SizedBox(height: 16),
        ListTile(
          leading: const Icon(Icons.menu_book_outlined),
          title: const Text('My recipes'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.push<void>(
            context,
            MaterialPageRoute(builder: (_) => const MyRecipesView()),
          ),
        ),
        ListTile(
          leading: const Icon(Icons.bookmark_border),
          title: const Text('Saved recipes'),
          trailing: Text('${vm.saved.length}'),
          onTap: openSaved,
        ),
        ListTile(
          leading: const Icon(Icons.shopping_basket_outlined),
          title: const Text('Shopping list'),
          trailing: const Icon(Icons.chevron_right),
          onTap: openShopping,
        ),
        ListTile(
          leading: const Icon(Icons.edit_note),
          title: const Text('Create a recipe'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () async {
            final created = await Navigator.push(
              context,
              MaterialPageRoute<bool>(builder: (_) => const CreateRecipeView()),
            );
            if (context.mounted && created == true) openSaved();
          },
        ),
        const Divider(),
        SwitchListTile(
          secondary: const Icon(Icons.dark_mode_outlined),
          title: const Text('Dark mode'),
          value: vm.dark,
          onChanged: vm.changeTheme,
        ),
        const ExpansionTile(
          leading: Icon(Icons.help_outline),
          title: Text('Where are my recipes saved?'),
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Text(
                'Recipes you create, favorites and shopping lists are stored on this device. Open My recipes to find the dishes you created.',
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class NameDialog extends StatefulWidget {
  const NameDialog({super.key, required this.name});
  final String name;
  @override
  State<NameDialog> createState() => _NameState();
}

class _NameState extends State<NameDialog> {
  late String name = widget.name;
  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Edit cook name'),
    content: TextFormField(
      initialValue: name,
      maxLength: 40,
      decoration: const InputDecoration(labelText: 'Name'),
      onChanged: (v) => setState(() => name = v.trim()),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: name.isEmpty ? null : () => Navigator.pop(context, name),
        child: const Text('Save'),
      ),
    ],
  );
}
