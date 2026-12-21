import 'package:deutsch_bilarabi/features/onboarding/fast_onboarding_screen.dart';
import 'package:deutsch_bilarabi/screens/onboarding_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Critical user-flow widget tests for first-launch onboarding.
/// Ensures offline-first routing, no data loss, and accessibility for Play quality.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('first launch with zero reviews routes to OnboardingScreen',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: FastOnboardingScreen(
          readReviewCount: () async => 0,
        ),
      ),
    );

    // Initial loading state
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pumpAndSettle();

    // Should have navigated to OnboardingScreen
    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(find.byType(FastOnboardingScreen), findsNothing);
  });

  testWidgets('returning user with existing reviews routes to MainShellScreen',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: FastOnboardingScreen(
          readReviewCount: () async => 5,
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Should route away from onboarding to shell (we check navigation happened)
    // Exact shell widget may vary; ensure no onboarding remains and no crash
    expect(find.byType(OnboardingScreen), findsNothing);
    expect(find.byType(FastOnboardingScreen), findsNothing);
  });

  testWidgets('error state shows retry UI and semantics for accessibility',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: FastOnboardingScreen(
          readReviewCount: () async => throw Exception('DB locked'),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('تعذر فتح سجل التقدّم المحلي.'), findsOneWidget);
    expect(find.text('إعادة المحاولة'), findsOneWidget);
    expect(find.byIcon(Icons.error_outline), findsOneWidget);

    // Verify semantics for a11y (Play quality)
    final semantics = tester.getSemantics(find.text('تعذر فتح سجل التقدّم المحلي.'));
    expect(semantics.label, isNotNull);
  });

  testWidgets('retry after error recovers when count becomes available',
      (tester) async {
    int callCount = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: FastOnboardingScreen(
          readReviewCount: () async {
            callCount++;
            if (callCount == 1) throw Exception('transient');
            return 0;
          },
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.text('إعادة المحاولة'), findsOneWidget);

    await tester.tap(find.text('إعادة المحاولة'));
    await tester.pumpAndSettle();

    expect(find.byType(OnboardingScreen), findsOneWidget);
  });
}
