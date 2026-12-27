import 'package:material_ui/material_ui.dart';
import 'package:survey_flow/src/domain/models/models.dart';

/// Tells the survey that the user pressed [button].
typedef ButtonPressedCallback = Function(
  StepButton button, [
  StepResult? result,
]);

/// should return next step action this custom action was handled
/// for example StepActions.next
typedef CustomActionCallback = Future<String> Function([StepResult? result]);

/// Builds the widget of a step. Return null to use the default widget.
typedef CustomWidgetBuilder = Widget? Function(
  BuildContext context,
  SurveyStep step,
  ButtonPressedCallback onPressed,
);

/// Builds the decoration of the field of a step.
typedef InputDecorationBuilder = InputDecoration Function(
  BuildContext context,
  SurveyRequestStep step,
);
