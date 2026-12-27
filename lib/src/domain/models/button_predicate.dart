import 'package:json_annotation/json_annotation.dart';

part 'button_predicate.g.dart';

/// Decides from the value of the step if a button is enabled.
@JsonSerializable()
class ButtonPredicate {
  const ButtonPredicate({required this.type, this.value});

  /// Enables the button when the value is not empty and not zero.
  const ButtonPredicate.notEmpty()
    : value = null,
      type = ButtonPredicateType.notEmpty;

  /// Enables the button when the text is longer than [length].
  const ButtonPredicate.lengthMoreThan(int length)
    : value = length,
      type = ButtonPredicateType.lengthMoreThan;

  /// Enables the button when the value matches the regular expression [pattern].
  const ButtonPredicate.matches(String pattern)
    : value = pattern,
      type = ButtonPredicateType.matches;

  /// Enables the button when the value is equal to [value].
  const ButtonPredicate.equals(this.value) : type = ButtonPredicateType.equals;

  /// Enables the button when the number is less than [value].
  const ButtonPredicate.lessThan(num this.value)
    : type = ButtonPredicateType.lessThan;

  /// Enables the button when the number is more than [value].
  const ButtonPredicate.moreThan(num this.value)
    : type = ButtonPredicateType.moreThan;

  /// The value that [type] compares with.
  final dynamic value;

  /// How to compare the value of the step.
  final ButtonPredicateType type;

  factory ButtonPredicate.fromJson(Map<String, dynamic> json) =>
      _$ButtonPredicateFromJson(json);

  Map<String, dynamic> toJson() => _$ButtonPredicateToJson(this);
}

/// How a [ButtonPredicate] compares the value of a step.
enum ButtonPredicateType {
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
