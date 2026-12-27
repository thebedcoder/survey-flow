import 'package:json_annotation/json_annotation.dart';
import 'package:survey_flow/survey_flow.dart';

part 'select_option.g.dart';

/// One option of a [SingleSelectStep] or a [MultiSelectStep].
@JsonSerializable()
class SelectOption extends StepButton {
  const SelectOption({
    required super.text,
    required this.value,
    super.id,
    this.description,
    super.action = StepActions.next,
    super.navigationConditions,
  });

  /// Shown below the text.
  final String? description;

  /// The value that the [StepResult] contains when the user selects this option.
  final dynamic value;

  @override
  Map<String, dynamic> toJson() => _$SelectOptionToJson(this);

  factory SelectOption.fromJson(Map<String, dynamic> json) =>
      _$SelectOptionFromJson(json);

  @override
  String toString() {
    return 'SelectOption{id: $id, value: $value}';
  }
}
