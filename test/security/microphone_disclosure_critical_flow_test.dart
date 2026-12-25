import 'package:deutsch_bilarabi/core/privacy/microphone_disclosure.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Critical flow test for microphone disclosure before RECORD_AUDIO.
/// Ensures prominent bilingual disclosure is shown and user choice is respected.
/// Addresses Google Play User Data / prominent disclosure requirements.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('shows bilingual disclosure dialog and returns false on Deny',
      (tester) async {
    bool? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            return ElevatedButton(
              onPressed: () async {
                result = await showMicrophoneDisclosure(context);
              },
              child: const Text('Trigger'),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('Trigger'));
    await tester.pumpAndSettle();

    // Dialog should appear with bilingual title and content
    expect(find.text('استخدام الميكروفون / Microphone Use'), findsOneWidget);
    expect(find.textContaining('يُستخدم الميكروفون فقط'), findsOneWidget);
    expect(find.textContaining('Audio never leaves your device'), findsOneWidget);

    await tester.tap(find.text('رفض / Deny'));
    await tester.pumpAndSettle();

    expect(result, isFalse);
  });

  testWidgets('returns true on Accept', (tester) async {
    bool? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            return ElevatedButton(
              onPressed: () async {
                result = await showMicrophoneDisclosure(context);
              },
              child: const Text('Trigger'),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('Trigger'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('موافق / Accept'));
    await tester.pumpAndSettle();

    expect(result, isTrue);
  });

  testWidgets('dialog is not dismissible by barrier tap', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            return ElevatedButton(
              onPressed: () => showMicrophoneDisclosure(context),
              child: const Text('Trigger'),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('Trigger'));
    await tester.pumpAndSettle();

    // Tap outside (barrier) — should not dismiss because barrierDismissible: false
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    expect(find.text('استخدام الميكروفون / Microphone Use'), findsOneWidget);
  });
}
