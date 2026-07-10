import 'package:flutter_test/flutter_test.dart';

import 'package:loyalty_platform/main.dart';

void main() {
  testWidgets('PointClub entry screen renders', (WidgetTester tester) async {
    await tester.pumpWidget(const PointClubApp());

    expect(find.text('PointClub'), findsOneWidget);
    expect(find.text('Ana Admin Paneli'), findsOneWidget);
    expect(find.text('İşletme Paneli'), findsOneWidget);
    expect(find.text('Müşteri Uygulaması'), findsOneWidget);
  });
}
