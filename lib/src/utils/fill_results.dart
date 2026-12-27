import 'package:flutter/widgets.dart';
import 'package:survey_flow/survey_flow.dart';

/// [text] with the results of the earlier steps, or [text] itself when
/// [context] is not in a survey.
String fillResults(BuildContext context, String text) =>
    SurveyResults.maybeOf(context)?.fill(text) ?? text;
