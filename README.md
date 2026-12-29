# survey_flow

[![pub package](https://img.shields.io/pub/v/survey_flow.svg)](https://pub.dev/packages/survey_flow)
[![CI](https://github.com/thebedcoder/survey-flow/actions/workflows/ci.yml/badge.svg)](https://github.com/thebedcoder/survey-flow/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-success.svg)](https://github.com/thebedcoder/survey-flow/blob/master/LICENSE)

Onboarding flows, surveys and quizzes for Flutter. Write the steps in Dart or load them from JSON, show
them full-screen or in a modal sheet, and get the answers in one callback.

![Four screens of a survey: a welcome step, a question, the same question in a modal sheet, and a custom theme](https://raw.githubusercontent.com/thebedcoder/survey-flow/master/doc/overview.png)

**[Open the survey composer](https://thebedcoder.github.io/survey-flow/)** to make a survey in your
browser, with no code.

## Features

- **Ready-made steps**: information, single select, multi select, number, text, date and time.
- **Two layouts**: a full-screen page or a modal sheet, with the same steps.
- **Branching**: an answer can select the next step, and `onSubmit` can add more steps.
- **Validation**: a button stays disabled until the answer is correct.
- **Survey composer**: a [web tool](#survey-composer) to make a survey, see a preview and export the JSON.
- **JSON**: change the survey from your server or Firebase Remote Config, without an app update.
- **Answers in texts**: `Thank you, {name}` shows the answer of the step `name`.
- **Your own design**: colors, sizes, text styles, button styles, and your own step widgets.
- **Accessible**: labels for screen readers, large text and Reduce Motion.
- **All platforms**: Android, iOS, web, macOS, Windows and Linux.

| Full-screen | Modal sheet |
|:---:|:---:|
| <img src="https://raw.githubusercontent.com/thebedcoder/survey-flow/master/doc/fullscreen.gif" width="280" alt="A full-screen survey from the welcome step to the date step"> | <img src="https://raw.githubusercontent.com/thebedcoder/survey-flow/master/doc/bottomsheet.gif" width="280" alt="The same survey in a modal sheet"> |

## Contents

- [Survey composer](#survey-composer)
- [Install](#install)
- [Quick start](#quick-start)
- [Results](#results)
- [Steps](#steps)
- [Buttons and actions](#buttons-and-actions)
- [Images](#images)
- [Theme](#theme)
- [Custom steps](#custom-steps)
- [Steps from JSON](#steps-from-json)
- [Accessibility](#accessibility)

## Survey composer

The [survey composer](https://thebedcoder.github.io/survey-flow/) is a free web page. You make the
survey there, and your app shows it:

[![The survey composer: the flow of the steps, the editor of one step, and the preview](https://raw.githubusercontent.com/thebedcoder/survey-flow/master/composer/doc/composer.png)](https://thebedcoder.github.io/survey-flow/)

1. **Compose**: add steps, write the questions, and set which answer goes to which step. The preview
   uses the same widgets as your app.
2. **Export**: download `survey.json`.
3. **Publish**: put the JSON on your server, in Firebase Remote Config or in the assets of your app, and
   [load the steps](#steps-from-json). If the JSON is not in the assets, you can change the survey
   without an app update.

You can also import your JSON and continue. The composer keeps your survey only in your browser.

## Install

```shell
flutter pub add survey_flow
```

Version 2 needs Flutter 3.47 or later. Your app must import Material widgets from
`package:material_ui/material_ui.dart`, not from the deprecated `package:flutter/material.dart`. To
change the imports, run:

```shell
flutter pub add material_ui
dart fix --apply --code=migrate_design_widgets
```

If you see the error `No MaterialLocalizations found`, the `MaterialApp` of your app still comes from
`package:flutter/material.dart`.

## Quick start

Make a list of steps and give it to `SurveyFlow`:

```dart
import 'package:material_ui/material_ui.dart';
import 'package:survey_flow/survey_flow.dart';

const List<SurveyStep> steps = [
  InformationStep(
    title: 'Welcome',
    description: 'Answer a few questions and we will set up your plan.',
    primaryButton: StepButton.next(text: 'Start'),
  ),
  SingleSelectStep(
    id: 'goal',
    title: 'What is your main goal?',
    options: [
      SelectOption(text: 'Sleep better', value: 'sleep'),
      SelectOption(text: 'Move more', value: 'move'),
    ],
  ),
  TextRequestStep(
    id: 'name',
    title: 'What is your name?',
    hint: 'Your name',
    primaryButton: StepButton.next(predicate: ButtonPredicate.notEmpty()),
  ),
];

class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SurveyFlow(
      initialSteps: steps,
      onSubmit: (results) async {
        for (final result in results) {
          debugPrint('${result.stepId}: ${result.value}');
        }
        return []; // no more steps
      },
      onFinish: () => Navigator.of(context).pop(),
    );
  }
}
```

`SurveyFlow` is a full page with its own `Scaffold`.

### In a modal sheet

`showModalSurveyFlow` has the same parameters, but no `backgroundImage`. Close the sheet in `onFinish`:

```dart
showModalSurveyFlow(
  context: context,
  initialSteps: steps,
  onSubmit: (results) async => [],
  onFinish: () => Navigator.of(context).pop(),
);
```

If the user closes the sheet, `onFinish` is not called.

## Results

`onSubmit` is called after the last step, or when a button has the action `StepActions.submit`. It gets
all results up to that point and returns more steps:

- An empty list ends the survey, and `onFinish` is called.
- A list with steps adds these steps to the end of the survey. After the last one, `onSubmit` is called
  again.

The button shows a progress indicator while `onSubmit` runs.

Each `StepResult` has the `stepId` of the step and a `value`. Give each question an `id`, because a step
with no `id` has the `stepId` `'not defined'`. A step that the user skips has no result.

| Step | Type of `value` |
|:--|:--|
| `SingleSelectStep` | The `value` of the selected option |
| `MultiSelectStep` | `List<SelectOption>` |
| `NumberRequestStep` | `int`, or `double` for `RequestType.numberDouble`. `null` if it is not a number |
| `TextRequestStep` | `String` |
| `DateRequestStep` | `String` in the ISO 8601 format, or `null` |

### Show an earlier answer

Write the `id` of a step in braces, in a title or a description. This also works for steps from JSON:

```dart
const List<SurveyStep> steps = [
  TextRequestStep(id: 'worry', title: 'What are you worried about?'),
  InformationStep(title: 'Are you still worried about {worry}?'),
];
```

An option is shown as its text, and a date in the format of its step. A placeholder with no result stays
as it is.

## Steps

All steps have a `title`, and an optional `id`, `description` and `backgroundImage`.

### InformationStep

Shows a text and an optional image.

<img src="https://raw.githubusercontent.com/thebedcoder/survey-flow/master/doc/step-information.png" width="240" alt="A welcome step with an image">

```dart
InformationStep(
  title: 'Welcome',
  description: 'Answer a few questions and we will set up your plan.',
  image: StepImage.svg(
    'assets/welcome.svg',
    source: StepImageSource.local,
    width: 0.5,
  ),
  primaryButton: StepButton.next(text: 'Start'),
)
```

| Parameter | Default | Description |
|:--|:--|:--|
| `image` | `null` | A [`StepImage`](#images) below the description |
| `primaryButton` | `StepButton.next()` | The main button |
| `secondaryButton` | `null` | A second button, for example `StepButton.skip()` |
| `buttonsAlignment` | `ButtonsAlignment.vertical` | The direction in which the buttons are put |

### SingleSelectStep

The user selects one option, and the survey goes to the next step.

<img src="https://raw.githubusercontent.com/thebedcoder/survey-flow/master/doc/step-single-select.png" width="240" alt="A question with three options">

```dart
SingleSelectStep(
  id: 'goal',
  title: 'What is your main goal?',
  options: [
    SelectOption(text: 'Sleep better', value: 'sleep'),
    SelectOption(
      text: 'Move more',
      description: 'Walks, sport or stretching',
      value: 'move',
    ),
    SelectOption(text: 'Less stress', value: 'stress'),
  ],
)
```

A `SelectOption` is also a button. It can have an `action` and `navigationConditions`, see
[Buttons and actions](#buttons-and-actions).

### MultiSelectStep

The user selects one or more options, then presses the button.

<img src="https://raw.githubusercontent.com/thebedcoder/survey-flow/master/doc/step-multi-select.png" width="240" alt="A question with two selected options">

```dart
MultiSelectStep(
  id: 'times',
  title: 'When do you have time?',
  description: 'Select one or two.',
  minimumAmountOfOptionsSelected: 1,
  maximumAmountOfOptionsSelected: 2,
  options: [
    SelectOption(text: 'Morning', value: 'morning'),
    SelectOption(text: 'Lunch break', value: 'lunch'),
    SelectOption(text: 'Evening', value: 'evening'),
  ],
)
```

| Parameter | Default | Description |
|:--|:--|:--|
| `options` | required | The options |
| `minimumAmountOfOptionsSelected` | `null` | The button is disabled below this number |
| `maximumAmountOfOptionsSelected` | `null` | The other options are disabled at this number |
| `primaryButton` | `StepButton.next()` | The main button |

### NumberRequestStep and TextRequestStep

<img src="https://raw.githubusercontent.com/thebedcoder/survey-flow/master/doc/step-number-request.png" width="240" alt="A number field"> <img src="https://raw.githubusercontent.com/thebedcoder/survey-flow/master/doc/step-text-request.png" width="240" alt="A text field">

```dart
NumberRequestStep(
  id: 'age',
  title: 'How old are you?',
  hint: 'Your age',
  primaryButton: StepButton.next(predicate: ButtonPredicate.moreThan(17)),
  secondaryButton: StepButton.skip(),
)
```

```dart
TextRequestStep(
  id: 'name',
  title: 'What is your name?',
  hint: 'Your name',
  primaryButton: StepButton.next(predicate: ButtonPredicate.notEmpty()),
  secondaryButton: StepButton.skip(),
)
```

### DateRequestStep

Opens the date or time picker of the platform.

<img src="https://raw.githubusercontent.com/thebedcoder/survey-flow/master/doc/step-date-request.png" width="240" alt="The Material date picker"> <img src="https://raw.githubusercontent.com/thebedcoder/survey-flow/master/doc/step-time-request.png" width="240" alt="The Material time picker">

```dart
DateRequestStep(
  id: 'reminder',
  title: 'When can we remind you?',
  hint: 'Time',
  type: RequestType.time,
)
```

The number, text and date steps have these parameters:

| Parameter | Default | Description |
|:--|:--|:--|
| `hint` | `null` | The text in the empty field |
| `type` | See below | The type of the value |
| `primaryButton` | `StepButton.next()` | The main button |
| `secondaryButton` | `null` | A second button |
| `buttonsAlignment` | `ButtonsAlignment.vertical` | The direction in which the buttons are put |
| `dateFormat` | See below | Only for `DateRequestStep`: a pattern of the `intl` package |

| Step | `type` (the first is the default) |
|:--|:--|
| `NumberRequestStep` | `numberInt`, `numberDouble` |
| `TextRequestStep` | `text`, `textMultiline`, `name`, `email` |
| `DateRequestStep` | `date` (`d MMMM yyyy`), `time` (`HH:mm`), `dateAndTime` (`d MMMM yyyy HH:mm`) |

The `type` of a text step sets only the keyboard. To check an email address, use a predicate.

## Buttons and actions

`StepButton.next()`, `StepButton.skip()` and `StepButton.submit()` do the usual work. Set `text` to
change or translate the label.

| Parameter | Description |
|:--|:--|
| `text` | The label |
| `action` | A value of `StepActions`, or the name of your own action |
| `predicate` | When the button is enabled |
| `navigationConditions` | Which step is next |
| `style` | `StepButtonStyle.elevated`, `outlined` or `text` |
| `type` | `StepButtonType.primary` or `secondary`. Selects the theme style |

### Enable a button only for a correct answer

`ButtonPredicate` works on the number, text and date steps:

```dart
StepButton.next(
  predicate: ButtonPredicate.matches(r'^[^@\s]+@[^@\s]+\.[^@\s]+$'),
)
```

The predicates are `notEmpty()`, `lengthMoreThan(length)`, `matches(pattern)`, `equals(value)`,
`lessThan(value)` and `moreThan(value)`.

### Go to a different step

The first `ButtonNavigationCondition` that is true selects the next step. If no condition is true, the
survey goes to the step that follows. The conditions have no effect when the survey ends:

```dart
StepButton.next(
  navigationConditions: [
    ButtonNavigationCondition.lessThan('parent_email', 16),
  ],
)
```

The conditions are the same as the predicates, with the `id` of the next step as the first argument.
`ButtonNavigationCondition.nextStep('step_id')` is always true. Use it for an option:

```dart
SelectOption(
  text: 'I have an account',
  value: 'account',
  navigationConditions: [ButtonNavigationCondition.nextStep('sign_in')],
)
```

### Run your own code

Give a button your own action, and handle it in `actionHandler`. The handler returns the action to do
next:

```dart
SurveyFlow(
  initialSteps: const [
    InformationStep(
      title: 'Can we send you reminders?',
      primaryButton: StepButton(
        text: 'Allow',
        action: 'action:notifications',
      ),
      secondaryButton: StepButton.skip(text: 'Not now'),
    ),
  ],
  actionHandler: {
    'action:notifications': ([result]) async {
      await requestNotificationPermission(); // your code
      return StepActions.next;
    },
  },
  onFinish: () => Navigator.of(context).pop(),
)
```

## Images

A step can have an `image` and a `backgroundImage`. `SurveyFlow` also has a `backgroundImage` for all
steps. Use `StepImage.image` for PNG, JPEG and other bitmaps, `StepImage.svg`, or `StepImage.lottie` for
an animation:

```dart
StepImage.svg(
  'assets/badge.svg',
  source: StepImageSource.local,
  position: ImagePosition(right: 0, top: 0),
)
```

| Parameter | Default | Description |
|:--|:--|:--|
| `source` | required | `StepImageSource.local` for an asset, `network` for a URL |
| `width` | `null` | In logical pixels. A value of 1 or less is a part of the screen width |
| `height` | `null` | In logical pixels |
| `position` | `null` | The position of a background image. `ImagePosition.fill()` fills the step |
| `opacity` | `1.0` | From 0.0 (transparent) to 1.0 (opaque) |
| `semanticLabel` | `null` | What a screen reader says. If it is `null`, screen readers ignore the image |

## Theme

By default, a survey uses the colors of your app, in light and dark themes. Use `themeData` for your own
design:

<img src="https://raw.githubusercontent.com/thebedcoder/survey-flow/master/doc/themed.png" width="240" alt="A question with a dark green theme">

```dart
SurveyFlow(
  initialSteps: steps,
  themeData: const SurveyFlowThemeData(
    colors: SFColors(
      background: Color(0xFF10241E),
      button: Color(0xFF00805F),
      option: Color(0xFF1B382F),
      optionSelected: Color(0xFF00805F),
    ),
    dimens: SFDimens(buttonBorderRadius: 24, buttonVerticalPadding: 16),
    textStyles: SFTextStyles(
      titleTextAlign: TextAlign.start,
      descriptionTextAlign: TextAlign.start,
    ),
  ),
  onFinish: () => Navigator.of(context).pop(),
)
```

| Parameter | What it changes |
|:--|:--|
| `colors` | Buttons, options, progress indicator, and the background of a full-screen survey |
| `dimens` | Paddings, margins, corner radius |
| `textStyles` | Titles, descriptions, buttons, options, fields |
| `buttonStyles` | The `ButtonStyle` of buttons and options, and the button width |
| `inputStyles` | The `InputDecoration` and text alignment of fields |
| `modalStyle` | The corner radius of the modal sheet |
| `isModal` | Set it to `true` when you give a theme to `showModalSurveyFlow` |

## Custom steps

Implement `SurveyStep`, and build its widget in `widgetHandler`. Return `null` for all other steps:

```dart
class RatingStep implements SurveyStep {
  const RatingStep({
    required this.id,
    required this.title,
    this.description,
    this.backgroundImage,
  });

  @override
  final String id;
  @override
  final String title;
  @override
  final String? description;
  @override
  final StepImage? backgroundImage;
}
```

```dart
SurveyFlow(
  initialSteps: const [RatingStep(id: 'rating', title: 'Do you like the app?')],
  widgetHandler: (context, step, onPressed) {
    if (step is! RatingStep) {
      return null;
    }
    return StepContainer(
      step: step,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            step.title,
            style: SurveyFlowTheme.of(context).theme.textStyles.title,
          ),
          for (final stars in [1, 2, 3, 4, 5])
            TextButton(
              onPressed: () => onPressed(
                const StepButton.next(),
                StepResult(stepId: step.id, value: stars),
              ),
              child: Text('$stars'),
            ),
        ],
      ),
    );
  },
  onFinish: () => Navigator.of(context).pop(),
)
```

To read an earlier answer in your widget, use the `context` of that widget:

```dart
final dynamic goal = SurveyResults.of(context).valueOf('goal');
```

## Steps from JSON

All steps can come from JSON, for example from an asset, your server or Firebase Remote Config.

Write the JSON yourself, or export it from the [survey composer](#survey-composer). An example:

```json
[
  {
    "id": "goal",
    "stepType": "singleSelect",
    "title": "What is your main goal?",
    "options": [
      { "text": "Sleep better", "value": "sleep" },
      { "text": "Move more", "value": "move" }
    ]
  },
  {
    "id": "age",
    "stepType": "numberRequest",
    "title": "How old are you?",
    "primaryButton": {
      "text": "Next",
      "action": "action:next",
      "predicate": { "type": "moreThan", "value": 17 }
    }
  }
]
```

```dart
final String json = await rootBundle.loadString('assets/steps.json');
final List<SurveyStep> steps = [
  for (final step in jsonDecode(json) as List<dynamic>)
    const SurveyStepConverter().fromJson(step as Map<String, dynamic>),
];
```

| `stepType` | Step |
|:--|:--|
| `information` | `InformationStep` |
| `singleSelect` | `SingleSelectStep` |
| `multiSelect` | `MultiSelectStep` |
| `numberRequest` | `NumberRequestStep` |
| `textRequest` | `TextRequestStep` |
| `dateRequest` | `DateRequestStep` |

The other keys have the same names as the Dart parameters. The default actions are `action:next`,
`action:skip` and `action:submit`. An image has a `path` and a `type`, and a navigation condition has the
`nextStepId`:

```json
{
  "id": "welcome",
  "stepType": "information",
  "title": "Welcome",
  "image": { "path": "assets/welcome.svg", "source": "local", "type": "svg", "width": 0.5 },
  "primaryButton": {
    "text": "Start",
    "action": "action:next",
    "navigationConditions": [{ "type": "nextStep", "nextStepId": "age" }]
  }
}
```

| Key | Values |
|:--|:--|
| `image.type` | `image` (default), `svg`, `lottie` |
| `image.source` | `network` (default), `local` |
| `predicate.type` | `notEmpty`, `lengthMoreThan`, `matches`, `equals`, `lessThan`, `moreThan` |
| `navigationConditions[].type` | `nextStep` (default), and all types of `predicate` |

For your own step, add a converter before you read the JSON:

```dart
stepsConverters['rating'] = (json) => RatingStep(
  id: json['id'] as String,
  title: json['title'] as String,
);
```

## Accessibility

- Selected options are announced as selected, and the title of a step is a heading.
- Long steps scroll, also with large text. The buttons stay visible if there is
  sufficient space.
- With Reduce Motion, the next step appears at once and Lottie animations show their last frame.
- Screen readers ignore the images of a step. If an image has a meaning, set its `semanticLabel`.

## Example

The [example app](https://github.com/thebedcoder/survey-flow/tree/master/example) shows all step types,
steps from JSON, a custom step, a custom theme and a modal survey.

## Contributing

Found a bug, or do you need a feature? Open an
[issue](https://github.com/thebedcoder/survey-flow/issues) or a pull request.

This package was inspired by [survey_kit](https://pub.dev/packages/survey_kit).
