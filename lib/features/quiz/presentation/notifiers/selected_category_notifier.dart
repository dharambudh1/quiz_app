import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Selected category filter notifier for HomeScreen (`All` or a quiz category).
class SelectedCategoryNotifier extends Notifier<String> {
  @override
  String build() => 'All';

  void selectCategory(String category) => state = category;
}
