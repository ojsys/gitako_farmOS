import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gitako_mobile/features/onboarding/splash_screen.dart';
import 'package:gitako_mobile/main.dart';

void main() {
  testWidgets('App boots to splash, then navigates to home', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: GitakoApp()));
    await tester.pump();

    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.text('Gitako'), findsOneWidget);

    // Advance past the splash delay so go_router pushes home.
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(find.text("Today's Farm Work"), findsOneWidget);
  });
}
