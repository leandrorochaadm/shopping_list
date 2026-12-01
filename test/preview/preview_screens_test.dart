import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shopping_list/preview/preview_screen.dart';

import '../helpers/ui_test_helpers.dart';

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));

  group('PreviewScreen', () {
    for (final screen in PreviewScreen.values) {
      testWidgets('should open ${screen.apiValue} with the fake data', (tester) async {
        await pumpScreen(tester, screen.build());
        await settleScreen(tester);
        expect(tester.takeException(), isNull);
      });
    }

    test('should have the four screens', () {
      expect(PreviewScreen.values, hasLength(4));
    });
  });
}
