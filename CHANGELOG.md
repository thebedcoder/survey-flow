## 2.0.2

* README: how to make a survey in the [survey composer](https://thebedcoder.github.io/survey-flow/), a
  web tool with a preview and JSON export
* No changes in the code

## 2.0.1

* New README, with examples that agree with version 2, and new screenshots
* The example is part of the package, so pub.dev shows it
* No changes in the code

## 2.0.0

* **Breaking:** needs Flutter 3.47 and Dart 3.13 or later
* **Breaking:** uses `package:material_ui` in place of the deprecated `package:flutter/material.dart`.
  Your app must use `MaterialApp`, `ButtonStyle`, `InputDecoration` and the other Material classes
  from `package:material_ui/material_ui.dart`. To change the imports, run
  `dart fix --apply --code=migrate_design_widgets`
* Works with `intl` 0.20, `lottie` 3 and `flutter_svg` 2.6
* `json_serializable` is no longer a dependency of your app. If you use it for your own steps, add it to
  the `dev_dependencies` of your app
* Runs on web
* Long steps scroll, and their buttons stay visible
* Fixed "setState() called after dispose()" when the app closes a survey inside a callback. `onSubmit`
  and `onFinish` are not called after the survey is closed
* A `SurveyRequestStep` with a date type no longer throws when the user taps the field
* A title or a description can show the result of an earlier step: `{stepId}`. Custom steps can read all
  results with `SurveyResults.of(context)`
* Accessibility: selected options are announced as selected, titles are headings, fields are announced
  with the title, text wraps at large sizes, and Reduce Motion is obeyed. Screen readers ignore images
  that have no `semanticLabel`
* **Breaking:** the default background of primary buttons is the primary color of the app, because white
  text on the Material 3 default color was not readable. In a dark theme, primary buttons and selected
  options use the inverse primary color
* The default text is white on a dark background. Before, it was always black. If your survey
  has a light background image in a dark app, set the colors of the text
* A tall modal survey stays below the status bar
* The space between the options and the button is `optionsToButtonMargin`, not `optionItemsMargin`
* `ImagePosition.fill` fills the step when no edges are given
* API documentation

## 1.0.3

* Multi-select button fixed
* Updated screenshots and gifs

## 1.0.2

* Documentation update

## 1.0.1

* Documentation update

## 1.0.0

* Initial release with basic feature set
