
import 'package:flutter_test/flutter_test.dart';
import 'package:zakatku/main.dart';

void main() {
  testWidgets('ZakatKu app starts', (WidgetTester tester) async {
    await tester.pumpWidget(const ZakatKuApp());

    expect(find.text('ZakatKu'), findsOneWidget);
  });
}
