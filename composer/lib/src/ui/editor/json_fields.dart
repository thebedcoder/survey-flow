import 'package:material_ui/material_ui.dart';
import 'package:survey_composer/src/model/step_json.dart';
import 'package:survey_composer/src/model/survey_document.dart';

/// A text or number field for one key of a JSON object.
///
/// An empty field removes the key, so that the exported JSON has no empty values.
class JsonTextField extends StatelessWidget {
  const JsonTextField({
    super.key,
    required this.document,
    required this.json,
    required this.name,
    required this.label,
    this.helper,
    this.hint,
    this.isNumber = false,
    this.required = false,
    this.maxLines = 1,
  });

  final SurveyDocument document;
  final Json json;
  final String name;
  final String label;
  final String? helper;
  final String? hint;
  final bool isNumber;

  /// The key stays in the JSON when the field is empty.
  final bool required;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      // undo makes new JSON objects, and then the field shows the value again
      key: ValueKey((identityHashCode(json), name, isNumber)),
      initialValue: '${json[name] ?? ''}',
      minLines: 1,
      maxLines: maxLines,
      keyboardType: isNumber
          ? const TextInputType.numberWithOptions(decimal: true, signed: true)
          : null,
      decoration: InputDecoration(
        labelText: label,
        helperText: helper,
        hintText: hint,
      ),
      autovalidateMode: AutovalidateMode.onUserInteraction,
      validator: (text) =>
          isNumber && text!.trim().isNotEmpty && num.tryParse(text) == null
          ? 'Write a number'
          : null,
      onChanged: (text) => document.edit(
        () => _write(text),
        field: '${identityHashCode(json)} $name',
      ),
    );
  }

  void _write(String text) {
    final Object? value = isNumber ? num.tryParse(text.trim()) : text;
    if (value == null || (value == '' && !required)) {
      json.remove(name);
    } else {
      json[name] = value;
    }
  }
}

/// A menu with fixed values for one key of a JSON object.
class JsonDropdown extends StatelessWidget {
  const JsonDropdown({
    super.key,
    required this.document,
    required this.json,
    required this.name,
    required this.label,
    required this.values,
    this.defaultValue,
    this.helper,
  });

  final SurveyDocument document;
  final Json json;
  final String name;
  final String label;

  /// The JSON values and their names.
  final Map<String, String> values;

  /// The value of the package when the key is not in the JSON.
  final String? defaultValue;
  final String? helper;

  @override
  Widget build(BuildContext context) {
    return Dropdown(
      label: label,
      helper: helper,
      value: '${json[name] ?? defaultValue}',
      values: values,
      onChanged: (value) => document.edit(() {
        if (value == defaultValue) {
          json.remove(name);
        } else {
          json[name] = value;
        }
      }),
    );
  }
}

class Dropdown extends StatelessWidget {
  const Dropdown({
    super.key,
    required this.label,
    required this.value,
    required this.values,
    required this.onChanged,
    this.helper,
  });

  final String label;
  final String value;
  final Map<String, String> values;
  final ValueChanged<String> onChanged;
  final String? helper;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      key: ValueKey(value),
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(labelText: label, helperText: helper),
      items: [
        for (final item in {
          ...values,
          // a value that the composer does not know stays in the JSON
          if (!values.containsKey(value)) value: value,
        }.entries)
          DropdownMenuItem(
            value: item.key,
            child: Text(item.value, overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: (value) => onChanged(value!),
    );
  }
}

/// Fields side by side, or one below the other when there is no space.
class FieldRow extends StatelessWidget {
  const FieldRow({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool wide = constraints.maxWidth >= 200 * children.length;
        if (!wide) {
          return FieldColumn(children: children);
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [for (final child in children) Expanded(child: child)],
        );
      },
    );
  }
}

class FieldColumn extends StatelessWidget {
  const FieldColumn({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: children,
    );
  }
}

/// A group of fields with a title.
class EditorSection extends StatelessWidget {
  const EditorSection({
    super.key,
    required this.title,
    required this.children,
    this.trailing,
  });

  final String title;
  final List<Widget> children;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: 12),
          FieldColumn(children: children),
        ],
      ),
    );
  }
}

/// A group of fields for a JSON object that can be absent. The switch adds or removes it.
class OptionalSection extends StatelessWidget {
  const OptionalSection({
    super.key,
    required this.document,
    required this.json,
    required this.name,
    required this.title,
    required this.create,
    required this.builder,
    this.absentText,
  });

  final SurveyDocument document;
  final Json json;
  final String name;
  final String title;
  final Json Function() create;
  final List<Widget> Function(Json value) builder;

  /// What the package does when the object is absent.
  final String? absentText;

  @override
  Widget build(BuildContext context) {
    final Json? value = asJson(json[name]);
    return EditorSection(
      title: title,
      trailing: Semantics(
        label: title,
        child: Switch(
          value: value != null,
          onChanged: (on) => document.edit(() {
            if (on) {
              json[name] = create();
            } else {
              json.remove(name);
            }
          }),
        ),
      ),
      children: [
        if (value != null)
          ...builder(value)
        else if (absentText != null)
          Text(absentText!),
      ],
    );
  }
}
