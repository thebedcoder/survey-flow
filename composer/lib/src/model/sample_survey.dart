import 'package:survey_composer/src/model/step_json.dart';

/// The survey that a new user sees.
const List<Json> sampleSurvey = [
  {
    'id': 'welcome',
    'stepType': 'information',
    'title': 'Welcome',
    'description': 'Answer a few questions and we will set up your plan.',
    'primaryButton': {'text': 'Start', 'action': 'action:next'},
  },
  {
    'id': 'goal',
    'stepType': 'singleSelect',
    'title': 'What is your main goal?',
    'options': [
      {'text': 'Sleep better', 'value': 'sleep'},
      {'text': 'Move more', 'value': 'move'},
      {
        'text': 'I only look around',
        'value': 'look',
        'navigationConditions': [
          {'nextStepId': 'done'},
        ],
      },
    ],
  },
  {
    'id': 'days',
    'stepType': 'numberRequest',
    'title': 'How many days a week do you train?',
    'hint': '0 to 7',
    'type': 'numberInt',
    'primaryButton': {
      'text': 'Next',
      'action': 'action:next',
      'predicate': {'type': 'lessThan', 'value': 8},
      'navigationConditions': [
        {'type': 'moreThan', 'value': 0, 'nextStepId': 'activities'},
      ],
    },
  },
  {
    'id': 'reason',
    'stepType': 'textRequest',
    'title': 'What stops you?',
    'description': 'You train {days} days a week. What makes it difficult?',
    'type': 'textMultiline',
    'primaryButton': {
      'text': 'Next',
      'action': 'action:next',
      'predicate': {'type': 'notEmpty'},
    },
    'secondaryButton': {
      'text': 'Skip',
      'action': 'action:skip',
      'style': 'text',
      'type': 'secondary',
    },
  },
  {
    'id': 'activities',
    'stepType': 'multiSelect',
    'title': 'What do you like?',
    'description': 'Select one or two.',
    'minimumAmountOfOptionsSelected': 1,
    'maximumAmountOfOptionsSelected': 2,
    'options': [
      {'text': 'Walking', 'value': 'walking'},
      {'text': 'Swimming', 'value': 'swimming'},
      {'text': 'Yoga', 'value': 'yoga'},
    ],
    'primaryButton': {'text': 'Next', 'action': 'action:next'},
  },
  {
    'id': 'done',
    'stepType': 'information',
    'title': 'Thank you',
    'description': 'Your plan is ready.',
    'primaryButton': {'text': 'Finish', 'action': 'action:submit'},
  },
];
