import 'package:json_annotation/json_annotation.dart';
import 'package:survey_flow/survey_flow.dart';

part 'date_request_step.g.dart';

/// Asks for a date, a time, or both.
@JsonSerializable()
class DateRequestStep extends SurveyRequestStep {
  const DateRequestStep({
    required super.title,
    super.id,
    super.description,
    super.primaryButton = const StepButton.next(),
    super.secondaryButton,
    super.backgroundImage,
    super.type = RequestType.date,
    super.hint,
    this.dateFormat,
    super.buttonsAlignment = ButtonsAlignment.vertical,
  });

  /// The default is 'd MMMM yyyy' for a date, 'HH:mm' for a time and 'd MMMM yyyy HH:mm' for both.
  final String? dateFormat;

  @override
  Map<String, dynamic> toJson() => _$DateRequestStepToJson(this);

  factory DateRequestStep.fromJson(Map<String, dynamic> json) =>
      _$DateRequestStepFromJson(json);
}
