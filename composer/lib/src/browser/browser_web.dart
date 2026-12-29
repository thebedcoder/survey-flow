import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

const String _draftKey = 'survey_composer_draft';

/// The survey of the last visit, or null.
String? loadDraft() {
  try {
    return web.window.localStorage.getItem(_draftKey);
  } catch (_) {
    // the user can block storage in the browser
    return null;
  }
}

void saveDraft(String json) {
  try {
    web.window.localStorage.setItem(_draftKey, json);
  } catch (_) {
    // without storage the composer works, but does not keep the survey
  }
}

void downloadText(String fileName, String text) {
  final web.Blob blob = web.Blob(
    [text.toJS].toJS,
    web.BlobPropertyBag(type: 'application/json'),
  );
  final String url = web.URL.createObjectURL(blob);
  web.HTMLAnchorElement()
    ..href = url
    ..download = fileName
    ..click();
  // the browser reads the URL after the click
  Timer(const Duration(seconds: 1), () => web.URL.revokeObjectURL(url));
}

/// Lets the user select a file. Returns its text, or null when there is no file.
Future<String?> pickTextFile() async {
  final web.HTMLInputElement input = web.HTMLInputElement()
    ..type = 'file'
    ..accept = '.json,application/json';
  final Completer<web.File?> completer = Completer();
  input.addEventListener(
    'change',
    ((web.Event _) => completer.complete(input.files?.item(0))).toJS,
  );
  input.addEventListener(
    'cancel',
    ((web.Event _) => completer.complete(null)).toJS,
  );
  input.click();
  final web.File? file = await completer.future;
  return file == null ? null : (await file.text().toDart).toDart;
}
