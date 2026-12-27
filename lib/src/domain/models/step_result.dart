import 'package:json_annotation/json_annotation.dart';

part 'step_result.g.dart';

/// What the user entered in one step.
@JsonSerializable()
class StepResult {
  const StepResult({required this.stepId, required this.value});

  /// The id of the step, or 'not defined' when the step has no id.
  final String stepId;

  /// The value. Its type depends on the step.
  final dynamic value;

  Map<String, dynamic> toJson() => _$StepResultToJson(this);

  factory StepResult.fromJson(Map<String, dynamic> json) =>
      _$StepResultFromJson(json);

  @override
  String toString() {
    return 'StepResult{stepId: $stepId, value: $value}';
  }
}
