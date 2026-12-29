import 'package:material_ui/material_ui.dart';
import 'package:survey_composer/src/model/problems.dart';
import 'package:survey_composer/src/model/step_json.dart';
import 'package:survey_composer/src/model/survey_document.dart';
import 'package:survey_composer/src/ui/editor/button_editor.dart';
import 'package:survey_composer/src/ui/editor/image_editor.dart';
import 'package:survey_composer/src/ui/editor/json_fields.dart';
import 'package:survey_composer/src/ui/editor/options_editor.dart';
import 'package:survey_composer/src/ui/editor/raw_step_editor.dart';
import 'package:survey_composer/src/ui/editor/step_id_field.dart';
import 'package:survey_flow/survey_flow.dart';

const Map<String, String> _answerTypeNames = {
  'text': 'Text',
  'textMultiline': 'Long text',
  'name': 'Name',
  'email': 'Email address',
  'numberInt': 'Whole number',
  'numberDouble': 'Decimal number',
  'date': 'Date',
  'time': 'Time',
  'dateAndTime': 'Date and time',
};

/// The fields of the selected step.
class StepEditor extends StatelessWidget {
  const StepEditor({super.key, required this.document});

  final SurveyDocument document;

  @override
  Widget build(BuildContext context) {
    final Json? step = document.selectedStep;
    if (step == null) {
      return const Center(child: Text('Add a step to start.'));
    }
    final StepKind kind = kindOf(step);
    return SingleChildScrollView(
      key: ObjectKey(step),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _problems(context),
          FieldColumn(children: _commonFields(step)),
          if (hasAnswer(kind)) _answer(step, kind),
          if (kind == StepKind.singleSelect || kind == StepKind.multiSelect)
            OptionsEditor(document: document, step: step),
          if (kind == StepKind.information) _image(step, 'image', 'Image'),
          if (kind != StepKind.singleSelect && kind != StepKind.custom)
            _button(step, kind, 'primaryButton', 'Main button'),
          if (kind == StepKind.information || hasAnswer(kind))
            ..._secondButton(step, kind),
          if (kind == StepKind.custom) RawStepEditor(document: document),
          _image(step, 'backgroundImage', 'Background image'),
        ],
      ),
    );
  }

  Widget _problems(BuildContext context) {
    final List<Problem> problems = [
      for (final problem in document.problems)
        if (problem.step == document.selected) problem,
    ];
    if (problems.isEmpty) {
      return const SizedBox.shrink();
    }
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Semantics(
      liveRegion: true,
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: colors.errorContainer,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [
            for (final Problem problem in problems)
              Text(
                problem.message,
                style: TextStyle(color: colors.onErrorContainer),
              ),
          ],
        ),
      ),
    );
  }

  List<Widget> _commonFields(Json step) => [
    FieldRow(
      children: [
        Dropdown(
          label: 'Type',
          value: '${step['stepType']}',
          values: {
            ...stepTypeNames,
            if (step['stepType'] == 'request') 'request': typeNameOf(step),
          },
          onChanged: (type) => document.edit(() => changeStepType(step, type)),
        ),
        StepIdField(key: ValueKey(idOf(step)), document: document),
      ],
    ),
    JsonTextField(
      document: document,
      json: step,
      name: 'title',
      label: 'Title',
      required: true,
      maxLines: 3,
    ),
    JsonTextField(
      document: document,
      json: step,
      name: 'description',
      label: 'Description',
      maxLines: 5,
      helper: 'Write the ID of an earlier step in braces to show its answer: {name}',
    ),
  ];

  Widget _answer(Json step, StepKind kind) => EditorSection(
    title: 'Answer',
    children: [
      FieldRow(
        children: [
          JsonDropdown(
            document: document,
            json: step,
            name: 'type',
            label: 'Answer type',
            // the package needs the type in a "request" step
            defaultValue: step['stepType'] == 'request'
                ? null
                : answerTypes[kind]!.first,
            values: {
              for (final type in answerTypes[kind]!)
                type: _answerTypeNames[type]!,
            },
          ),
          JsonTextField(
            document: document,
            json: step,
            name: 'hint',
            label: 'Hint in the field',
          ),
        ],
      ),
      if (kind == StepKind.date)
        JsonTextField(
          document: document,
          json: step,
          name: 'dateFormat',
          label: 'Date format',
          hint: 'd MMMM yyyy',
          helper:
              'A pattern of the intl package, for example dd.MM.yyyy or HH:mm',
        ),
    ],
  );

  Widget _image(Json step, String name, String title) => OptionalSection(
    document: document,
    json: step,
    name: name,
    title: title,
    create: () => {'path': ''},
    builder: (image) => [
      ImageEditor(
        document: document,
        image: image,
        isBackground: name == 'backgroundImage',
      ),
    ],
  );

  Widget _button(
    Json step,
    StepKind kind,
    String name,
    String title, {
    Json Function()? create,
    String? absentText = 'The package shows a button with the text "Next".',
  }) => OptionalSection(
    document: document,
    json: step,
    name: name,
    title: title,
    create: create ?? () => newButton('Next'),
    absentText: absentText,
    builder: (button) => [
      ButtonEditor(document: document, button: button, kind: kind),
    ],
  );

  List<Widget> _secondButton(Json step, StepKind kind) => [
    _button(
      step,
      kind,
      'secondaryButton',
      'Second button',
      create: () => newButton('Skip', action: StepActions.skip),
      absentText: null,
    ),
    if (step['secondaryButton'] != null)
      Padding(
        padding: const EdgeInsets.only(top: 14),
        child: JsonDropdown(
          document: document,
          json: step,
          name: 'buttonsAlignment',
          label: 'Position of the two buttons',
          defaultValue: 'vertical',
          values: const {
            'vertical': 'One below the other',
            'horizontal': 'Side by side',
          },
        ),
      ),
  ];
}
