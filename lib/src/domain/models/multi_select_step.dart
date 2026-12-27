import 'package:json_annotation/json_annotation.dart';
import 'package:survey_flow/survey_flow.dart';

part 'multi_select_step.g.dart';

/// Asks the user to select one or more options.
@JsonSerializable()
class MultiSelectStep implements SurveyStep {
  const MultiSelectStep({
    this.id,
    required this.title,
    required this.options,
    this.description,
    this.minimumAmountOfOptionsSelected,
    this.maximumAmountOfOptionsSelected,
    this.backgroundImage,
    this.primaryButton = const StepButton.next(),
  });

  @override
  final String? id;

  @override
  final String title;

  @override
  final String? description;

  @override
  final StepImage? backgroundImage;

  /// The options, in the order in which they are shown.
  final List<SelectOption> options;

  /// The main button.
  final StepButton primaryButton;

  /// The button stays disabled until this number of options is selected.
  final int? minimumAmountOfOptionsSelected;

  /// When this number of options is selected, the others are disabled.
  final int? maximumAmountOfOptionsSelected;

  Map<String, dynamic> toJson() => _$MultiSelectStepToJson(this);

  factory MultiSelectStep.fromJson(Map<String, dynamic> json) =>
      _$MultiSelectStepFromJson(json);
}
