import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:peladeiros_mobile/main.dart';

void main() {
  testWidgets('Peladeiros app builds', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: PeladeirosApp()));
    await tester.pumpAndSettle();

    expect(find.byType(PeladeirosApp), findsOneWidget);
  });
}
