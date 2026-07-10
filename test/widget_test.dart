import 'package:flutter_test/flutter_test.dart';

import 'package:loyalty_platform/main.dart';

void main() {
  testWidgets('PointClub customer join screen renders', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const PointClubApp());

    expect(find.text('İşletmeye Katıl'), findsOneWidget);
    expect(find.text('QR / Barkod Tara'), findsOneWidget);
    expect(find.text('İşletme / yönetici girişi'), findsOneWidget);
  });
}
