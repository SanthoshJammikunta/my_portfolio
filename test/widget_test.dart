import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/main.dart';

void main() {
  testWidgets('Splash plays, then the portfolio shows', (tester) async {
    await tester.pumpWidget(const PortfolioApp());
    expect(find.text('Work'), findsNothing);

    for (var i = 0; i < 50; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Santhosh'), findsWidgets);
  });
}
