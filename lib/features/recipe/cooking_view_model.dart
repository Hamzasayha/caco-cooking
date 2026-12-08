import 'package:flutter/foundation.dart';
import '../../data/recipe.dart';

class CookingViewModel extends ChangeNotifier {
  CookingViewModel(this.recipe);
  final Recipe recipe;
  int index = 0;
  bool get last => index == recipe.steps.length - 1;
  void next() {
    if (!last) {
      index++;
      notifyListeners();
    }
  }

  void back() {
    if (index > 0) {
      index--;
      notifyListeners();
    }
  }
}
