import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:survey_flow/survey_flow.dart';

import 'helpers.dart';

final _options = [
  for (var i = 1; i <= 30; i++) SelectOption(text: 'Option $i', value: i),
];

void main() {
  final steps = <String, SurveyStep>{
    'multi select': MultiSelectStep(title: 'Many', options: _options),
    'single select': SingleSelectStep(title: 'Many', options: _options),
  };

  for (final MapEntry(key: name, value: step) in steps.entries) {
    for (final modal in [false, true]) {
      testWidgets('$name with many options scrolls, modal: $modal', (
        tester,
      ) async {
        tester.view
          ..physicalSize = const Size(320, 568)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        final log = modal
            ? await pumpModalSurvey(tester, [step])
            : await pumpSurvey(tester, [step]);
        expect(tester.takeException(), isNull);

        await tester.ensureVisible(find.text('Option 30'));
        await tapText(tester, 'Option 30');
        if (step is MultiSelectStep) {
          await tapText(tester, 'Next');
        }

        expect(log.finished, 1);
      });
    }
  }

  testWidgets('a short step keeps its text in the center', (tester) async {
    await pumpSurvey(tester, const [InformationStep(title: 'Hello')]);

    final button = tester.getRect(find.byType(ElevatedButton));
    final title = tester.getCenter(find.text('Hello'));
    expect(title.dy, closeTo(button.top / 2, 24));
    expect(title.dx, 400);
  });
}
