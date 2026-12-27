import 'package:json_annotation/json_annotation.dart';
import 'package:survey_flow/survey_flow.dart';

part 'survey_request_step.g.dart';

/// Asks the user to enter a value.
@JsonSerializable()
class SurveyRequestStep implements SurveyStep {
  const SurveyRequestStep({
    this.id,
    required this.title,
    required this.type,
    this.hint,
    this.description,
    this.primaryButton = const StepButton.next(),
    this.secondaryButton,
    this.backgroundImage,
    this.buttonsAlignment = ButtonsAlignment.vertical,
  });

  @override
  final String? id;

  @override
  final String title;

  @override
  final String? description;

  @override
  final StepImage? backgroundImage;

  /// Shown in the empty field.
  final String? hint;

  /// The type of the value.
  @JsonKey(unknownEnumValue: RequestType.text)
  final RequestType type;

  /// The main button.
  final StepButton primaryButton;

  /// An optional second button, for example to skip the step.
  final StepButton? secondaryButton;

  /// The direction in which the buttons are put.
  @JsonKey(unknownEnumValue: ButtonsAlignment.vertical)
  final ButtonsAlignment buttonsAlignment;

  Map<String, dynamic> toJson() => _$SurveyRequestStepToJson(this);

  factory SurveyRequestStep.fromJson(Map<String, dynamic> json) =>
      _$SurveyRequestStepFromJson(json);
}

/// The type of value that a [SurveyRequestStep] asks for.
enum RequestType {
  /// Text with one line.
  text,

  /// Text with more than one line.
  textMultiline,

  /// The name of a person.
  name,

  /// An email address.
  email,

  /// A whole number.
  numberInt,

  /// A number with decimals.
  numberDouble,

  /// A date.
  date,

  /// A time.
  time,

  /// A date and a time.
  dateAndTime,
}
