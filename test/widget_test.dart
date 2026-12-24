import 'package:flutter_test/flutter_test.dart';
import 'package:prism/main.dart';
import 'package:prism/state/prism_store.dart';

void main() {
  testWidgets('Prism smoke test', (WidgetTester tester) async {
    final store = PrismStore();
    await tester.pumpWidget(PrismApp(store: store));
    expect(find.text('Prism'), findsOneWidget);
  });
}