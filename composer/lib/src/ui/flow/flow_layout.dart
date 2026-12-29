import 'dart:math';

import 'package:survey_composer/src/model/flow.dart';
import 'package:survey_composer/src/model/step_json.dart';

const double headerHeight = 60;
const double rowHeight = 28;
const double cardPadding = 8;
const double cardGap = 28;
const double _laneWidth = 12;
const double _firstLane = 18;

/// The largest part of the width that the lines can use.
const double _maxGutter = 0.35;

/// One line of a step card.
class FlowRow {
  const FlowRow({this.label, this.condition, this.destination, this.target});

  /// The text of the button or the option. Null when the line above has the same button.
  final String? label;
  final String? condition;

  /// Null when the survey goes to the step below.
  final String? destination;
  final int? target;
}

/// A line from a row to the step where a condition goes.
class FlowEdge {
  FlowEdge({
    required this.from,
    required this.to,
    required this.startY,
    required this.endY,
  });

  final int from;
  final int to;
  final double startY;
  final double endY;

  /// The distance of the vertical part from the cards.
  double offset = _firstLane;
}

/// The positions of the cards and lines. The height of a card depends only on its rows, so the
/// lines do not need a second layout.
class FlowLayout {
  FlowLayout(
    List<Json> steps,
    List<List<FlowExit>> flow,
    this.scale,
    double maxWidth,
  ) : rows = [
        for (final (int i, Json step) in steps.indexed)
          [
            // the options of a multi select step do not leave the step
            if (kindOf(step) == StepKind.multiSelect)
              for (final Json option in asJsonList(step['options']))
                FlowRow(label: '☐ ${option['text']}'),
            ..._rows(flow[i], [for (final step in steps) labelOf(step)]),
          ],
      ] {
    double top = 0;
    for (final List<FlowRow> row in rows) {
      tops.add(top);
      top += cardHeight(row.length) + cardGap;
    }
    for (final (int i, List<FlowRow> list) in rows.indexed) {
      for (final (int j, FlowRow row) in list.indexed) {
        if (row.target case final int target) {
          edges.add(
            FlowEdge(
              from: i,
              to: target,
              startY: tops[i] + (headerHeight + rowHeight * (j + 0.5)) * scale,
              endY: tops[target] + headerHeight * scale / 2,
            ),
          );
        }
      }
    }
    _setLanes(maxWidth * _maxGutter);
  }

  /// The text scale of the user.
  final double scale;
  final List<List<FlowRow>> rows;
  final List<double> tops = [];
  final List<FlowEdge> edges = [];

  double cardHeight(int rows) =>
      (headerHeight + rowHeight * rows) * scale + cardPadding;

  /// The space on the right of the cards for the lines.
  double get gutter => edges.isEmpty
      ? 0
      : edges.map((edge) => edge.offset).reduce(max) + _laneWidth;

  /// Lines to the same step share a lane. Short lines get a lane near the cards.
  void _setLanes(double maxGutter) {
    final Map<int, _Lane> lanes = {};
    for (final FlowEdge edge in edges) {
      lanes.putIfAbsent(edge.to, () => _Lane(edge.endY)).include(edge.startY);
    }
    final List<_Lane> placed = [];
    for (final _Lane lane in [
      ...lanes.values,
    ]..sort((a, b) => a.length.compareTo(b.length))) {
      while (placed.any(lane.isOnTopOf)) {
        lane.index++;
      }
      placed.add(lane);
    }
    final int last = placed.fold(0, (value, lane) => max(value, lane.index));
    final double space = maxGutter - _firstLane - _laneWidth;
    final double width = min(_laneWidth, max(0, space) / max(1, last));
    for (final FlowEdge edge in edges) {
      edge.offset = _firstLane + lanes[edge.to]!.index * width;
    }
  }
}

/// The vertical part of all lines to one step.
class _Lane {
  _Lane(double y) : top = y, bottom = y;

  double top;
  double bottom;
  int index = 0;

  double get length => bottom - top;

  void include(double y) {
    top = min(top, y);
    bottom = max(bottom, y);
  }

  bool isOnTopOf(_Lane other) =>
      index == other.index && top <= other.bottom && other.top <= bottom;
}

List<FlowRow> _rows(List<FlowExit> exits, List<String> titles) => [
  for (final FlowExit exit in exits) ...[
    for (final (int i, FlowRule rule) in exit.rules.indexed)
      FlowRow(
        label: i == 0 ? exit.label : null,
        condition: rule.text == 'always' ? null : rule.text,
        destination: rule.target == null
            ? 'missing: ${rule.stepId}'
            : titles[rule.target!],
        target: rule.target,
      ),
    if (exit.fallback != FlowFallback.none)
      FlowRow(
        label: exit.rules.isEmpty ? exit.label : null,
        condition: exit.rules.isEmpty ? null : 'if not',
        destination: exit.fallback == FlowFallback.end ? 'End' : null,
      ),
  ],
];
