import 'package:material_ui/material_ui.dart';
import 'package:survey_composer/src/model/step_json.dart';
import 'package:survey_composer/src/model/survey_document.dart';
import 'package:survey_composer/src/ui/editor/json_fields.dart';

/// The fields of a `StepImage`.
class ImageEditor extends StatelessWidget {
  const ImageEditor({
    super.key,
    required this.document,
    required this.image,
    required this.isBackground,
  });

  final SurveyDocument document;
  final Json image;
  final bool isBackground;

  @override
  Widget build(BuildContext context) {
    final bool isLocal = image['source'] == 'local';
    return FieldColumn(
      children: [
        JsonTextField(
          document: document,
          json: image,
          name: 'path',
          label: isLocal ? 'Asset path' : 'URL',
          required: true,
          helper: isLocal ? 'The preview cannot show the assets of your app.' : 'The preview shows it only if its server allows other websites (CORS).',
        ),
        FieldRow(
          children: [
            JsonDropdown(
              document: document,
              json: image,
              name: 'source',
              label: 'Source',
              defaultValue: 'network',
              values: const {'network': 'Internet', 'local': 'App asset'},
            ),
            JsonDropdown(
              document: document,
              json: image,
              name: 'type',
              label: 'Format',
              defaultValue: 'image',
              values: const {
                'image': 'Image',
                'svg': 'SVG',
                'lottie': 'Lottie animation',
              },
            ),
          ],
        ),
        FieldRow(
          children: [
            _number('width', 'Width', '1 or less: a part of the screen'),
            _number('height', 'Height'),
            _number('opacity', 'Opacity', '0 to 1'),
          ],
        ),
        JsonTextField(
          document: document,
          json: image,
          name: 'semanticLabel',
          label: 'Description for screen readers',
        ),
        if (isBackground)
          Dropdown(
            label: 'Position',
            value: _position,
            values: const {
              'none': 'Top left',
              'fill': 'Fill the screen',
              'custom': 'Distances from the edges',
            },
            onChanged: _setPosition,
          ),
        if (asJson(image['position']) case final Json position
            when isBackground)
          FieldRow(
            children: [
              for (final String side in ['left', 'top', 'right', 'bottom'])
                JsonTextField(
                  document: document,
                  json: position,
                  name: side,
                  label: '${side[0].toUpperCase()}${side.substring(1)}',
                  isNumber: true,
                ),
            ],
          ),
      ],
    );
  }

  Widget _number(String name, String label, [String? helper]) => JsonTextField(
    document: document,
    json: image,
    name: name,
    label: label,
    helper: helper,
    isNumber: true,
  );

  String get _position {
    final Json? position = asJson(image['position']);
    if (position == null) {
      return 'none';
    }
    return position['fill'] == true ? 'fill' : 'custom';
  }

  void _setPosition(String value) => document.edit(() {
    if (value == 'none') {
      image.remove('position');
      return;
    }
    final Json position = image.putIfAbsent(
      'position',
      () => <String, dynamic>{},
    );
    if (value == 'fill') {
      position['fill'] = true;
    } else {
      position.remove('fill');
    }
  });
}
