import 'dart:io';
import 'dart:math';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'recipe.dart';

class KitchenRepository {
  const KitchenRepository(this._store, {this.mediaDirectory});
  final Directory? mediaDirectory;
  final SharedPreferences _store;
  ({int stars, String note}) review(String id) {
    final stored = _store.getStringList('review:$id');
    return (
      stars: stored == null ? 0 : int.parse(stored.first),
      note: stored?.last ?? '',
    );
  }

  Future<bool> saveReview(String id, int stars, String note) =>
      _store.setStringList('review:$id', [stars.toString(), note]);

  bool get dark => _store.getBool('dark') ?? true;
  String get chef => _store.getString('chef') ?? 'Guest cook';
  Set<String> readSet(String key) => (_store.getStringList(key) ?? []).toSet();
  List<Recipe> get recipes => [
    ...recipeBook,
    ...(_store.getStringList('recipes') ?? []).map(
      (s) => Recipe.fromJson(jsonDecode(s)),
    ),
  ];
  File mediaFile(RecipeMedia item) {
    if (!RegExp(r'^[a-zA-Z0-9_-]+\.[a-zA-Z0-9]+$').hasMatch(item.fileName)) {
      throw const FormatException('Invalid attachment name');
    }
    return File.fromUri(mediaDirectory!.uri.resolve(item.fileName));
  }

  Future<RecipeMedia> importFile(File source, {required bool video}) async {
    final extension =
        RegExp(r'\.([a-zA-Z0-9]{1,8})$').firstMatch(source.path)?.group(1) ??
        (video ? 'mp4' : 'jpg');
    final item = RecipeMedia(
      '${DateTime.now().microsecondsSinceEpoch}_${Random.secure().nextInt(1 << 30)}.$extension',
      video: video,
    );
    await mediaDirectory!.create(recursive: true);
    try {
      await source.copy(mediaFile(item).path);
    } catch (_) {
      await discard(item);
      rethrow;
    }
    return item;
  }

  Future<void> discard(RecipeMedia item) async {
    final file = mediaFile(item);
    try {
      if (await file.exists()) await file.delete();
    } on FileSystemException catch (_) {
      /* The OS may still have the attachment open. */
    }
  }

  Future<bool> replacePersonal(String id, Recipe? updated) {
    final entries = [...?_store.getStringList('recipes')];
    final index = entries.indexWhere((s) => jsonDecode(s)['id'] == id);
    if (index < 0 || !id.startsWith('own-')) {
      throw StateError('Not a personal recipe');
    }
    if (updated == null) {
      entries.removeAt(index);
    } else {
      entries[index] = jsonEncode(updated.toJson());
    }
    return _store.setStringList('recipes', entries);
  }

  Future<bool> removeReview(String id) => _store.remove('review:$id');
  Future<bool> theme(bool value) => _store.setBool('dark', value);
  Future<bool> rename(String name) => _store.setString('chef', name);
  Future<bool> writeSet(String key, Set<String> value) =>
      _store.setStringList(key, value.toList());
  Future<bool> addRecipe(Recipe recipe) => _store.setStringList('recipes', [
    ...?_store.getStringList('recipes'),
    jsonEncode(recipe.toJson()),
  ]);
}
