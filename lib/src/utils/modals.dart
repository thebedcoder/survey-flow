import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:survey_flow/src/utils/platform.dart';

/// Shows the date picker of the platform.
Future<DateTime?> showPlatformDatePicker(
  BuildContext context, {
  DateTime? initialDate,
  DateTime? firstDate,
  DateTime? lastDate,

  /// only works for iOS/MacOS
  required ValueChanged<DateTime> onDateTimeChanged,
}) async {
  initialDate = initialDate ?? DateTime.now();
  firstDate = firstDate ?? DateTime(1900);
  lastDate = lastDate ?? DateTime(2100);

  if (usesCupertino) {
    return _showCupertinoModalDialog(
      context,
      CupertinoDatePicker(
        initialDateTime: initialDate,
        minimumDate: firstDate,
        maximumDate: lastDate,
        mode: CupertinoDatePickerMode.date,
        use24hFormat: true,
        onDateTimeChanged: onDateTimeChanged,
      ),
    );
  } else {
    return showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
    );
  }
}

/// Shows the time picker of the platform.
Future<TimeOfDay?> showPlatformTimePicker(
  BuildContext context, {
  DateTime? initialDate,

  /// only works for iOS/MacOS
  required ValueChanged<DateTime> onDateTimeChanged,
}) async {
  initialDate = initialDate ?? DateTime.now();

  if (usesCupertino) {
    final DateTime? dateTime = await _showCupertinoModalDialog(
      context,
      CupertinoDatePicker(
        initialDateTime: initialDate,
        mode: CupertinoDatePickerMode.time,
        use24hFormat: true,
        onDateTimeChanged: onDateTimeChanged,
      ),
    );
    return dateTime != null ? TimeOfDay.fromDateTime(dateTime) : null;
  } else {
    return showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initialDate),
    );
  }
}

/// Shows a date picker, then a time picker.
Future<DateTime?> showPlatformDateAndTimePicker(
  BuildContext context, {
  DateTime? initialDate,
  DateTime? firstDate,
  DateTime? lastDate,

  /// only works for iOS/MacOS
  required ValueChanged<DateTime> onDateTimeChanged,
}) async {
  initialDate = initialDate ?? DateTime.now();
  firstDate = firstDate ?? DateTime(1900);
  lastDate = lastDate ?? DateTime(2100);

  if (usesCupertino) {
    await _showCupertinoModalDialog(
      context,
      CupertinoDatePicker(
        initialDateTime: initialDate,
        minimumDate: firstDate,
        maximumDate: lastDate,
        mode: CupertinoDatePickerMode.date,
        use24hFormat: true,
        onDateTimeChanged: (DateTime newDate) {
          initialDate = newDate;
          onDateTimeChanged(newDate);
        },
      ),
    );
    if (context.mounted) {
      return _showCupertinoModalDialog(
        context,
        CupertinoDatePicker(
          initialDateTime: initialDate,
          mode: CupertinoDatePickerMode.time,
          use24hFormat: true,
          onDateTimeChanged: onDateTimeChanged,
        ),
      );
    }
    return null;
  } else {
    final DateTime? date = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
    );
    if (date != null && context.mounted) {
      final TimeOfDay? time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(date),
      );
      if (time != null) {
        return DateTime(
          date.year,
          date.month,
          date.day,
          time.hour,
          time.minute,
        );
      }
    }
    return null;
  }
}

Future<DateTime?> _showCupertinoModalDialog(
  BuildContext context,
  Widget child,
) {
  return showCupertinoModalPopup<DateTime>(
    context: context,
    builder: (BuildContext context) => Container(
      height: MediaQuery.of(context).size.height / 3,
      padding: const EdgeInsets.only(top: 6.0),
      margin: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      color: CupertinoColors.systemBackground.resolveFrom(context),
      child: SafeArea(top: false, child: child),
    ),
  );
}
