import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:survey_composer/src/model/flow.dart';
import 'package:survey_composer/src/model/problems.dart';
import 'package:survey_composer/src/model/step_json.dart';
import 'package:survey_flow/survey_flow.dart';

const int _maxUndo = 100;

/// The survey that the user edits, with undo and redo.
///
/// The steps stay plain JSON, so that the composer keeps the fields that it does not know.
class SurveyDocument extends ChangeNotifier {
  SurveyDocument([List<Json> steps = const []]) : _steps = _copy(steps) {
    _refresh();
  }

  List<Json> _steps;
  int _selected = 0;
  final List<_Snapshot> _undo = [];
  final List<_Snapshot> _redo = [];
  String? _lastField;

  late String json;
  late List<List<FlowExit>> flow;
  late List<Problem> problems;

  List<Json> get steps => List.unmodifiable(_steps);

  int get selected => _selected;

  Json? get selectedStep =>
      _selected < _steps.length ? _steps[_selected] : null;

  bool get canUndo => _undo.isNotEmpty;

  bool get canRedo => _redo.isNotEmpty;

  void select(int index) {
    if (index < 0 || index >= _steps.length) {
      return;
    }
    if (index != _selected) {
      _selected = index;
      _lastField = null;
    }
    // the preview also shows a step again that is already selected
    notifyListeners();
  }

  /// Runs [change] on the steps and records it for undo.
  ///
  /// Changes with the same [field], one after the other, are one undo step.
  void edit(VoidCallback change, {String? field}) {
    final _Snapshot before = _Snapshot(json, _selected);
    change();
    final bool changed = _encode(_steps) != before.json;
    if (changed && (field == null || field != _lastField)) {
      _undo.add(before);
      if (_undo.length > _maxUndo) {
        _undo.removeAt(0);
      }
    }
    if (changed) {
      _redo.clear();
      _lastField = field;
    }
    _refresh();
    notifyListeners();
  }

  void undo() => _restore(_undo, _redo);

  void redo() => _restore(_redo, _undo);

  void _restore(List<_Snapshot> from, List<_Snapshot> to) {
    if (from.isEmpty) {
      return;
    }
    to.add(_Snapshot(json, _selected));
    final _Snapshot snapshot = from.removeLast();
    _steps = _decode(snapshot.json);
    _selected = snapshot.selected;
    _lastField = null;
    _refresh();
    notifyListeners();
  }

  void replaceAll(List<Json> steps) => edit(() {
    _steps = _copy(steps);
    _selected = 0;
  });

  void addStep(String type) => edit(() {
    final int index = _steps.isEmpty ? 0 : _selected + 1;
    _steps.insert(index, newStep(type, _freeId('step_${_steps.length + 1}')));
    _selected = index;
  });

  void copyStep(int index) => edit(() {
    final Json copy = _copy([_steps[index]]).single;
    copy['id'] = _freeId('${idOf(copy) ?? 'step'}_copy');
    _steps.insert(index + 1, copy);
    _selected = index + 1;
  });

  void removeStep(int index) => edit(() {
    _steps.removeAt(index);
    if (_selected > index || _selected == _steps.length) {
      _selected = _selected > 0 ? _selected - 1 : 0;
    }
  });

  /// Moves a step, so that it has the index [to] in the new list.
  void moveStep(int from, int to) => edit(() {
    final Json? current = selectedStep;
    _steps.insert(to, _steps.removeAt(from));
    _selected = _steps.indexWhere((step) => identical(step, current));
  });

  /// Puts [step] in the place of the selected step.
  void replaceSelected(Json step) =>
      edit(() => _steps[_selected] = _copy([step]).single);

  /// Changes the id of the selected step, and the conditions and texts that use it.
  ///
  /// Returns false when a different step has the id [id].
  bool renameSelected(String id) {
    final Json step = selectedStep!;
    final String? oldId = idOf(step);
    if (id == (oldId ?? '')) {
      return true;
    }
    if (_steps.any((other) => !identical(other, step) && idOf(other) == id)) {
      return false;
    }
    edit(() {
      if (id.isEmpty) {
        step.remove('id');
        return;
      }
      step['id'] = id;
      final bool isShared = _steps.any((other) => idOf(other) == oldId);
      if (oldId != null && !isShared) {
        _renameReferences(oldId, id);
      }
    });
    return true;
  }

  void _renameReferences(String oldId, String id) {
    for (final Json step in _steps) {
      for (final String key in ['title', 'description']) {
        if (step[key] case final String text) {
          step[key] = text.replaceAll('{$oldId}', '{$id}');
        }
      }
      for (final Json exit in exitsOf(step)) {
        for (final condition in asJsonList(exit['navigationConditions'])) {
          if (condition['nextStepId'] == oldId) {
            condition['nextStepId'] = id;
          }
        }
      }
    }
  }

  String _freeId(String wish) {
    final Set<String> ids = {for (final step in _steps) ?idOf(step)};
    String id = wish;
    for (int i = 2; ids.contains(id); i++) {
      id = '${wish}_$i';
    }
    return id;
  }

  void _refresh() {
    json = _encode(_steps);
    flow = buildFlow(_steps);
    problems = findProblems(_steps);
  }
}

class _Snapshot {
  const _Snapshot(this.json, this.selected);

  final String json;
  final int selected;
}

String _encode(List<Json> steps) =>
    const JsonEncoder.withIndent('  ').convert(steps);

List<Json> _decode(String json) =>
    (jsonDecode(json) as List).cast<Json>().toList();

List<Json> _copy(List<Json> steps) => _decode(jsonEncode(steps));

/// Reads a survey from JSON text. Throws a [FormatException] with a message for the user.
List<Json> parseSurvey(String text) {
  final Object? decoded;
  try {
    decoded = jsonDecode(text);
  } on FormatException catch (error) {
    throw FormatException('This is not correct JSON: ${error.message}');
  }
  if (decoded is! List) {
    throw const FormatException('The JSON must be a list of steps: [ … ]');
  }
  return [
    for (final (int i, Object? step) in decoded.indexed)
      checkStep(step, 'Step ${i + 1}'),
  ];
}

/// Returns [value] when the package can read it as a step. [name] is for the error message.
Json checkStep(Object? value, String name) {
  if (value is! Json) {
    throw FormatException('$name is not a JSON object.');
  }
  for (final String key in ['stepType', 'title']) {
    if (value[key] is! String) {
      throw FormatException('$name needs the text "$key".');
    }
  }
  try {
    const SurveyStepConverter().fromJson(value);
  } catch (_) {
    // the package throws a TypeError or an ArgumentError here
    throw FormatException(
      '$name (${value['title']}) has a field that is missing or has the wrong '
      'type. A button needs "text" and "action", an option needs "text", an '
      'image needs "path", and a condition needs "nextStepId".',
    );
  }
  try {
    jsonEncode(value);
  } on JsonUnsupportedObjectError {
    // jsonDecode reads 1e999 as infinity, and JSON has no infinity
    throw FormatException(
      '$name (${value['title']}) has a number that is too large.',
    );
  }
  return value;
}
