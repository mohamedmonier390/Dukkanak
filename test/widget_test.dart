import 'package:dukkanak/src/app.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Dukkanak app starts and shows the dashboard', (tester) async {
    await tester.pumpWidget(const DukkanakApp());
    await tester.pumpAndSettle();

    expect(find.text('ملخص نشاط المحل'), findsOneWidget);
  });
}
