import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gitako_mobile/features/onboarding/language_screen.dart';
import 'package:gitako_mobile/features/onboarding/splash_screen.dart';
import 'package:gitako_mobile/main.dart';

void main() {
  testWidgets('App boots to splash, then routes to language picker', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: GitakoApp()));
    await tester.pump();

    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.text('The farm OS for African farms'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pumpAndSettle();

    expect(find.byType(LanguageScreen), findsOneWidget);
    expect(find.text('Which language do you use?'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    expect(find.text('Hausa'), findsOneWidget);
    expect(find.text('Pidgin'), findsOneWidget);
  });
}
