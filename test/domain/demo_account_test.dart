import 'package:flutter_test/flutter_test.dart';
import 'package:shopping_list/domain/models/demo_account.dart';

void main() {
  test('recognizes the demo e-mail, ignoring case and blanks', () {
    expect(DemoAccount.isDemo('demo@tektonsoftware.com.br'), isTrue);
    expect(DemoAccount.isDemo('  Demo@TektonSoftware.com.br '), isTrue);
  });

  test('does not take another account, or no account, for the demo', () {
    expect(DemoAccount.isDemo('leandro@example.com'), isFalse);
    expect(DemoAccount.isDemo('demo@tektonsoftware.com'), isFalse);
    expect(DemoAccount.isDemo(''), isFalse);
    expect(DemoAccount.isDemo(null), isFalse);
  });
}
