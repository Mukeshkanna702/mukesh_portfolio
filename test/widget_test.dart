import 'package:flutter_test/flutter_test.dart';
import 'package:mukesh_portfolio/app.dart';

void main() {
  testWidgets('Portfolio app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const MukeshPortfolioApp());
    expect(find.byType(MukeshPortfolioApp), findsOneWidget);
  });
}
