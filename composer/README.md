# Survey composer

A web tool that makes surveys for [survey_flow](https://pub.dev/packages/survey_flow):
https://thebedcoder.github.io/survey-flow/

![The flow of a survey, the editor of one step, and the preview](doc/composer.png)

On a small screen, the three parts are tabs:

![The three tabs on a phone](doc/phone.png)

- **Flow**: all steps with their buttons and options, and a line for each condition that goes to a
  different step.
- **Edit step**: the fields of the selected step, and its problems.
- **Preview**: the survey with the widgets of the package. Conditions and `{stepId}` texts work.
- **JSON**: copy it, download it, or import the JSON of an existing survey.

The survey stays in your browser, in the local storage. There is no server.

## Limits

- The preview shows a custom step as a text, because only your app has its widget.
- The preview continues to the next step after a custom action.
- The theme of a survey is not in the JSON. Set it in your app.

## Development

```shell
flutter pub get
flutter run -d chrome
flutter test
```

The composer uses the package of this repository. A push to `master` puts it on GitHub Pages, see
`.github/workflows/pages.yml`.
