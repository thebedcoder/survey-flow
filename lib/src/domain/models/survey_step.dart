import 'package:survey_flow/survey_flow.dart';

/// One step of a survey. Implement it to make your own step.
abstract class SurveyStep {
  /// Identifies the step in results, conditions and `{id}` placeholders.
  String? get id;

  /// The heading. `{id}` is replaced with the result of that step.
  String get title;

  /// Shown below the title. It can contain `{id}` placeholders.
  String? get description;

  /// Shown behind the step.
  StepImage? get backgroundImage;
}
