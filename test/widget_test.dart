// Smoke test for the Hunter x Hunter watch app.
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:hxh_app/main.dart';

void main() {
  testWidgets('Home screen shows title and episode grid',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const HxhApp());
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    // App title in the app bar.
    expect(find.text('القناص'), findsOneWidget);
    expect(find.text('كل الحلقات (148 حلقة)'), findsOneWidget);
    // First episode tile is visible immediately.
    expect(find.text('الحلقة 1'), findsWidgets);
    // Scroll to the end of the grid to reveal the last episode.
    await tester.scrollUntilVisible(
      find.text('الحلقة 148'),
      300,
    );
    expect(find.text('الحلقة 148'), findsOneWidget);
  });
}
