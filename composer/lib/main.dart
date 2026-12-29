import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';
import 'package:survey_composer/src/browser/browser.dart';
import 'package:survey_composer/src/model/sample_survey.dart';
import 'package:survey_composer/src/model/step_json.dart';
import 'package:survey_composer/src/model/survey_document.dart';
import 'package:survey_composer/src/ui/composer_app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // screen readers can use the page without the "Enable accessibility" button
  SemanticsBinding.instance.ensureSemantics();

  final SurveyDocument document = SurveyDocument(_firstSurvey());
  String saved = document.json;
  document.addListener(() {
    // a new selection does not change the survey
    if (document.json != saved) {
      saved = document.json;
      saveDraft(saved);
    }
  });
  runApp(ComposerApp(document: document));
}

List<Json> _firstSurvey() {
  final String? draft = loadDraft();
  if (draft == null) {
    return sampleSurvey;
  }
  try {
    return parseSurvey(draft);
  } on FormatException {
    return sampleSurvey;
  }
}
