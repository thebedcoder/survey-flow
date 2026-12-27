import 'package:json_annotation/json_annotation.dart';

part 'button_navigation_condition.g.dart';

/// Selects the step after a button press from the value of the current step.
@JsonSerializable()
class ButtonNavigationCondition {
  const ButtonNavigationCondition({
    required this.nextStepId,
    this.type = ButtonNavigationConditionType.nextStep,
    this.value,
  });

  /// Always goes to [nextStepId].
  const ButtonNavigationCondition.nextStep(this.nextStepId)
    : value = null,
      type = ButtonNavigationConditionType.nextStep;

  /// Goes to [nextStepId] when the value is not empty and not zero.
  const ButtonNavigationCondition.notEmpty(this.nextStepId)
    : value = null,
      type = ButtonNavigationConditionType.notEmpty;

  /// Goes to [nextStepId] when the text is longer than [length].
  const ButtonNavigationCondition.lengthMoreThan(this.nextStepId, int length)
    : value = length,
      type = ButtonNavigationConditionType.lengthMoreThan;

  /// Goes to [nextStepId] when the value matches the regular expression [pattern].
  const ButtonNavigationCondition.matches(this.nextStepId, String pattern)
    : value = pattern,
      type = ButtonNavigationConditionType.matches;

  /// Goes to [nextStepId] when the value is equal to [value].
  const ButtonNavigationCondition.equals(this.nextStepId, this.value)
    : type = ButtonNavigationConditionType.equals;

  /// Goes to [nextStepId] when the number is less than [value].
  const ButtonNavigationCondition.lessThan(this.nextStepId, num this.value)
    : type = ButtonNavigationConditionType.lessThan;

  /// Goes to [nextStepId] when the number is more than [value].
  const ButtonNavigationCondition.moreThan(this.nextStepId, num this.value)
    : type = ButtonNavigationConditionType.moreThan;

  /// The value that [type] compares with.
  final dynamic value;

  /// How to compare the value of the step.
  final ButtonNavigationConditionType type;

  /// The id of the step to open when the condition is true.
  final String nextStepId;

  factory ButtonNavigationCondition.fromJson(Map<String, dynamic> json) =>
      _$ButtonNavigationConditionFromJson(json);

  Map<String, dynamic> toJson() => _$ButtonNavigationConditionToJson(this);
}

/// How a [ButtonNavigationCondition] compares the value of a step.
enum ButtonNavigationConditionType {
  /// Always true.
  nextStep,

  /// True when the value is not empty and not zero.
  notEmpty,

  /// True when the text is longer than the given length.
  lengthMoreThan,

  /// True when the value matches a regular expression.
  matches,

  /// True when the values are equal.
  equals,

  /// True when the number is less than the given number.
  lessThan,

  /// True when the number is more than the given number.
  moreThan,
}
