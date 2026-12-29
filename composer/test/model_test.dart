import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:survey_composer/src/model/flow.dart';
import 'package:survey_composer/src/model/problems.dart';
import 'package:survey_composer/src/model/sample_survey.dart';
import 'package:survey_composer/src/model/step_json.dart';
import 'package:survey_composer/src/model/survey_document.dart';
import 'package:survey_flow/survey_flow.dart';

Json _number(
  String id,
  List<Json> conditions, {
  String action = 'action:next',
}) => {
  ...newStep('numberRequest', id),
  'primaryButton': {
    'text': 'Next',
    'action': action,
    'navigationConditions': conditions,
  },
};

List<Problem> _problems(List<Json> steps) =>
    findProblems(steps, buildFlow(steps));

List<String> _messages(List<Json> steps) => [
  for (final problem in _problems(steps)) problem.message,
];

void main() {
  group('steps', () {
    for (final String type in stepTypeNames.keys) {
      test('the package reads a new $type step without problems', () {
        final Json step = newStep(type, 'a');

        expect(
          const SurveyStepConverter().fromJson(step),
          isNot(isA<UnknownStep>()),
        );
        expect(_problems([step]), isEmpty);
      });

      test('a multi select step can change to $type', () {
        final Json step = newStep('multiSelect', 'a')
          ..['minimumAmountOfOptionsSelected'] = 1;

        changeStepType(step, type);

        checkStep(step, 'The step');
        expect(
          step.containsKey('minimumAmountOfOptionsSelected'),
          type == 'multiSelect',
        );
      });
    }

    test(
      'fields of a custom step that the new type cannot read are removed',
      () {
        final Json step = {
          'id': 'a',
          'stepType': 'rating',
          'title': 'Rate us',
          'options': ['good', 'bad'],
          'primaryButton': {'text': 'Send', 'action': 'action:next'},
        };

        changeStepType(step, 'multiSelect');

        checkStep(step, 'The step');
        expect(step['options'], [newOption(1), newOption(2)]);
        expect(step['primaryButton']['text'], 'Send');
      },
    );
  });

  group('flow', () {
    test('a condition goes to its step, and the last step ends the survey', () {
      final flow = buildFlow([
        _number('a', [
          {'type': 'moreThan', 'value': 5, 'nextStepId': 'c'},
        ]),
        newStep('information', 'b'),
        _number('c', [
          {'nextStepId': 'a'},
        ]),
      ]);

      expect(flow[0].single.rules.single.target, 2);
      expect(flow[0].single.rules.single.text, 'if > 5');
      expect(flow[0].single.fallback, FlowFallback.next);
      expect(flow[2].single.rules, isEmpty);
      expect(flow[2].single.fallback, FlowFallback.end);
    });

    test('the answer 0 does not count as an answer in a condition', () {
      final flow = buildFlow([
        _number('a', [
          {'type': 'notEmpty', 'nextStepId': 'c'},
        ]),
        newStep('information', 'b'),
        newStep('information', 'c'),
      ]);

      expect(flow[0].single.rules.single.text, 'if answered, not 0');
    });

    test('a step behind an "always" condition has no path', () {
      final List<Json> steps = [
        _number('a', [
          {'nextStepId': 'c'},
        ]),
        newStep('information', 'b'),
        newStep('information', 'c'),
      ];

      expect(reachableSteps(buildFlow(steps)), {0, 2});
      expect(_problems(steps).single.step, 1);
      expect(_messages(steps), ['No path leads to this step.']);
    });

    test('an "always" condition to a missing step goes to the next step', () {
      final flow = buildFlow([
        _number('a', [
          {'nextStepId': 'x'},
        ]),
        newStep('information', 'b'),
      ]);

      expect(flow[0].single.fallback, FlowFallback.next);
    });
  });

  group('problems', () {
    test('the sample has none', () {
      expect(_problems(sampleSurvey), isEmpty);
    });

    test('finds ids that are absent, shared or not known', () {
      final messages = _messages([
        newStep('information', 'a')
          ..['description'] = 'Hello {name}, welcome to {a}',
        newStep('information', 'a'),
        newStep('information', '')..remove('id'),
      ]);

      expect(messages, [
        'The description uses {name}, but no step has this ID.',
        'An earlier step also has the ID "a".',
        contains('has no ID'),
      ]);
    });

    test('finds conditions that cannot work', () {
      final messages = _messages([
        _number('a', [
          {'type': 'moreThan', 'value': '5', 'nextStepId': 'b'},
          {'type': 'lengthMoreThan', 'value': 5, 'nextStepId': 'b'},
          {'type': 'matches', 'value': '(', 'nextStepId': 'x'},
          {'type': 'equals', 'nextStepId': 'b'},
        ]),
        _number('b', [
          {'nextStepId': 'a'},
        ], action: 'action:submit'),
      ]);

      expect(messages, [
        'A condition of "Next" needs a number.',
        contains('"Is longer than" of "Next" is not useful'),
        contains('does not exist: "x"'),
        'A condition of "Next" has a pattern with an error.',
        'A condition of "Next" has no value.',
        contains('its conditions do nothing'),
      ]);
    });

    test('finds options and limits that do not match', () {
      final messages = _messages([
        newStep('multiSelect', 'a')
          ..['options'] = [
            {'text': 'A', 'value': 'a'},
            {'text': 'B', 'value': 'a'},
          ]
          ..['minimumAmountOfOptionsSelected'] = 3
          ..['maximumAmountOfOptionsSelected'] = 2,
      ]);

      expect(messages, [
        'Two options have the value "a".',
        'The minimum is more than the number of options.',
        'The maximum is less than the minimum.',
      ]);
    });
  });

  group('document', () {
    test('undo and redo restore the survey', () {
      final document = SurveyDocument(sampleSurvey);
      final String before = document.json;

      document.removeStep(1);
      final String after = document.json;
      document.undo();
      expect(document.json, before);
      document.redo();
      expect(document.json, after);
      expect(document.canRedo, isFalse);
    });

    test('letters in the same field are one undo step', () {
      final document = SurveyDocument(sampleSurvey);
      final String before = document.json;

      for (final String text in ['H', 'Hi']) {
        document.edit(
          () => document.steps.first['title'] = text,
          field: 'title',
        );
      }
      document.undo();

      expect(document.json, before);
      expect(document.canUndo, isFalse);
    });

    test('a new id also changes the conditions and the texts', () {
      final document = SurveyDocument(sampleSurvey)..select(2);
      expect(document.renameSelected('training_days'), isTrue);
      document.select(4);
      expect(document.renameSelected('likes'), isTrue);

      expect(document.steps[3]['description'], contains('{training_days}'));
      expect(document.json, contains('"nextStepId": "likes"'));
      expect(document.problems, isEmpty);
    });

    test('an id of a different step is refused', () {
      final document = SurveyDocument(sampleSurvey);

      expect(document.renameSelected('goal'), isFalse);
      expect(document.steps.first['id'], 'welcome');
    });

    test('the selection stays on the step that moves', () {
      final document = SurveyDocument(sampleSurvey)..select(1);

      document.moveStep(1, 3);
      expect(document.selected, 3);
      document.moveStep(0, 5);
      expect(document.selected, 2);
      expect(document.selectedStep!['id'], 'goal');
    });

    test('a copy gets a free id and its own objects', () {
      final document = SurveyDocument(sampleSurvey)
        ..copyStep(1)
        ..copyStep(1);

      expect(document.steps[1]['id'], 'goal');
      expect(document.steps[2]['id'], 'goal_copy_2');
      expect(document.steps[3]['id'], 'goal_copy');
      expect(
        identical(document.steps[1]['options'], document.steps[2]['options']),
        isFalse,
      );
    });

    test('an empty survey has no selected step', () {
      final document = SurveyDocument([newStep('information', 'a')])
        ..removeStep(0);

      expect(document.selectedStep, isNull);
      document.addStep('textRequest');
      expect(document.selectedStep!['stepType'], 'textRequest');
    });
  });

  group('import', () {
    test('keeps the fields that the composer does not know', () {
      const String json =
          '[{"stepType":"rating","title":"Rate us","id":"r","stars":5}]';

      final document = SurveyDocument(parseSurvey(json));

      expect(jsonDecode(document.json), jsonDecode(json));
    });

    for (final (String json, String message) in [
      ('{', 'not correct JSON'),
      ('{}', 'must be a list'),
      ('[1]', 'Step 1 is not a JSON object'),
      ('[{"title":"A"}]', 'Step 1 needs the text "stepType"'),
      (
        '[{"stepType":"information","title":"A","primaryButton":{"text":"B"}}]',
        'Step 1 (A) has a field that is missing',
      ),
      (
        '[{"stepType":"rating","title":"A","stars":1e999}]',
        'Step 1 (A) has a number that is too large',
      ),
    ]) {
      test('refuses $json', () {
        expect(
          () => parseSurvey(json),
          throwsA(
            isA<FormatException>().having(
              (error) => error.message,
              'message',
              contains(message),
            ),
          ),
        );
      });
    }
  });
}
