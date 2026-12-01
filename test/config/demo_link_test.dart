import 'package:flutter_test/flutter_test.dart';
import 'package:shopping_list/config/demo_link.dart';

void main() {
  final demoUri = Uri.parse('https://shopping-list-ci3.pages.dev/?demo=1');

  group('isRequested', () {
    test('reads the demo parameter of the opening address', () {
      expect(DemoLink.isRequested(demoUri), isTrue);
      expect(DemoLink.isRequested(Uri.parse('https://x.dev/?a=b&demo=1#/login')), isTrue);
    });

    test('ignores an address without it or with another value', () {
      expect(DemoLink.isRequested(Uri.parse('https://shopping-list-ci3.pages.dev/')), isFalse);
      expect(DemoLink.isRequested(Uri.parse('https://x.dev/?demo=0')), isFalse);
      expect(DemoLink.isRequested(Uri.parse('https://x.dev/?demo')), isFalse);
    });
  });

  group('shouldAutoStart', () {
    test('starts the demo when nobody is signed in', () {
      expect(DemoLink.shouldAutoStart(uri: demoUri, signedIn: false), isTrue);
    });

    test('never replaces a session already saved on the device', () {
      expect(DemoLink.shouldAutoStart(uri: demoUri, signedIn: true), isFalse);
    });

    test('does nothing without the link', () {
      expect(DemoLink.shouldAutoStart(uri: Uri.parse('https://x.dev/'), signedIn: false), isFalse);
    });
  });

  group('withoutDemo', () {
    test('drops the demo parameter and keeps the router address', () {
      expect(
        DemoLink.withoutDemo(Uri.parse('https://shopping-list-ci3.pages.dev/?demo=1#/login')).toString(),
        'https://shopping-list-ci3.pages.dev/#/login',
      );
    });

    test('keeps the other parameters', () {
      expect(
        DemoLink.withoutDemo(Uri.parse('http://127.0.0.1:8080/?a=b&demo=1&c=d')).toString(),
        'http://127.0.0.1:8080/?a=b&c=d',
      );
    });

    test('leaves an address without it as it was', () {
      expect(DemoLink.withoutDemo(Uri.parse('https://x.dev/')).toString(), 'https://x.dev/');
    });
  });
}
