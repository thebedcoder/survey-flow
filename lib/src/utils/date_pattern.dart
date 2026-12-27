import 'package:survey_flow/survey_flow.dart';

const String _datePattern = 'd MMMM yyyy';
const String _timePattern = 'HH:mm';
const String _dateTimePattern = 'd MMMM yyyy HH:mm';

/// The pattern that shows the value of [step], or null when it is not a date.
String? datePatternOf(SurveyRequestStep step) {
  final String? defaultPattern = switch (step.type) {
    RequestType.date => _datePattern,
    RequestType.time => _timePattern,
    RequestType.dateAndTime => _dateTimePattern,
    _ => null,
  };
  if (defaultPattern != null &&
      step is DateRequestStep &&
      step.dateFormat?.isNotEmpty == true) {
    return step.dateFormat;
  }
  return defaultPattern;
}
