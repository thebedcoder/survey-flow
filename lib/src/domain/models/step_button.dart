import 'package:json_annotation/json_annotation.dart';
import 'package:survey_flow/survey_flow.dart';

part 'step_button.g.dart';

/// A button of a step.
@JsonSerializable()
class StepButton {
  const StepButton({
    required this.action,
    required this.text,
    this.style = StepButtonStyle.elevated,
    this.type = StepButtonType.primary,
    this.id,
    this.predicate,
    this.navigationConditions,
  });

  /// A button that goes to the next step.
  const StepButton.next({
    this.id,
    this.text = 'Next',
    this.style = StepButtonStyle.elevated,
    this.type = StepButtonType.primary,
    this.predicate,
    this.navigationConditions,
  }) : action = StepActions.next;

  /// A button that skips the step.
  const StepButton.skip({
    this.id,
    this.text = 'Skip',
    this.style = StepButtonStyle.text,
    this.type = StepButtonType.secondary,
    this.predicate,
    this.navigationConditions,
  }) : action = StepActions.skip;

  /// A button that submits the results.
  const StepButton.submit({
    this.id,
    this.text = 'Submit',
    this.style = StepButtonStyle.elevated,
    this.type = StepButtonType.primary,
    this.predicate,
    this.navigationConditions,
  }) : action = StepActions.submit;

  /// Identifies the button.
  final String? id;

  /// The label.
  final String text;

  /// One of [StepActions], or the key of a custom action handler.
  final String action;

  /// The look of the button.
  @JsonKey(unknownEnumValue: StepButtonStyle.elevated)
  final StepButtonStyle style;

  /// Selects the theme style of the button.
  @JsonKey(unknownEnumValue: StepButtonType.primary)
  final StepButtonType type;

  /// if request screen value matches pattern, primary button would be enabled
  final ButtonPredicate? predicate;

  /// The first condition that is true selects the next step.
  final List<ButtonNavigationCondition>? navigationConditions;

  Map<String, dynamic> toJson() => _$StepButtonToJson(this);

  factory StepButton.fromJson(Map<String, dynamic> json) =>
      _$StepButtonFromJson(json);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StepButton &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          text == other.text &&
          action == other.action &&
          style == other.style &&
          predicate == other.predicate &&
          navigationConditions == other.navigationConditions;

  @override
  int get hashCode =>
      id.hashCode ^
      text.hashCode ^
      action.hashCode ^
      style.hashCode ^
      predicate.hashCode ^
      navigationConditions.hashCode;
}

/// Selects the theme style of a [StepButton].
enum StepButtonType { primary, secondary }

/// The look of a [StepButton].
enum StepButtonStyle { elevated, outlined, text }
