import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'data/kitchen_repository.dart';
import 'features/kitchen/kitchen_view_model.dart';
import 'features/welcome/welcome_view.dart';
import 'ui/kitchen_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = await SharedPreferences.getInstance();
  final support = await getApplicationSupportDirectory();
  runApp(
    CacoApp(
      repository: KitchenRepository(
        store,
        mediaDirectory: Directory.fromUri(support.uri.resolve('recipe_media/')),
      ),
    ),
  );
}

class CacoApp extends StatefulWidget {
  const CacoApp({super.key, required this.repository});
  final KitchenRepository repository;
  @override
  State<CacoApp> createState() => _CacoAppState();
}

class _CacoAppState extends State<CacoApp> {
  late final vm = KitchenViewModel(widget.repository);
  @override
  void dispose() {
    vm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => KitchenScope(
    model: vm,
    child: Builder(
      builder: (context) {
        final kitchen = KitchenScope.of(context);
        return MaterialApp(
          title: 'Caco Cooking',
          debugShowCheckedModeBanner: false,
          theme: kitchenTheme(Brightness.light),
          darkTheme: kitchenTheme(Brightness.dark),
          themeMode: kitchen.dark ? ThemeMode.dark : ThemeMode.light,
          home: const WelcomeView(),
        );
      },
    ),
  );
}
