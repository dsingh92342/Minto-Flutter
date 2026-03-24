import 'package:flutter_test/flutter_test.dart';
import 'package:minto/main.dart';
import 'package:provider/provider.dart';
import 'package:minto/providers/step_provider.dart';
import 'package:minto/providers/theme_provider.dart';

void main() {
  testWidgets('Minto smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ThemeProvider()),
          ChangeNotifierProvider(create: (_) => StepProvider()),
        ],
        child: const MintoApp(),
      ),
    );

    // Verify that the Home page is displayed.
    expect(find.text('Summary'), findsOneWidget);
  });
}
