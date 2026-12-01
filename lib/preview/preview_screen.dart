import 'package:flutter/widgets.dart';

import '../ui/consumption/widgets/suggestions_screen.dart';
import '../ui/purchase/widgets/new_purchase_screen.dart';
import '../ui/report/widgets/reports_screen.dart';
import '../ui/shopping_list/widgets/shopping_list_screen.dart';

/// Screens the dev preview opens straight from the URL (`?screen=<apiValue>`).
///
/// One value per screen, apiValue in kebab-case. Rules:
/// - tabs open inside the app shell (`HomeShell(initialTab: ...)`), never the bare tab, so the screenshot keeps
///   the navigation bar;
/// - screens that need input get fictional data here (an id from the local/fake repository);
/// - the first value is the fallback for an unknown or missing `screen`.
enum PreviewScreen {
  home('home'),
  pantry('pantry'),
  reports('reports'),
  newPurchase('new-purchase');

  const PreviewScreen(this.apiValue);

  final String apiValue;

  static PreviewScreen fromApi(String? raw) => values.firstWhere((v) => v.apiValue == raw, orElse: () => values.first);

  /// The screen with fictional data, from the local repositories.
  Widget build() => switch (this) {
    home => const ShoppingListScreen(),
    pantry => const SuggestionsScreen(),
    reports => const ReportsScreen(),
    newPurchase => const NewPurchaseScreen(),
  };
}
