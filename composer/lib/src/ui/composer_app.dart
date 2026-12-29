import 'package:material_ui/material_ui.dart';
import 'package:survey_composer/src/model/survey_document.dart';
import 'package:survey_composer/src/ui/colors.dart';
import 'package:survey_composer/src/ui/composer_page.dart';

class ComposerApp extends StatelessWidget {
  const ComposerApp({super.key, required this.document});

  final SurveyDocument document;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Survey composer for survey_flow',
      debugShowCheckedModeBanner: false,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      home: ComposerPage(document: document),
    );
  }

  ThemeData _theme(Brightness brightness) {
    final ColorScheme colors = ColorScheme.fromSeed(
      seedColor: seedColor,
      // the color of conditions in the flow view
      tertiary: brightness == Brightness.light
          ? const Color(0xFFB4470E)
          : const Color(0xFFFFB68F),
      brightness: brightness,
    );
    return ThemeData(
      colorScheme: colors,
      visualDensity: VisualDensity.standard,
      inputDecorationTheme: InputDecorationThemeData(
        isDense: true,
        filled: true,
        fillColor: colors.surface,
        border: const OutlineInputBorder(),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: colors.outlineVariant),
        ),
        helperMaxLines: 3,
        errorMaxLines: 3,
      ),
    );
  }
}
