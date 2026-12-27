import 'package:example/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the example shows a survey step', (tester) async {
    await tester.pumpWidget(const MyApp(initialSteps: [Mocks.singleSelect]));

    expect(find.text('Select one option'), findsOneWidget);
    expect(find.text('Option 4'), findsOneWidget);
  });
}
