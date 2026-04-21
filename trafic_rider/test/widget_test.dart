import 'package:flutter_test/flutter_test.dart';
import 'package:trafic_rider/main.dart';

void main() {
  testWidgets('App starts correctly', (WidgetTester tester) async {
    await tester.pumpWidget(const TrafficRiderApp());
    expect(find.text('TRAFFIC RIDER'), findsOneWidget);
  });
}
