import 'package:flutter_test/flutter_test.dart';
import 'package:tms/app/app.dart';

void main() {
  testWidgets('TMS App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const App(isLoggedIn: false));
    expect(find.text('Welcome Back'), findsOneWidget);
  });
}
