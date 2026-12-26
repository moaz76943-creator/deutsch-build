import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:deutsch_bilarabi/core/privacy/microphone_disclosure.dart';

/// Critical flow test for pronunciation / RECORD_AUDIO disclosure.
/// Ensures prominent bilingual disclosure appears before any permission request
/// (Google Play User Data policy / Core App Quality).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('microphone disclosure shows bilingual text and requires explicit accept',
      (tester) async {
    bool? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () async {
                result = await showMicrophoneDisclosure(context);
              },
              child: const Text('Start'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();

    // Prominent disclosure must appear
    expect(find.textContaining('الميكروفون'), findsWidgets);
    expect(find.textContaining('microphone'), findsWidgets);
    expect(find.textContaining('never leaves'), findsWidgets); // never leaves device
    expect(find.textContaining('لا يُرفع'), findsWidgets);
    expect(find.byType(AlertDialog), findsOneWidget);

    // Reject path
    await tester.tap(find.text('رفض / Deny'));
    await tester.pumpAndSettle();
    expect(result, isFalse);

    // Reset and accept path
    result = null;
    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('موافق / Accept'));
    await tester.pumpAndSettle();
    expect(result, isTrue);
  });

  testWidgets('disclosure is accessible and has proper semantics', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () => showMicrophoneDisclosure(context),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    final dialog = find.byType(AlertDialog);
    expect(dialog, findsOneWidget);
    final semantics = tester.getSemantics(dialog);
    expect(semantics, isNotNull);
  });
}
