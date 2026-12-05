import 'package:enatsafe/core/security/concealment_controller.dart';
import 'package:enatsafe/core/security/pin_service.dart';
import 'package:enatsafe/core/storage/encrypted_db.dart';
import 'package:enatsafe/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

class InMemorySecureStore implements SecureKeyValueStore {
  final Map<String, String> _data = {};

  @override
  Future<void> deleteAll() async => _data.clear();

  @override
  Future<String?> read(String key) async => _data[key];

  @override
  Future<void> write(String key, String value) async => _data[key] = value;
}

ProviderScope _buildTestApp() {
  final store = InMemorySecureStore();
  final pinService = PinService(store: store);
  final db = EncryptedDatabase(secureStore: store);

  return ProviderScope(
    overrides: [
      pinServiceProvider.overrideWithValue(pinService),
      encryptedDbProvider.overrideWithValue(db),
      concealmentProvider.overrideWith(
        (ref) => ConcealmentController(
          pinService: pinService,
          db: db,
          enableSensors: false,
        ),
      ),
    ],
    child: const EnatSafeApp(),
  );
}

Future<void> _tapButtons(WidgetTester tester, List<String> labels) async {
  for (final l in labels) {
    await tester.tap(
      find.descendant(of: find.byType(InkWell), matching: find.text(l)).last,
    );
    await tester.pump();
  }
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('Decoy calculator performs arithmetic accurately', (tester) async {
    await tester.pumpWidget(_buildTestApp());
    await tester.pumpAndSettle();

    await _tapButtons(tester, ['1', '2', '+', '3', '=']);
    await tester.pumpAndSettle();

    final display = tester.widget<Text>(find.byKey(const Key('calc_display')));
    expect(display.data, '15');
  });

  testWidgets('Duress PIN keeps user in decoy calculator', (tester) async {
    await tester.pumpWidget(_buildTestApp());
    await tester.pumpAndSettle();

    await _tapButtons(tester, ['0', '0', '0', '0', '=']);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('calc_display')), findsOneWidget);
    expect(find.text('EnatSafe'), findsNothing);
  });

  testWidgets('Real PIN unlocks Welcome screen and Quick exit returns to calculator',
      (tester) async {
    await tester.pumpWidget(_buildTestApp());
    await tester.pumpAndSettle();

    await _tapButtons(tester, ['1', '9', '9', '9', '=']);
    await tester.pumpAndSettle();

    expect(find.text('EnatSafe'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);

    await tester.tap(find.text('Quick exit'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('calc_display')), findsOneWidget);
    expect(find.text('EnatSafe'), findsNothing);
  });

  testWidgets('Report GBV has nothing ticked by default and submits referral',
      (tester) async {
    await tester.pumpWidget(_buildTestApp());
    await tester.pumpAndSettle();

    // Unlock and enter Home
    await _tapButtons(tester, ['1', '9', '9', '9', '=']);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    // Open Need Help Now? -> Report GBV
    await tester.tap(find.text('Need Help Now?'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Report GBV'));
    await tester.pumpAndSettle();

    // Step 1 -> Step 2
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    // Verify checkboxes are all unticked by default
    final checkboxes = tester.widgetList<Checkbox>(find.byType(Checkbox));
    for (final cb in checkboxes) {
      expect(cb.value, isFalse);
    }

    // Step 2 -> Step 3 Review -> Submit Referral
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Submit Referral'));
    await tester.pumpAndSettle();

    expect(find.text('You are All Set!'), findsOneWidget);
    expect(find.text('Memorise it. It is not saved on this phone.'),
        findsOneWidget);
  });

  testWidgets('SOS Emergency is readily available on the first calculator screen', (tester) async {
    await tester.pumpWidget(_buildTestApp());
    await tester.pumpAndSettle();

    // Verify disguised SOS button exists right on the first calculator screen
    expect(find.byKey(const Key('calc_sos_button')), findsOneWidget);
    expect(find.text('Help with math?'), findsOneWidget);

    // Tap SOS button directly from calculator
    await tester.tap(find.byKey(const Key('calc_sos_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Verify Emergency SOS screen opens immediately
    expect(find.text('Emergency SOS'), findsWidgets);
  });

  testWidgets('Language switching updates UI across the four languages', (tester) async {
    await tester.pumpWidget(_buildTestApp());
    await tester.pumpAndSettle();

    // Unlock
    await _tapButtons(tester, ['1', '9', '9', '9', '=']);
    await tester.pumpAndSettle();

    // Verify Welcome screen has the 4 language chips
    expect(find.text('English'), findsOneWidget);
    expect(find.text('አማርኛ'), findsOneWidget);
    expect(find.text('Afaan Oromoo'), findsOneWidget);
    expect(find.text('ትግርኛ'), findsOneWidget);

    // Switch to Amharic
    await tester.tap(find.text('አማርኛ'));
    await tester.pumpAndSettle();
    expect(find.text('ይጀምሩ'), findsOneWidget);

    // Switch to Afaan Oromoo
    await tester.tap(find.text('Afaan Oromoo'));
    await tester.pumpAndSettle();
    expect(find.text('Jalqabi'), findsOneWidget);

    // Switch to Tigrinya
    await tester.tap(find.text('ትግርኛ'));
    await tester.pumpAndSettle();
    expect(find.text('ጀምሪ'), findsOneWidget);

    // Switch back to English
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(find.text('Get Started'), findsOneWidget);
  });
}
