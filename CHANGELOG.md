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

## 1.0.3

* Multi-select button fixed
* Updated screenshots and gifs

## 1.0.2

* Documentation update

## 1.0.1

* Documentation update

## 1.0.0

* Initial release with basic feature set
